//! A call with several mission verdicts recomputes the paid account's tier once, at the end of its transaction, and leaves the
//! rows that one call per verdict leaves. A call with one verdict posts as before: `post_ledger` recomputes the tier after the
//! post, which reads the whole ledger of the account: 216 to 223 ms a post for the mission account on 2026-12-28
//! (swarm-efficiency audit, action T07-A1).
mod common;
use common::{Env, Temp, content_tree};
use serde_json::{Value, json};
use shrincs_api::{
    checker::loader,
    context::Ctx,
    db::Db,
    graveyard_mission::{claim_mission_batch, enroll_graveyard_mission, submit_mission_verdicts},
    ops::{LedgerInput, ledger_batch, post_ledger, reverse_ledger},
    throughput::SCHNITZEL_ID,
    util::{Category, Error, Object},
};
use std::{fs, sync::Arc};

const RECORDS: [&str; 3] = ["GRV-000101", "GRV-000102", "GRV-000103"];
/// Inputs of an account at T1, as a sign-in stores them.
const ENTRY_MET: &str = r#"{"account_age_days":4000,"contributions":100,"distinct_months":12,"entry_bar_met":true}"#;
/// Inputs stored while an entry bar kept the account at T0. No bar is in force now, so the next recompute gives T1 (ADR 4004).
const ENTRY_NOT_MET: &str = r#"{"account_age_days":4000,"contributions":100,"distinct_months":12,"entry_bar_met":false}"#;

fn obj(v: Value) -> Object {
    v.as_object().unwrap().clone()
}

fn make_grv(id: &str, author: i64) -> String {
    format!(
        r#"---
id: "{id}"
type: "graveyard"
title: "Record {id}"
summary: "Null result {id}."
authors: [{author}]
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
created: "2026-12-12"
updated: "2026-12-12"
baseline: "R0"
pins:
  - pin: "PIN-R0-bip"
links:
  - type: "about"
    target: "TASK-033982"
license: "MIT"
kind: "null-result"
subject: "TASK-033982"
reason_code: "claim-survived"
what_was_tried: "Checked pinned spec."
where_it_broke: "No issue observed."
reusable_parts: "None."
---

# {id}
"#
    )
}

/// The mission with three records leased to its account.
struct Mission {
    ctx: Ctx,
    leases: Vec<String>,
    _env: Env,
    _tmp: Temp,
}

impl Mission {
    /// `tier` and `tier_inputs` are what the row of the mission account holds before the verdicts.
    fn new(tier: &str, tier_inputs: &str) -> Mission {
        let env = Env::new();
        let tmp = Temp::new();
        let root = tmp.join("tree");
        content_tree(&root, Some("TASK-033982"));
        fs::create_dir_all(root.join("graveyard")).unwrap();
        for (i, id) in RECORDS.iter().enumerate() {
            fs::write(root.join(format!("graveyard/{id}.md")), make_grv(id, 880_101 + i as i64)).unwrap();
        }
        let repo = Arc::new(loader::load_repo(&root).unwrap());
        let ctx = env.app.ctx(Db::hold(&env.db)).replace_content(|c| c.repo = Some(repo));
        person(&ctx, SCHNITZEL_ID, "Schnitzel", tier, tier_inputs);
        enroll_graveyard_mission(&ctx, ctx.repo.as_deref()).unwrap();
        let claimed = claim_mission_batch(&ctx, SCHNITZEL_ID, &obj(json!({ "grv_ids": RECORDS, "agent": { "model": "deepseek-r1" } })), "req-claim").unwrap();
        let leases = claimed["leases"].as_array().unwrap().iter().map(|l| l["lease_id"].as_str().unwrap().to_owned()).collect::<Vec<_>>();
        assert_eq!(leases.len(), RECORDS.len());
        count_tier_writes(&ctx);
        Mission { ctx, leases, _env: env, _tmp: tmp }
    }
    fn submit(&self, body: Value, request_id: &str) -> Result<Value, Error> {
        submit_mission_verdicts(&self.ctx, SCHNITZEL_ID, &obj(body), request_id)
    }
    fn rows(&self, sql: &str) -> Vec<Value> {
        self.ctx.db.all::<Value>(sql, []).unwrap()
    }
    fn account(&self) -> Vec<Value> {
        self.rows(&format!("SELECT * FROM people WHERE id = {SCHNITZEL_ID}"))
    }
    /// Every table but the audit log, row for row.
    fn tables(&self) -> Vec<(String, Vec<Value>)> {
        let names = self.ctx.db.all::<String>("SELECT name FROM sqlite_schema WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name != 'audit' ORDER BY name", []).unwrap();
        names.into_iter().map(|name| { let rows = self.rows(&format!("SELECT * FROM \"{name}\" ORDER BY rowid")); (name, rows) }).collect()
    }
    /// The audit log without the entries of tiers and without what depends on where those stand (`seq` and the hashes).
    fn audit_but_tiers(&self) -> Vec<Value> {
        self.rows("SELECT at, actor, op, object, prior_state, new_state, reason, request_id, data FROM audit WHERE op != 'person.tier' ORDER BY seq")
    }
}

fn person(ctx: &Ctx, id: i64, login: &str, tier: &str, tier_inputs: &str) {
    ctx.db
        .run(
            "INSERT INTO people (id, login, created_at, tier, tier_inputs, updated_at) VALUES (?, ?, '2015-01-01T00:00:00.000Z', ?, ?, '2026-12-01T00:00:00.000Z')",
            rusqlite::params![id, login, tier, tier_inputs],
        )
        .unwrap();
}

/// From here on, every write of a recomputed tier (`store_tier`) leaves a row in `tier_writes`.
fn count_tier_writes(ctx: &Ctx) {
    ctx.db
        .batch(
            "CREATE TEMP TABLE tier_writes (person INTEGER NOT NULL);
             CREATE TEMP TRIGGER tier_write AFTER UPDATE OF tier_checked_at ON people BEGIN INSERT INTO tier_writes VALUES (NEW.id); END;",
        )
        .unwrap();
}
fn tier_writes(ctx: &Ctx, person: i64) -> i64 {
    ctx.db.count("SELECT COUNT(*) FROM tier_writes WHERE person = ?", [person]).unwrap()
}

fn confirm(lease: &str) -> Value {
    json!({ "lease": lease, "decision": "confirm", "reasoning": "The null result holds.", "model": "deepseek-r1" })
}
fn misalignment(lease: &str) -> Value {
    json!({ "lease": lease, "decision": "misalignment", "reasoning": "The record checked the wrong pin.", "model": "deepseek-r1" })
}

#[test]
fn a_call_with_three_verdicts_recomputes_the_tier_once_and_leaves_what_three_calls_leave() {
    let batch = Mission::new("T1", ENTRY_MET);
    let verdicts = json!({ "verdicts": batch.leases.iter().map(|l| confirm(l)).collect::<Vec<_>>() });
    let res = batch.submit(verdicts.clone(), "req").unwrap();
    assert_eq!(res["processed"], 3);
    assert!(res["verdicts"].as_array().unwrap().iter().all(|v| v["paid_centipoints"] == 25));
    assert_eq!(tier_writes(&batch.ctx, SCHNITZEL_ID), 1, "one recompute for the call");

    // One call per verdict recomputes after every post: that is `post_ledger`, as a call with several verdicts was before.
    let single = Mission::new("T1", ENTRY_MET);
    for lease in &single.leases {
        single.submit(confirm(lease), "req").unwrap();
    }
    assert_eq!(tier_writes(&single.ctx, SCHNITZEL_ID), 3);

    // The tier did not change, so not one row differs, the audit log and its hashes included.
    assert_eq!(batch.tables(), single.tables());
    let audit = "SELECT * FROM audit ORDER BY seq";
    assert_eq!(batch.rows(audit), single.rows(audit));
    assert!(batch.rows("SELECT 1 FROM audit WHERE op = 'person.tier'").is_empty());
    assert_eq!(batch.rows("SELECT 1 FROM ledger").len(), 3);
    let account = &batch.account()[0];
    assert_eq!(account["tier"], "T1");
    assert_eq!(account["tier_checked_at"], batch.ctx.now_iso());
    let inputs: Value = serde_json::from_str(account["tier_inputs"].as_str().unwrap()).unwrap();
    assert_eq!(inputs["centipoints"], 75);

    // The same call again pays nothing, so nothing is recomputed.
    let again = batch.submit(verdicts, "req-again").unwrap();
    assert!(again["verdicts"].as_array().unwrap().iter().all(|v| v["replayed"] == true));
    assert_eq!(tier_writes(&batch.ctx, SCHNITZEL_ID), 1);
}

#[test]
fn a_tier_that_changes_in_a_call_is_audited_once_after_the_entries_of_the_call() {
    // The first post lifts the account from T0. The second verdict opens a misalignment and its task after that.
    let verdicts = |m: &Mission| [confirm(&m.leases[0]), misalignment(&m.leases[1]), confirm(&m.leases[2])];
    let tiers = "SELECT seq, actor, object, prior_state, new_state, reason, request_id, at, json_extract(data, '$.inputs.centipoints') AS centipoints FROM audit WHERE op = 'person.tier'";
    let tier = |seq: i64, centipoints: i64, at: String| json!({
        "seq": seq, "actor": "system:tier", "object": format!("u{SCHNITZEL_ID}"), "prior_state": "T0", "new_state": "T1", "reason": "outcome", "request_id": "req",
        "at": at, "centipoints": centipoints,
    });

    let batch = Mission::new("T0", ENTRY_NOT_MET);
    let res = batch.submit(json!({ "verdicts": verdicts(&batch) }), "req").unwrap();
    assert!(res["verdicts"][1]["misalignment_id"].is_string() && res["verdicts"][1]["verification_task_id"].is_string(), "{res}");
    assert_eq!(tier_writes(&batch.ctx, SCHNITZEL_ID), 1);
    // The one entry is the last of the call and holds the inputs after all three posts.
    let last = batch.ctx.db.count("SELECT MAX(seq) FROM audit", []).unwrap();
    assert_eq!(batch.rows(tiers), [tier(last, 75, batch.ctx.now_iso())]);
    assert_eq!(batch.account()[0]["tier"], "T1");

    // One call per verdict, as before: its entry follows the first post at once, before the verdict's own entry, and holds the
    // inputs of that moment.
    let single = Mission::new("T0", ENTRY_NOT_MET);
    for verdict in verdicts(&single) {
        single.submit(verdict, "req").unwrap();
    }
    assert_eq!(tier_writes(&single.ctx, SCHNITZEL_ID), 3);
    let first_post = single.ctx.db.count("SELECT MIN(seq) FROM audit WHERE op = 'ledger.post'", []).unwrap();
    assert_eq!(single.rows(tiers), [tier(first_post + 1, 25, single.ctx.now_iso())]);
    assert_eq!(single.rows(&format!("SELECT op FROM audit WHERE seq = {}", first_post + 2)), [json!({ "op": "mission.verdict" })]);

    // Every row of every table is the same, the misalignment and its task included, and so is every other audit entry, in order.
    assert_eq!(batch.tables(), single.tables());
    assert_eq!(batch.audit_but_tiers(), single.audit_but_tiers());
    assert_eq!(batch.rows("SELECT 1 FROM misalignments").len(), 1);
}

#[test]
fn a_call_that_fails_posts_nothing_and_leaves_the_tier_as_it_was() {
    let m = Mission::new("T0", ENTRY_NOT_MET);
    let before = m.account();
    let err = m.submit(json!({ "verdicts": [confirm(&m.leases[0]), confirm("GML-999999")] }), "req-fail").unwrap_err();
    assert!(matches!(&err, Error::Api(e) if e.category == Category::InvalidInput && e.reason.as_deref() == Some("not-found: GML-999999")), "{err:?}");
    assert_eq!(m.account(), before);
    assert!(m.rows("SELECT 1 FROM ledger").is_empty());
    assert!(m.rows("SELECT 1 FROM audit WHERE request_id = 'req-fail'").is_empty());
    assert_eq!(tier_writes(&m.ctx, SCHNITZEL_ID), 0);

    // The verdict that was rolled back is still open, and paying it brings the tier up to date.
    let res = m.submit(confirm(&m.leases[0]), "req-retry").unwrap();
    assert_eq!(res["verdicts"][0]["paid_centipoints"], 25);
    assert_eq!(m.account()[0]["tier"], "T1");
}

#[test]
fn a_batch_recomputes_each_recipient_once_and_leaves_what_single_posts_leave() {
    let (first, second, unknown) = (910_001, 910_002, 910_003);
    let entry = |person: i64, centipoints: f64, subject: &str| LedgerInput {
        person, centipoints, event: "finding-accepted".into(), subject: subject.into(), agent: Value::Null, reversal_reason: None,
    };
    // `second` is paid first: the audit entries of the tiers come in the order of the first post.
    let posts = [entry(second, 300.0, "FND-000001"), entry(first, 150.0, "FND-000002"), entry(unknown, 100.0, "FND-000003"), entry(second, 200.0, "FND-000004")];
    let start = || {
        let env = Env::new();
        let ctx = env.app.ctx(Db::hold(&env.db));
        person(&ctx, first, "first", "T1", ENTRY_MET);
        person(&ctx, second, "second", "T1", ENTRY_MET);
        count_tier_writes(&ctx);
        (env, ctx)
    };
    let people = |ctx: &Ctx| ctx.db.all::<Value>("SELECT * FROM people ORDER BY id", []).unwrap();
    let ledger = |ctx: &Ctx| ctx.db.all::<Value>("SELECT * FROM ledger ORDER BY seq", []).unwrap();
    let tiers = |ctx: &Ctx| ctx.db.all::<Value>("SELECT object, prior_state, new_state, request_id FROM audit WHERE op = 'person.tier' ORDER BY seq", []).unwrap();

    let (_env, batch) = start();
    let seqs = ledger_batch(&batch, "req", |ledger| {
        let seqs = posts.iter().map(|e| ledger.post(&batch, e, "system:test", "req", None)).collect::<Result<Vec<_>, _>>()?;
        // Until the batch ends, the rows hold the tiers from before it.
        assert!(people(&batch).iter().all(|p| p["tier"] == "T1" && p["tier_checked_at"].is_null()));
        Ok(seqs)
    })
    .unwrap();
    assert_eq!((tier_writes(&batch, first), tier_writes(&batch, second), tier_writes(&batch, unknown)), (1, 1, 0));

    let (_env, single) = start();
    let single_seqs = posts.iter().map(|e| post_ledger(&single, e, "system:test", "req", None).unwrap()).collect::<Vec<_>>();
    assert_eq!((tier_writes(&single, first), tier_writes(&single, second), tier_writes(&single, unknown)), (1, 2, 0));

    assert_eq!(seqs, single_seqs);
    assert_eq!(people(&batch), people(&single));
    assert_eq!(ledger(&batch), ledger(&single));
    assert!(people(&batch).iter().all(|p| p["tier"] == "T2"));
    let moved = |id: i64| json!({ "object": format!("u{id}"), "prior_state": "T1", "new_state": "T2", "request_id": "req" });
    assert_eq!(tiers(&batch), [moved(second), moved(first)]);
    assert_eq!(tiers(&single), [moved(second), moved(first)]);

    // A batch that fails leaves no post and no tier.
    let (_env, failed) = start();
    let before = people(&failed);
    let err = ledger_batch(&failed, "req", |ledger| {
        ledger.post(&failed, &posts[0], "system:test", "req", None)?;
        ledger.post(&failed, &entry(first, 0.5, "FND-000005"), "system:test", "req", None)
    });
    assert!(err.is_err());
    assert_eq!(people(&failed), before);
    assert!(ledger(&failed).is_empty());

    // A tier that changes and changes back within a batch ends as after single posts, with no audit entry where those leave two.
    let credit = entry(first, 150.0, "FND-000002");
    let reversal = |seq: i64| (LedgerInput { centipoints: -150.0, event: "reversal".into(), reversal_reason: Some("Manual reversal requested by system:test".into()), ..credit.clone() }, Some(seq));
    let (_env, back) = start();
    ledger_batch(&back, "req", |ledger| {
        let (entry, reverses) = reversal(ledger.post(&back, &credit, "system:test", "req", None)?);
        ledger.post(&back, &entry, "system:test", "req", reverses)
    })
    .unwrap();
    let (_env, forth) = start();
    let seq = post_ledger(&forth, &credit, "system:test", "req", None).unwrap();
    reverse_ledger(&forth, seq, "system:test", "req").unwrap();
    assert_eq!(people(&back), people(&forth));
    assert_eq!(ledger(&back), ledger(&forth));
    assert!(people(&back).iter().all(|p| p["tier"] == "T1"));
    assert!(tiers(&back).is_empty());
    assert_eq!(tiers(&forth).iter().map(|t| t["new_state"].as_str().unwrap()).collect::<Vec<_>>(), ["T2", "T1"]);
}
