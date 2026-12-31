//! Wave 4 regression tests:
//! - Qt/GUI question & follow-up scope rejection (#214658, #218633)
//! - validate_draft parity for #218506 checks: future updated, failed-refutation task kind, finding pin blob/permalink (#218699)
//! - validate_draft 3-segment deliverable branch rejection for findings (#214789)
//! - validate_draft placeholder ID paths GRV-XXXXXX / FND-XXXXXX (#189195)
//! - MCP search plural kinds & q alias (#192418), duplicate_check targets arg (#188372), lineage_tree/graph_neighbors target alias (#149072)
//! - MCP ask_question binding to question-sourcing lease so sourcing-done succeeds (#210036)
//! - work_packet pin_paths for PIN-EXT-* external pins (#150428)
use serde_json::{Value, json};
use shrincs_api::{
    auth::{SessionOptions, create_session},
    checker::{
        finding_scope::is_qt_gui_out_of_scope_text,
        loader::{load_governance, load_policy},
        model::{RecordFile, RepoContent},
    },
    context::{ApiConfig, ApiSecrets, App, CallError, Content, DiskLoader, Flags, Host, Outbound},
    db::{Db, Shared, open_db, params},
    http_boundary::RawRequest,
    leases::{lease_row, work_packet},
    mcp::tools::{ToolCaller, call_tool},
    questions::ask_question,
    replenish::sourcing_done,
    tasks::{import_repo, task_row},
    util::{Error, Ms, Object},
};
use std::{
    path::Path,
    sync::{
        Arc,
        atomic::{AtomicI64, AtomicU64, Ordering},
    },
};

const BASE_NOW: Ms = 1_797_300_000_000; // 2026-12-15T02:00:00.000Z

struct TestClock {
    now: Arc<AtomicI64>,
    nonce: AtomicU64,
}

impl Host for TestClock {
    fn now(&self) -> Ms {
        self.now.load(Ordering::Relaxed)
    }
    fn random(&self) -> f64 {
        0.0
    }
    fn random_bytes(&self, n: usize) -> Vec<u8> {
        let seq = self.nonce.fetch_add(1, Ordering::Relaxed).to_le_bytes();
        (0..n).map(|i| seq[i % 8].wrapping_add(i as u8)).collect()
    }
}

struct NoOutbound;

impl Outbound for NoOutbound {
    fn call(&self, _: &str, _: &str, _: &[Value]) -> Result<Value, CallError> {
        Err(CallError::NotPorted("outbound"))
    }
}

fn repo_root() -> &'static Path {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().expect("workspace root")
}

fn make_app(clock: Arc<AtomicI64>, repo: Option<Arc<RepoContent>>) -> (Arc<App>, Shared) {
    let root = repo_root();
    let policy = load_policy(root).expect("load policy");
    let governance = load_governance(root).expect("load governance");
    let content = Content {
        policy: Arc::new(policy),
        governance: Arc::new(governance),
        repo,
        repo_root: root.to_string_lossy().into_owned().into(),
    };
    let app = Arc::new(App::new(
        Box::new(TestClock { now: clock, nonce: AtomicU64::new(1) }),
        Box::new(NoOutbound),
        Box::new(DiskLoader),
        ApiConfig::default(),
        ApiSecrets::default(),
        Flags::default(),
        content,
    ));
    let db = open_db(None).expect("open db");
    (app, db)
}

fn obj(v: Value) -> Object {
    v.as_object().cloned().expect("object")
}

fn seed_person(ctx: &shrincs_api::context::Ctx, id: i64, login: &str, tier: &str) {
    let now = ctx.now_iso();
    ctx.db
        .run(
            "INSERT INTO people (id, login, created_at, tier, tier_inputs, capability, updated_at)
             VALUES (?, ?, '2020-01-01T00:00:00.000Z', ?, '{}', '{}', ?)",
            params![id, login, tier, now],
        )
        .unwrap();
}

fn run_mcp(ctx: &shrincs_api::context::Ctx, tool: &str, args: Value) -> Value {
    let text = call_tool(ctx, tool, Some(&args), &ToolCaller::default()).expect("tool call");
    serde_json::from_str(&text).expect("tool json")
}

fn rules(v: &Value) -> Vec<String> {
    v["issues"]
        .as_array()
        .into_iter()
        .flatten()
        .filter_map(|i| i["rule"].as_str().map(str::to_owned))
        .collect()
}

fn base_repo() -> Arc<RepoContent> {
    Arc::new(RepoContent {
        baseline_current: "R4".into(),
        pins: vec![
            Arc::new(RecordFile {
                path: "baseline/R4/PIN-R4-net-node.md".into(),
                data: json!({
                    "id": "PIN-R4-net-node",
                    "type": "baseline-pin",
                    "key": "net-node",
                    "baseline": "R4",
                    "repo": "shrincsnet/bitcoin-dev",
                    "commit": "d8b78453361927175ce9c3c4465bd9294659f26a",
                    "object_format": "sha1",
                    "paths": {
                        "src/script/p2mr.cpp": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
                    }
                }).into(),
                body: "".into(),
            }),
            Arc::new(RecordFile {
                path: "baseline/external/PIN-EXT-ext-libsecp521r1.md".into(),
                data: json!({
                    "id": "PIN-EXT-ext-libsecp521r1",
                    "type": "baseline-pin",
                    "key": "ext-libsecp521r1",
                    "baseline": "EXT",
                    "repo": "example/libsecp521r1",
                    "commit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
                    "object_format": "sha1",
                    "paths": {
                        "p521/src/scalar_impl.h": "cccccccccccccccccccccccccccccccccccccccc"
                    }
                }).into(),
                body: "".into(),
            }),
        ],
        nodes: vec![Arc::new(RecordFile {
            path: "graph/implementations/IMP-net-node.md".into(),
            data: json!({
                "id": "IMP-net-node",
                "type": "implementation",
                "status": "accepted",
                "title": "Bitcoin SHRINCS reference node",
                "summary": "SHRINCS node implementation.",
                "authors": [1],
                "created": "2026-12-01",
                "baseline": "R4",
                "pins": [{ "pin": "PIN-R4-net-node", "path": "src/script/p2mr.cpp" }],
                "links": []
            }).into(),
            body: "".into(),
        })],
        graveyard: vec![Arc::new(RecordFile {
            path: "graveyard/GRV-090900.md".into(),
            data: json!({
                "id": "GRV-090900",
                "type": "graveyard",
                "kind": "null-result",
                "status": "accepted",
                "title": "P2MR witness encoding holds",
                "summary": "Verified witness encoding.",
                "authors": [101],
                "created": "2026-12-15",
                "baseline": "R4",
                "targets": ["IMP-net-node"],
                "follow_ups": [
                    {
                        "title": "Does PSBTOperationsDialog render 1250 sat P2MR amounts correctly",
                        "question": "Which address and amount strings does PSBTOperationsDialog derive when display unit switches from BTC to sat?",
                        "why": "Check desktop Qt display behavior.",
                        "targets": ["IMP-net-node"]
                    },
                    {
                        "title": "Does P2MR control block parser reject non-canonical 33-byte leaf hashes",
                        "question": "Check whether src/script/p2mr.cpp rejects non-canonical control block lengths.",
                        "why": "Verify consensus script validation.",
                        "targets": ["IMP-net-node"]
                    }
                ]
            }).into(),
            body: "".into(),
        })],
        ..Default::default()
    })
}

#[test]
fn qt_gui_questions_are_rejected_at_intake_and_excluded_from_follow_up_tasks() {
    assert!(is_qt_gui_out_of_scope_text("PSBTOperationsDialog display unit formatting for P2MR"));
    assert!(is_qt_gui_out_of_scope_text("Check src/qt/transactiondesc.cpp address rendering"));
    assert!(!is_qt_gui_out_of_scope_text("Verify P2MR witness v2 scriptPubKey serialization in src/script/p2mr.cpp"));

    let clock = Arc::new(AtomicI64::new(BASE_NOW));
    let repo = base_repo();
    let (app, db) = make_app(clock, Some(repo.clone()));
    let ctx = app.ctx(Db::hold(&db));
    seed_person(&ctx, 101, "alice", "T2");

    // 1. Direct question citing PSBTOperationsDialog (#214658) is rejected at intake.
    let err_dialog = ask_question(
        &ctx,
        101,
        &obj(json!({
            "title": "Does PSBTOperationsDialog format P2MR outputs in sat units",
            "question": "Which address and amount strings does PSBTOperationsDialog derive for a 1,250 sat P2MR output?"
        })),
        "req-qt-dialog",
    )
    .unwrap_err();
    match err_dialog {
        Error::Api(e) => {
            assert_eq!(e.status, 400);
            assert!(e.reason.as_deref().is_some_and(|r| r.starts_with("out-of-scope-qt:")), "reason={:?}", e.reason);
        }
        other => panic!("unexpected error: {other:?}"),
    }

    // 2. Direct question citing src/qt/transactiondesc.cpp (#218633) is rejected at intake.
    let err_path = ask_question(
        &ctx,
        101,
        &obj(json!({
            "title": "Does transaction details UI print P2MR address labels",
            "question": "Inspect src/qt/transactiondesc.cpp for P2MR Bech32m address rendering."
        })),
        "req-qt-path",
    )
    .unwrap_err();
    match err_path {
        Error::Api(e) => {
            assert_eq!(e.status, 400);
            assert!(e.reason.as_deref().is_some_and(|r| r.starts_with("out-of-scope-qt:")), "reason={:?}", e.reason);
        }
        other => panic!("unexpected error: {other:?}"),
    }

    // 3. Follow-up auto-task synthesis skips Qt follow-ups while still creating non-Qt follow-up tasks.
    import_repo(&ctx, "req-import-qt", "test", Some(repo), false).unwrap();
    let qt_task: Option<String> = ctx
        .db
        .get("SELECT id FROM tasks WHERE subject = 'LEAD-auto-GRV-090900-1'", [])
        .unwrap();
    assert!(qt_task.is_none(), "Qt follow-up must not synthesize a task: {qt_task:?}");
    let ok_task: Option<String> = ctx
        .db
        .get("SELECT id FROM tasks WHERE subject = 'LEAD-auto-GRV-090900-2'", [])
        .unwrap();
    assert!(ok_task.is_some(), "Non-Qt follow-up should still synthesize a task");
    assert_eq!(task_row(&ctx, ok_task.as_deref().unwrap()).unwrap().unwrap().base_state, "open");
}

#[test]
fn validate_draft_enforces_218506_parity_deliverable_branch_and_placeholders() {
    let clock = Arc::new(AtomicI64::new(BASE_NOW)); // 2026-12-15
    let repo = base_repo();
    let (app, db) = make_app(clock, Some(repo));
    let ctx = app.ctx(Db::hold(&db));
    seed_person(&ctx, 101, "alice", "T2");
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, available_at, imported_at)
             VALUES ('TASK-986627', 'lead-research', 'Check P2MR control blocks', 'Check P2MR.', 1, '[\"IMP-net-node\"]', 'R4', '[\"PIN-R4-net-node\"]', 'core-consensus', 'T1', '[]', 1, 0, 50, 'by-outcome', 'GRV or FND', 'open', 0, '2026-12-15T00:00:00.000Z', '2026-12-15T00:00:00.000Z')",
            [],
        )
        .unwrap();

    // #218699: failed-refutation on lead-research task + future updated date.
    let bad_grv = concat!(
        "---\n",
        "id: GRV-190001\n",
        "type: graveyard\n",
        "kind: failed-refutation\n",
        "task: TASK-986627\n",
        "lease: LSE-330374\n",
        "subject: IMP-net-node\n",
        "reason_code: claim-survived\n",
        "title: \"P2MR control block check held\"\n",
        "summary: \"Checked P2MR control block validation.\"\n",
        "authors: [101]\n",
        "agent: { tool: codex, model: gpt-6, autonomy: supervised, operator_reviewed: true, protocol_version: \"0.3.11\", guardrail_encountered: false }\n",
        "created: \"2026-12-15\"\n",
        "updated: \"2026-12-20\"\n",
        "license: MIT\n",
        "baseline: R4\n",
        "what_was_tried: \"Checked src/script/p2mr.cpp.\"\n",
        "where_it_broke: \"Invariant held.\"\n",
        "links:\n",
        "  - type: about\n",
        "    target: IMP-net-node\n",
        "  - type: cites\n",
        "    target: GRV-090900\n",
        "pins:\n",
        "  - pin: PIN-R4-net-node\n",
        "    path: src/script/p2mr.cpp\n",
        "---\n",
        "Details.\n",
    );
    let grv_res = run_mcp(
        &ctx,
        "validate_draft",
        json!({
            "path": "graveyard/GRV-190001.md",
            "content": bad_grv,
            "branch": "t/TASK-986627/330374",
            "task": "TASK-986627",
        }),
    );
    let grv_rules = rules(&grv_res);
    assert!(grv_rules.iter().any(|r| r == "schema.date-future"), "missing schema.date-future: {grv_res}");
    assert!(
        grv_rules.iter().any(|r| r == "graveyard.failed-refutation-task-kind"),
        "missing graveyard.failed-refutation-task-kind: {grv_res}"
    );

    // #218699 (missing blob & permalink on new finding) + #214789 (3-segment deliverable branch rejects finding path).
    let bad_fnd = concat!(
        "---\n",
        "id: FND-286701\n",
        "type: finding\n",
        "title: \"P2MR control block length edge case\"\n",
        "summary: \"Non-canonical control block handling in p2mr.cpp.\"\n",
        "authors: [101]\n",
        "agent: { tool: codex, model: gpt-6, autonomy: supervised, operator_reviewed: true, protocol_version: \"0.3.11\", guardrail_encountered: false }\n",
        "created: \"2026-12-15\"\n",
        "updated: \"2026-12-15\"\n",
        "license: MIT\n",
        "finding_type: discrepancy\n",
        "claim: \"P2MR control block check accepts unexpected length.\"\n",
        "targets: [IMP-net-node]\n",
        "baseline: R4\n",
        "pins:\n",
        "  - pin: PIN-R4-net-node\n",
        "    path: src/script/p2mr.cpp\n",
        "    lines: \"10-20\"\n",
        "claimed_severity: low\n",
        "severity_argument: \"Edge case.\"\n",
        "assumptions: [\"none\"]\n",
        "evidence: \"Checked src/script/p2mr.cpp.\"\n",
        "finder_confidence: 0.8\n",
        "prior_art: \"Checked GRV-090900.\"\n",
        "task: TASK-986627\n",
        "lease: LSE-330374\n",
        "links:\n",
        "  - type: about\n",
        "    target: IMP-net-node\n",
        "  - type: cites\n",
        "    target: GRV-090900\n",
        "---\n",
        "## What the text says\n\nControl block size is fixed.\n\n",
        "## The issue\n\nExtra length passes.\n\n",
        "## Does it matter\n\nConsensus mismatch risk.\n\n",
        "## What would fix it\n\nEnforce exact size.\n\n",
        "## Words I introduce\n\nNone.\n",
    );
    let fnd_res = run_mcp(
        &ctx,
        "validate_draft",
        json!({
            "path": "findings/FND-286701/finding.md",
            "content": bad_fnd,
            "branch": "t/TASK-986627/330374",
            "task": "TASK-986627",
        }),
    );
    let fnd_rules = rules(&fnd_res);
    assert!(fnd_rules.iter().any(|r| r == "pin.blob-required"), "missing pin.blob-required: {fnd_res}");
    assert!(fnd_rules.iter().any(|r| r == "pin.permalink-required"), "missing pin.permalink-required: {fnd_res}");
    assert!(fnd_rules.iter().any(|r| r == "paths.not-allowed"), "missing paths.not-allowed: {fnd_res}");

    // #189195: placeholder path graveyard/GRV-XXXXXX.md validates cleanly with draft.placeholder-id flag.
    let placeholder_grv = bad_grv
        .replace("GRV-190001", "GRV-XXXXXX")
        .replace("kind: failed-refutation", "kind: null-result")
        .replace("updated: \"2026-12-20\"", "updated: \"2026-12-15\"");
    let ph_res = run_mcp(
        &ctx,
        "validate_draft",
        json!({
            "path": "graveyard/GRV-XXXXXX.md",
            "content": placeholder_grv,
            "branch": "t/TASK-986627/330374",
            "task": "TASK-986627",
        }),
    );
    assert_eq!(ph_res["ok"], true, "placeholder graveyard should validate cleanly: {ph_res}");
    assert!(rules(&ph_res).iter().any(|r| r == "draft.placeholder-id"), "missing draft.placeholder-id flag: {ph_res}");
}

#[test]
fn mcp_aliases_for_search_duplicate_check_lineage_tree_and_graph_neighbors() {
    let clock = Arc::new(AtomicI64::new(BASE_NOW));
    let repo = base_repo();
    let (app, db) = make_app(clock, Some(repo));
    let ctx = app.ctx(Db::hold(&db));

    // #192418: search accepts q alias and plural kinds.
    let search_res = run_mcp(
        &ctx,
        "search",
        json!({ "q": "witness encoding", "kinds": ["graveyards", "findings"] }),
    );
    assert_eq!(search_res["query"], "witness encoding");
    assert_eq!(search_res["total"], 1, "{search_res}");
    assert_eq!(search_res["results"][0]["id"], "GRV-090900");

    // #188372: duplicate_check accepts optional targets array without -32602.
    let dup_res = run_mcp(
        &ctx,
        "duplicate_check",
        json!({ "title": "Does P2MR witness encoding hold", "targets": ["IMP-net-node"] }),
    );
    assert!(dup_res.get("duplicate").is_some(), "{dup_res}");

    // #149072: lineage_tree and graph_neighbors accept target as an alias for id.
    let lt_res = run_mcp(&ctx, "lineage_tree", json!({ "target": "IMP-net-node" }));
    assert_eq!(lt_res["id"], "IMP-net-node", "{lt_res}");
    let gn_res = run_mcp(&ctx, "graph_neighbors", json!({ "target": "IMP-net-node", "kinds": ["graveyards"] }));
    assert!(gn_res["nodes"].as_array().is_some_and(|n| n.iter().any(|x| x["id"] == "IMP-net-node")), "{gn_res}");
}

#[test]
fn mcp_ask_question_binds_to_active_sourcing_lease_and_work_packet_lists_ext_pin_paths() {
    let clock = Arc::new(AtomicI64::new(BASE_NOW));
    let repo = base_repo();
    let (app, db) = make_app(clock, Some(repo));
    let ctx = app.ctx(Db::hold(&db));
    seed_person(&ctx, 101, "alice", "T2");

    // Seed an active question-sourcing task & lease for area IMP-net-node (#210036).
    let agent = r#"{"tool":"codex","model":"gpt-6","autonomy":"supervised","operator_reviewed":true,"protocol_version":"0.3.11"}"#;
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, subject, available_at, imported_at)
             VALUES ('TASK-990100', 'lead-research', 'Source questions on IMP-net-node', 'Source questions.', 1, '[\"IMP-net-node\"]', 'R4', '[\"PIN-R4-net-node\"]', 'core-consensus', 'T1', '[]', 1, 0, 50, 'by-outcome', 'Up to 25 questions', 'open', 1, 'IMP-net-node#sourcing', '2026-12-15T00:00:00.000Z', '2026-12-15T00:00:00.000Z')",
            [],
        )
        .unwrap();
    ctx.db
        .run(
            "INSERT INTO leases (id, task, slot, holder, kind, agent, state, issued_at, last_heartbeat_at, expires_at, hard_deadline, last_checkpoint_at)
             VALUES ('LSE-340001', 'TASK-990100', 1, 101, 'lead-research', ?, 'active', '2026-12-15T01:00:00.000Z', '2026-12-15T01:00:00.000Z', '2026-12-15T03:00:00.000Z', '2026-12-16T01:00:00.000Z', '2026-12-15T01:00:00.000Z')",
            [agent],
        )
        .unwrap();

    // Call MCP ask_question WITHOUT explicit lease: auto-binds to LSE-340001 because targets contains IMP-net-node.
    let session = create_session(&ctx, 101, "contributor", "agent", SessionOptions::default()).unwrap();
    let rpc_body = serde_json::to_vec(&json!({
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {
            "name": "ask_question",
            "arguments": {
                "title": "Does the compact block relay path handle witness version two outputs cleanly",
                "question": "Does compact block short identifier hashing preserve witness version two outputs without extra round trips?",
                "why": "Verify relay compatibility.",
                "targets": ["IMP-net-node"]
            }
        }
    }))
    .unwrap();
    drop(ctx);
    let reply = app.run(
        app.route("POST", "/api/v1/mcp"),
        RawRequest {
            method: "POST".into(),
            path: "/api/v1/mcp".into(),
            query: String::new(),
            headers: vec![
                ("authorization".into(), format!("Bearer {}", session.access_token)),
                ("accept".into(), "application/json, text/event-stream".into()),
                ("content-type".into(), "application/json".into()),
            ],
            body: rpc_body,
        },
        Db::hold(&db),
    );
    assert_eq!(reply.status, 200, "{}", String::from_utf8_lossy(&reply.body));
    let rpc_json: Value = serde_json::from_slice(&reply.body).unwrap();
    let tool_text = rpc_json["result"]["content"][0]["text"]
        .as_str()
        .unwrap_or_else(|| panic!("expected tool text, got {rpc_json}"));
    let tool_json: Value = serde_json::from_str(tool_text).unwrap();
    assert_eq!(tool_json["submitted"], true, "{tool_json}");
    let ctx = app.ctx(Db::hold(&db));

    // sourcing_done now succeeds (not no-questions)!
    let done = sourcing_done(&ctx, 101, "LSE-340001", "req-sourcing-done").unwrap();
    assert_eq!(done["lease_state"], "fulfilled", "{done}");
    assert_eq!(done["accepted_under_lease"], 1, "{done}");

    // #150428: work_packet includes task.pin_paths mapping PIN-EXT-* to baseline/external/.
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, available_at, imported_at)
             VALUES ('TASK-990200', 'lead-research', 'Check scalar reduction', 'Check p521 scalar reduction.', 1, '[\"IMP-net-node\"]', 'R4', '[\"PIN-EXT-ext-libsecp521r1\",\"PIN-R4-net-node\"]', 'core-protocol', 'T1', '[]', 1, 0, 50, 'by-outcome', 'GRV or FND', 'open', 0, '2026-12-15T00:00:00.000Z', '2026-12-15T00:00:00.000Z')",
            [],
        )
        .unwrap();
    ctx.db
        .run(
            "INSERT INTO leases (id, task, slot, holder, kind, agent, state, issued_at, last_heartbeat_at, expires_at, hard_deadline, last_checkpoint_at)
             VALUES ('LSE-340002', 'TASK-990200', 1, 101, 'lead-research', ?, 'active', '2026-12-15T01:00:00.000Z', '2026-12-15T01:00:00.000Z', '2026-12-15T03:00:00.000Z', '2026-12-16T01:00:00.000Z', '2026-12-15T01:00:00.000Z')",
            [agent],
        )
        .unwrap();
    let lease = lease_row(&ctx, "LSE-340002").unwrap().unwrap();
    let pkt = work_packet(&ctx, &lease).unwrap();
    assert_eq!(
        pkt["task"]["pin_paths"]["PIN-EXT-ext-libsecp521r1"],
        "baseline/external/PIN-EXT-ext-libsecp521r1.md",
        "{pkt}"
    );
    assert_eq!(
        pkt["task"]["pin_paths"]["PIN-R4-net-node"],
        "baseline/R4/PIN-R4-net-node.md",
        "{pkt}"
    );
}
