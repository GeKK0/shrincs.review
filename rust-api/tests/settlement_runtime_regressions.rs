//! Regression tests for Wave 1 Track `api` Package 1 (`api_leases_core-settlement-runtime`):
//! - #140000: auto-review settlement deadlock under paused/month-cap auto-review
//! - #127097: trivial-is-free reclassification retains `standing_keys` (`reconcile-adjust`, not `reversal`)
//! - #132901: tier ledger projection keeps lone `reconcile-adjust` entries while avoiding double-count on replacement
//! - #182545: bounded `Db::released` / `Turns::back_for_until` returning HTTP 503 `writes-overloaded`
//! - #131707: `POST /api/v1/auth/device/start` and pending `POST /api/v1/auth/device/poll` avoid holding the SQLite writer
//! - #144676: `POST /api/v1/leases/:id/submissions` runs in `Class::Quick` and is not starved by `Class::Other` saturation
//! - #128844, #130237, #169297: `/api/v1/status` and `/api/v1/status/live` alignment for write-overload, write 503 `internal-error`, and MCP corpus health
mod common;

use common::{
    Clock, Env, NOW, Nobody, Temp,
    api::{Api, Who},
    checkout, fixture,
};
use serde_json::{Value, json};
use shrincs_api::{
    app::Lane,
    autoreview::{active_budget_cap, enqueue_from_import, hash_record},
    checker::{
        loader,
        model::{FindingBundle, RecordFile, RepoContent},
    },
    context::{ApiConfig, ApiSecrets, App, CallError, Content, DiskLoader, Flags, Outbound},
    db::{Db, open_db, open_reader, params},
    http_boundary::RawRequest,
    live_status::live_status_object,
    people::project_inputs,
    settle::{settle_ledger, standing_keys},
    snapshot::status_object,
    turns::{Class, Place, Turns, class_of},
    util::{Category, Error},
};
use std::{
    sync::{
        Arc, Mutex,
        atomic::{AtomicI64, AtomicUsize, Ordering},
    },
    time::{Duration, Instant},
};

fn record(path: &str, data: Value) -> Arc<RecordFile> {
    Arc::new(RecordFile { path: path.into(), data: data.into(), body: "body".into() })
}

fn seed_person(db: &Db, id: i64, tier: &str) {
    db.run(
        "INSERT OR REPLACE INTO people (id, login, created_at, tier, updated_at) VALUES (?, ?, '2020-01-01T00:00:00.000Z', ?, '2026-12-01T00:00:00.000Z')",
        params![id, format!("user{id}"), tier],
    )
    .unwrap();
}

#[test]
fn peer_accepted_node_unblocks_settlement_under_paused_auto_review() {
    let checkout_dir = checkout();
    let fix = fixture();
    let policy = Arc::new(loader::load_policy(checkout_dir).unwrap());
    let governance = Arc::new(loader::load_governance(&fix).unwrap());

    let node = record(
        "graph/concepts/CON-unblock-test.md",
        json!({
            "id": "CON-unblock-test",
            "type": "concept",
            "status": "draft",
            "title": "Unblock test concept",
            "authors": [1001],
            "created": "2026-12-10T00:00:00.000Z",
            "baseline": "R1",
            "pins": [],
        }),
    );
    let draft_repo = Arc::new(RepoContent {
        root: fix.to_string_lossy().into(),
        baseline_current: "R1".into(),
        nodes: vec![node.clone()],
        governance: (*governance).clone(),
        ..RepoContent::default()
    });
    let flags = Flags {
        auto_review: Some(json!({
            "functionName": "reviewer",
            "model": "m",
            "limits": { "perItemUsd": 2.0, "perDayUsd": 2.0, "perMonthUsd": 2.0 }
        })),
        ..Flags::default()
    };
    let clock = Arc::new(AtomicI64::new(NOW));
    let app = Arc::new(App::new(
        Box::new(Clock(clock.clone())),
        Box::new(Nobody),
        Box::new(DiskLoader),
        ApiConfig::default(),
        ApiSecrets::default(),
        flags,
        Content {
            policy,
            governance,
            repo: Some(draft_repo.clone()),
            repo_root: fix.to_string_lossy().into(),
        },
    ));
    let db = open_db(None).unwrap();
    {
        let ctx = app.ctx(Db::hold(&db));
        seed_person(&ctx.db, 1001, "T2");
        seed_person(&ctx.db, 2001, "T2");
        seed_person(&ctx.db, 2002, "T2");
        // Seed a completed job in the current month that exhausts the $2/month cap so auto-review is paused.
        ctx.db
            .run(
                "INSERT INTO auto_review_jobs (id, kind, object, content_hash, state, reserved_micros, actual_micros, day, month, created_at, updated_at)
                 VALUES ('ARJ-cap', 'object', 'CON-other', 'hcap', 'done', 0, 2000000, '2026-12-15', '2026-12', '2026-12-15T00:00:00.000Z', '2026-12-15T00:00:00.000Z')",
                [],
            )
            .unwrap();
        assert_eq!(active_budget_cap(&ctx, ctx.now()).unwrap(), Some("month-cap"));

        // First enqueue with existing table non-empty queues the draft node.
        let enq = enqueue_from_import(&ctx, &draft_repo, "req-1").unwrap();
        assert_eq!(enq.queued, 1);
        let queued_before: i64 = ctx
            .db
            .count("SELECT COUNT(*) FROM auto_review_jobs WHERE object = 'CON-unblock-test' AND state = 'queued'", [])
            .unwrap();
        assert_eq!(queued_before, 1);
    }

    // Peer reviews accept the node WITHOUT changing the node's own file or content_hash.
    let accepted_repo = Arc::new(RepoContent {
        root: fix.to_string_lossy().into(),
        baseline_current: "R1".into(),
        nodes: vec![node],
        reviews: vec![
            record(
                "reviews/REV-900001.md",
                json!({
                    "id": "REV-900001", "subject": "CON-unblock-test", "verdict": "valid",
                    "authors": [2001], "created": "2026-12-15T01:00:00.000Z"
                }),
            ),
            record(
                "reviews/REV-900002.md",
                json!({
                    "id": "REV-900002", "subject": "CON-unblock-test", "verdict": "valid",
                    "authors": [2002], "created": "2026-12-15T02:00:00.000Z"
                }),
            ),
        ],
        governance: (*app.content.read().governance).clone(),
        ..RepoContent::default()
    });
    {
        let ctx = app.ctx(Db::hold(&db)).replace_content(|c| c.repo = Some(accepted_repo.clone()));
        // Even BEFORE enqueue_from_import clears the queued row, budget-paused queued jobs must not deadlock settlement.
        let posted = settle_ledger(&ctx, &accepted_repo, "req-settle-paused").unwrap();
        assert!(posted > 0, "peer-accepted node should settle while auto-review is month-cap paused");
        let graph_credit: i64 = ctx
            .db
            .count("SELECT COUNT(*) FROM ledger WHERE person = 1001 AND event = 'graph-accepted' AND subject = 'CON-unblock-test'", [])
            .unwrap();
        assert_eq!(graph_credit, 1);

        // enqueue_from_import must also clear the stale zero-attempt/zero-spend queued row for the now-closed node.
        enqueue_from_import(&ctx, &accepted_repo, "req-2").unwrap();
        let still_queued: i64 = ctx
            .db
            .count("SELECT COUNT(*) FROM auto_review_jobs WHERE object = 'CON-unblock-test' AND state = 'queued'", [])
            .unwrap();
        assert_eq!(still_queued, 0, "stale queued auto-review job must be cleared once object is no longer open");

        // An attempted/spent queued row must transition to `skipped` rather than being deleted.
        let node_hash = hash_record(&accepted_repo.nodes[0]);
        ctx.db
            .run(
                "INSERT INTO auto_review_jobs (id, kind, object, content_hash, state, attempts, actual_micros, created_at, updated_at)
                 VALUES ('ARJ-spent', 'object', 'CON-unblock-test', ?, 'queued', 1, 500, '2026-12-15T00:00:00.000Z', '2026-12-15T00:00:00.000Z')",
                [&node_hash],
            )
            .unwrap();
        enqueue_from_import(&ctx, &accepted_repo, "req-3").unwrap();
        let spent_state: Option<String> = ctx
            .db
            .get("SELECT state FROM auto_review_jobs WHERE id = 'ARJ-spent'", [])
            .unwrap();
        assert_eq!(spent_state.as_deref(), Some("skipped"));
    }
}

#[test]
fn trivial_is_free_reclassification_emits_reconcile_adjust_not_reversal() {
    let env = Env::new();
    let db = Db::hold(&env.db);
    seed_person(&db, 1001, "T2");
    seed_person(&db, 2001, "T2");
    seed_person(&db, 2002, "T2");
    seed_person(&db, 2003, "T2");
    drop(db);

    let finding = record(
        "findings/FND-900127/finding.md",
        json!({
            "id": "FND-900127",
            "title": "Minor style note",
            "claim": "Minor informational note",
            "claimed_severity": "informational",
            "finding_type": "spec-ambiguity",
            "authors": [1001],
            "created": "2026-12-10T00:00:00.000Z",
            "baseline": "R1",
            "targets": ["CON-001"],
            "pins": [],
        }),
    );
    let r1 = record(
        "findings/FND-900127/reviews/REV-900127-1.md",
        json!({
            "id": "REV-900127-1", "subject": "FND-900127", "verdict": "valid",
            "severity_assessment": { "level": "informational" },
            "authors": [2001], "created": "2026-12-11T00:00:00.000Z",
        }),
    );
    let r2 = record(
        "findings/FND-900127/reviews/REV-900127-2.md",
        json!({
            "id": "REV-900127-2", "subject": "FND-900127", "verdict": "valid",
            "severity_assessment": { "level": "informational" },
            "authors": [2002], "created": "2026-12-11T01:00:00.000Z",
        }),
    );

    let governance = (*env.app.content.read().governance).clone();
    let root = env.root();

    // Phase 1: finding accepted by 2 valid reviews -> reviewer 2001 receives `review-matched`.
    let repo_accepted = Arc::new(RepoContent {
        root: root.clone(),
        baseline_current: "R1".into(),
        findings: vec![FindingBundle {
            dir: "findings/FND-900127".into(),
            finding: finding.clone(),
            reviews: vec![r1.clone(), r2.clone()],
            decisions: vec![],
            withdrawal: None,
            evidence: vec![],
        }],
        governance: governance.clone(),
        ..RepoContent::default()
    });
    {
        let ctx = env.app.ctx(Db::hold(&env.db)).replace_content(|c| c.repo = Some(repo_accepted.clone()));
        let posted = settle_ledger(&ctx, &repo_accepted, "req-p1").unwrap();
        assert!(posted > 0);
        let matched: i64 = ctx
            .db
            .count("SELECT COUNT(*) FROM ledger WHERE person = 2001 AND event = 'review-matched' AND subject = 'FND-900127'", [])
            .unwrap();
        assert_eq!(matched, 1);
    }

    // Phase 2: a trivial refutation review plus maintainer decision reclassifies the informational finding as
    // `refuted` with `refutation_kind: trivial` (`trivial_is_free`).
    let r3 = record(
        "findings/FND-900127/reviews/REV-900127-3.md",
        json!({
            "id": "REV-900127-3", "subject": "FND-900127", "verdict": "trivial",
            "authors": [2003], "created": "2026-12-12T00:00:00.000Z",
        }),
    );
    let decision = record(
        "findings/FND-900127/decisions/DEC-900127.md",
        json!({
            "id": "DEC-900127",
            "subject": "FND-900127",
            "kind": "maintainer-decision",
            "outcome": "refuted",
            "authors": [1],
            "created": "2026-12-12T01:00:00.000Z",
        }),
    );
    let repo_trivial = Arc::new(RepoContent {
        root,
        baseline_current: "R1".into(),
        findings: vec![FindingBundle {
            dir: "findings/FND-900127".into(),
            finding,
            reviews: vec![r1, r2, r3],
            decisions: vec![decision],
            withdrawal: None,
            evidence: vec![],
        }],
        governance,
        ..RepoContent::default()
    });
    {
        let ctx = env.app.ctx(Db::hold(&env.db)).replace_content(|c| c.repo = Some(repo_trivial.clone()));
        let keys = standing_keys(&ctx, &repo_trivial).unwrap();
        assert!(
            keys.contains("2001|review-matched|FND-900127"),
            "trivial_is_free valid reviewer must remain in standing_keys"
        );
        settle_ledger(&ctx, &repo_trivial, "req-p2").unwrap();
        let takebacks: Vec<(String, f64)> = ctx
            .db
            .all(
                "SELECT event, centipoints FROM ledger WHERE person = 2001 AND subject = 'FND-900127' AND reverses IS NOT NULL ORDER BY seq",
                [],
            )
            .unwrap();
        assert_eq!(takebacks.len(), 1);
        assert_eq!(takebacks[0].0, "reconcile-adjust", "must emit non-punitive reconcile-adjust, not reversal");
        let inputs = project_inputs(&ctx, 2001, NOW).unwrap();
        assert!(!inputs.reversal_last_30d, "reconcile-adjust must not poison reversal_last_30d");
    }
}

#[test]
fn tier_projection_lone_reconcile_adjust_vs_replacement_vs_reversal() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    let insert = |seq: i64, person: i64, cp: i64, event: &str, subject: &str, at: &str, reverses: Option<i64>| {
        ctx.db
            .run(
                "INSERT INTO ledger (seq, person, centipoints, event, subject, policy_version, at, reverses) VALUES (?, ?, ?, ?, ?, '1', ?, ?)",
                params![seq, person, cp, event, subject, at, reverses],
            )
            .unwrap();
    };
    let at = "2026-12-10T12:00:00.000Z";

    // Person 3001: accepted finding repriced to 0 via lone reconcile-adjust (no replacement row) -> outcome still stands.
    insert(9001, 3001, 100, "finding-accepted", "FND-A", at, None);
    insert(9002, 3001, -100, "reconcile-adjust", "FND-A", at, Some(9001));
    let p1 = project_inputs(&ctx, 3001, NOW).unwrap();
    assert_eq!(p1.accepted_outputs, 1.0);
    assert_eq!(p1.accepted_distinct_days, 1.0);
    assert_eq!(p1.findings_accepted, 1.0);
    assert!(!p1.reversal_last_30d);

    // Person 3002: repriced finding with a replacement entry -> must count ONCE, never double-counted.
    insert(9011, 3002, 100, "finding-accepted", "FND-B", at, None);
    insert(9012, 3002, -100, "reconcile-adjust", "FND-B", at, Some(9011));
    insert(9013, 3002, 50, "finding-accepted", "FND-B", at, None);
    let p2 = project_inputs(&ctx, 3002, NOW).unwrap();
    assert_eq!(p2.accepted_outputs, 1.0);
    assert_eq!(p2.findings_accepted, 1.0);
    assert_eq!(p2.centipoints, 50.0);
    assert!(!p2.reversal_last_30d);

    // Person 3003: true `reversal` -> excluded from accepted_outputs & findings_accepted and flags reversal_last_30d.
    insert(9021, 3003, 100, "finding-accepted", "FND-C", at, None);
    insert(9022, 3003, -100, "reversal", "FND-C", at, Some(9021));
    let p3 = project_inputs(&ctx, 3003, NOW).unwrap();
    assert_eq!(p3.accepted_outputs, 0.0);
    assert_eq!(p3.findings_accepted, 0.0);
    assert!(p3.reversal_last_30d);

    // Person 3004: finding-refuted with lone reconcile-adjust vs true reversal.
    insert(9031, 3004, -50, "finding-refuted", "FND-D", at, None);
    insert(9032, 3004, 50, "reconcile-adjust", "FND-D", at, Some(9031));
    insert(9033, 3004, -50, "finding-refuted", "FND-E", at, None);
    insert(9034, 3004, 50, "reversal", "FND-E", at, Some(9033));
    let p4 = project_inputs(&ctx, 3004, NOW).unwrap();
    assert_eq!(p4.findings_refuted, 1.0, "lone reconcile-adjust keeps FND-D refuted while true reversal excludes FND-E");
}

#[test]
fn bounded_db_released_and_turns_back_for_until_return_503_writes_overloaded() {
    let turns = Turns::new(16);
    let Place::Now(held_turn) = turns.enter(Class::Other) else { panic!("turn should be free") };
    let started = Instant::now();
    let timed = turns.back_for_until(Class::Other, started + Duration::from_millis(40));
    assert!(timed.is_none(), "contended back_for_until must time out at deadline");
    assert!(started.elapsed() < Duration::from_secs(2), "timeout must be bounded, not indefinite");
    drop(held_turn);

    // Turn queue remains healthy and uncontended after a cancelled sync waiter.
    let next = turns.back_for_until(Class::Other, Instant::now() + Duration::from_millis(50));
    assert!(next.is_some(), "no turn should be lost after a sync waiter times out");
    drop(next);

    // Now test Db::released timing out while trying to re-acquire a contended turn.
    let shared = open_db(None).unwrap();
    let Place::Now(turn) = turns.enter(Class::Other) else { panic!("turn should be free") };
    let deadline = Instant::now() + Duration::from_millis(80);
    let db = Db::try_hold_in_turn_class(&shared, &turns, Class::Other, turn, deadline).expect("initial acquire");
    let turns_bg = turns.clone();
    let holder = Mutex::new(None);
    let res: shrincs_api::util::Res<()> = db.released(|| {
        // While Db is released, another caller claims the turn and holds it past `deadline`.
        let Place::Now(stolen) = turns_bg.enter(Class::Other) else { panic!("turn should be free during released") };
        *holder.lock().unwrap() = Some(stolen);
        Ok(())
    });
    match res {
        Err(Error::Api(e)) => {
            assert_eq!(e.status, 503);
            assert_eq!(e.category, Category::Unavailable);
            assert_eq!(e.reason.as_deref(), Some("writes-overloaded"));
        }
        other => panic!("expected 503 writes-overloaded, got {other:?}"),
    }
    assert!(db.reacquire_timed_out());
    // Subsequent DB calls on the timed-out handle fail cleanly with 503 writes-overloaded instead of panicking.
    assert!(matches!(db.exists("SELECT 1", []), Err(Error::Api(e)) if e.status == 503 && e.reason.as_deref() == Some("writes-overloaded")));
    drop(holder.lock().unwrap().take());
}

#[test]
fn device_start_and_pending_device_poll_avoid_writer_lock() {
    let tmp = Temp::new();
    let db_path = tmp.join("device.sqlite");
    let writer = open_db(Some(&db_path)).unwrap();
    let reader = open_reader(&db_path).unwrap();

    #[derive(Clone)]
    struct DeviceGitHub {
        starts: Arc<AtomicUsize>,
        polls: Arc<AtomicUsize>,
        poll_reply: Arc<Mutex<Value>>,
    }
    impl Outbound for DeviceGitHub {
        fn call(&self, dep: &str, function: &str, _args: &[Value]) -> Result<Value, CallError> {
            assert_eq!(dep, "github");
            match function {
                "startDeviceFlow" => {
                    self.starts.fetch_add(1, Ordering::SeqCst);
                    Ok(json!({
                        "device_code": "dc-131707",
                        "user_code": "WXYZ-1234",
                        "verification_uri": "https://github.com/login/device",
                        "interval": 5,
                        "expires_in": 900,
                    }))
                }
                "pollDeviceFlow" => {
                    self.polls.fetch_add(1, Ordering::SeqCst);
                    Ok(self.poll_reply.lock().unwrap().clone())
                }
                _ => Err(CallError::NotPorted("unexpected")),
            }
        }
    }

    let gh = DeviceGitHub {
        starts: Arc::new(AtomicUsize::new(0)),
        polls: Arc::new(AtomicUsize::new(0)),
        poll_reply: Arc::new(Mutex::new(json!({ "status": "pending" }))),
    };
    let fix = fixture();
    let content = Content {
        policy: loader::load_policy(checkout()).unwrap().into(),
        governance: loader::load_governance(&fix).unwrap().into(),
        repo: Some(loader::load_repo(&fix).unwrap().into()),
        repo_root: fix.to_string_lossy().into(),
    };
    let app = Arc::new(App::new(
        Box::new(Clock(Arc::new(AtomicI64::new(NOW)))),
        Box::new(gh.clone()),
        Box::new(DiskLoader),
        ApiConfig::default(),
        ApiSecrets { address_hash_key: "addr".into(), ..ApiSecrets::default() },
        Flags::default(),
        content,
    ));

    // `device/poll` is `Lane::Try` so pending polls complete on a reader without touching the writer;
    // `device/start` runs `prefetch_device_start` off-writer before entering `Lane::Write` to persist.
    assert_eq!(app.route("POST", "/api/v1/auth/device/start").unwrap().route.lane, Lane::Write);
    assert_eq!(app.route("POST", "/api/v1/auth/device/poll").unwrap().route.lane, Lane::Try);

    // 1. Lock the SQLite writer while running `prefetch_device_start`: GitHub call completes off-writer with zero DB locks.
    let raw_start = RawRequest {
        method: "POST".into(),
        path: "/api/v1/auth/device/start".into(),
        query: String::new(),
        headers: vec![("x-forwarded-for".into(), "10.9.0.1".into()), ("content-type".into(), "application/json".into())],
        body: b"{}".to_vec(),
    };
    let writer_guard = writer.lock();
    let (call, _) = app.enter(app.route("POST", "/api/v1/auth/device/start"), raw_start, Db::hold_reader(&reader)).unwrap_or_else(|_| panic!("enter failed"));
    shrincs_api::auth::prefetch_device_start(&app, &call.c.request_id).unwrap();
    assert_eq!(gh.starts.load(Ordering::SeqCst), 1);
    drop(writer_guard);

    // Writer phase persists the stashed device flow WITHOUT calling GitHub a second time.
    let start_reply = app.answer(call, Db::hold(&writer));
    assert_eq!(start_reply.status, 200);
    assert_eq!(gh.starts.load(Ordering::SeqCst), 1, "startDeviceFlow must not be called twice after off-writer prefetch");
    let start_json: Value = serde_json::from_slice(&start_reply.body).unwrap();
    let poll_token = start_json["poll_token"].as_str().unwrap().to_owned();

    // 2. Lock the SQLite writer while polling a `pending` flow on a reader: completes 100% on the reader!
    let raw_poll = RawRequest {
        method: "POST".into(),
        path: "/api/v1/auth/device/poll".into(),
        query: String::new(),
        headers: vec![("x-forwarded-for".into(), "10.9.0.2".into()), ("content-type".into(), "application/json".into())],
        body: json!({ "poll_token": poll_token }).to_string().into_bytes(),
    };
    let writer_guard = writer.lock();
    let (call, rdb) = app.enter(app.route("POST", "/api/v1/auth/device/poll"), raw_poll, Db::hold_reader(&reader)).unwrap_or_else(|_| panic!("enter failed"));
    let pending_reply = app.try_read(call, rdb).ok().expect("pending device/poll must succeed on reader without acquiring writer");
    assert_eq!(pending_reply.status, 200);
    let pending_json: Value = serde_json::from_slice(&pending_reply.body).unwrap();
    assert_eq!(pending_json["status"], "pending");
    assert_eq!(pending_json["interval"], 5);
    assert_eq!(gh.polls.load(Ordering::SeqCst), 1);
    drop(writer_guard);

    // 3. State-changing `slow_down` outcome escalates to writer and updates `device_flows.interval` without double-calling GitHub.
    *gh.poll_reply.lock().unwrap() = json!({ "status": "slow_down", "interval": 10 });
    let raw_slow = RawRequest {
        method: "POST".into(),
        path: "/api/v1/auth/device/poll".into(),
        query: String::new(),
        headers: vec![("x-forwarded-for".into(), "10.9.0.3".into()), ("content-type".into(), "application/json".into())],
        body: json!({ "poll_token": poll_token }).to_string().into_bytes(),
    };
    let writer_guard = writer.lock();
    let (call, rdb) = app.enter(app.route("POST", "/api/v1/auth/device/poll"), raw_slow, Db::hold_reader(&reader)).unwrap_or_else(|_| panic!("enter failed"));
    let escalated = app.try_read(call, rdb).err().expect("slow_down must escalate to writer");
    assert_eq!(gh.polls.load(Ordering::SeqCst), 2);
    drop(writer_guard);

    let slow_reply = app.answer(escalated, Db::hold(&writer));
    assert_eq!(slow_reply.status, 200);
    assert_eq!(gh.polls.load(Ordering::SeqCst), 2, "pollDeviceFlow must not be called twice on writer escalation");
    let slow_json: Value = serde_json::from_slice(&slow_reply.body).unwrap();
    assert_eq!(slow_json["interval"], 10);
}

#[tokio::test]
async fn submissions_route_is_quick_and_not_starved_by_other_saturation() {
    assert_eq!(class_of("POST", "/api/v1/leases/:id/submissions"), Class::Quick);

    let turns = Turns::new(16);
    // Saturate Class::Other admission cap completely.
    let mut others = Vec::new();
    while let Some(admitted) = turns.admit(Class::Other) {
        others.push(admitted);
    }
    assert!(!others.is_empty());
    assert!(turns.admit(Class::Other).is_none(), "Class::Other should be saturated");
    assert!(turns.admit(Class::Quick).is_some(), "Class::Quick (/submissions) must still admit under Class::Other saturation");

    // Verify turn scheduling prioritizes Class::Quick ahead of queued Class::Other waiters.
    let Place::Now(first) = turns.enter(Class::Other) else { panic!("free") };
    let order = Arc::new(Mutex::new(Vec::new()));
    let mut handles = Vec::new();
    for _ in 0..3 {
        let (place, order) = (turns.enter(Class::Other), order.clone());
        handles.push(tokio::spawn(async move {
            let t = place.turn().await.unwrap();
            order.lock().unwrap().push(Class::Other);
            drop(t);
        }));
    }
    let (quick_place, order_q) = (turns.enter(Class::Quick), order.clone());
    handles.push(tokio::spawn(async move {
        let t = quick_place.turn().await.unwrap();
        order_q.lock().unwrap().push(Class::Quick);
        drop(t);
    }));
    drop(first);
    for h in handles {
        h.await.unwrap();
    }
    assert_eq!(order.lock().unwrap()[0], Class::Quick, "Class::Quick must not be starved behind Class::Other");
}

#[test]
fn status_write_overload_write_errors_and_mcp_observability() {
    let api = Api::new();
    let comp_state = |body: &Value, name: &str| -> String {
        body["components"]
            .as_array()
            .unwrap()
            .iter()
            .find(|c| c["name"] == name)
            .unwrap()["state"]
            .as_str()
            .unwrap()
            .to_owned()
    };

    // Baseline healthy state: task-api, leasing, and mcp are all ok, incidents empty.
    let (st, body) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&body, "task-api"), "ok");
    assert_eq!(comp_state(&body, "leasing"), "ok");
    assert_eq!(comp_state(&body, "mcp"), "ok");
    assert!(body["incidents"].as_array().unwrap().is_empty());

    // #128844: a single isolated refusal must NOT degrade components while incidents is empty.
    api.env.app.record_write_refusal(false, 0);
    let direct = status_object(&api.env.app.ctx(Db::hold(&api.env.db))).unwrap();
    assert_eq!(comp_state(&direct, "task-api"), "ok");
    assert_eq!(comp_state(&direct, "leasing"), "ok");
    assert!(direct["incidents"].as_array().unwrap().is_empty());

    // Second refusal crosses the degraded threshold -> busts cached green /api/v1/status AND emits incident!
    api.env.app.record_write_refusal(false, 0);
    let (st, degraded) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&degraded, "task-api"), "degraded");
    assert_eq!(comp_state(&degraded, "leasing"), "degraded");
    assert!(!degraded["incidents"].as_array().unwrap().is_empty());

    // Advance past burst window (2 * CACHE_MS = 30s) -> recovers to ok.
    api.pass(35_000);
    let (st, recovered) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&recovered, "task-api"), "ok");
    assert!(recovered["incidents"].as_array().unwrap().is_empty());

    // #130237: sustained write-path HTTP 503 internal-error burst degrades task-api & leasing, emits incident, and busts cache.
    api.env.app.record_write_internal_error();
    api.env.app.record_write_internal_error();
    let (st, err_status) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&err_status, "task-api"), "degraded");
    assert_eq!(comp_state(&err_status, "leasing"), "degraded");
    assert!(
        err_status["incidents"]
            .as_array()
            .unwrap()
            .iter()
            .any(|i| i["summary"].as_str().unwrap_or("").contains("write failures")),
        "expected write-failure incident: {err_status}"
    );
    assert!(err_status.get("write_errors").is_some());

    api.pass(35_000);

    // #169297: active MCP corpus rebuild degrades `mcp` in both /api/v1/status and /api/v1/status/live and busts status cache.
    let (st, pre_mcp) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&pre_mcp, "mcp"), "ok");

    let job = api.env.app.heavy_job("mcp-corpus");
    let (st, mcp_rebuilding) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&mcp_rebuilding, "mcp"), "degraded");
    assert!(
        mcp_rebuilding["incidents"]
            .as_array()
            .unwrap()
            .iter()
            .any(|i| i["summary"].as_str().unwrap_or("").contains("MCP corpus")),
        "expected MCP rebuild incident: {mcp_rebuilding}"
    );
    let live = live_status_object(&api.env.app.ctx(Db::hold(&api.env.db))).unwrap();
    let live_mcp = live["service"]["components"]
        .as_array()
        .unwrap()
        .iter()
        .find(|c| c["name"] == "mcp")
        .unwrap();
    assert_eq!(live_mcp["state"], "degraded");
    drop(job);

    // After rebuild finishes, `mcp` recovers; recording `still-building` degrades `mcp` again.
    let (st, after_rebuild) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&after_rebuild, "mcp"), "ok");

    api.env.app.record_mcp_still_building();
    let (st, still_building_status) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st, 200);
    assert_eq!(comp_state(&still_building_status, "mcp"), "degraded");
    assert!(
        still_building_status["incidents"]
            .as_array()
            .unwrap()
            .iter()
            .any(|i| i["summary"].as_str().unwrap_or("").contains("still-building")),
        "expected still-building incident: {still_building_status}"
    );
}
