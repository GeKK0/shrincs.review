//! `dispatch.no_reoffer_release_reasons` as policy/dispatch.yaml ships it (ADR 0037 amendment of 2026-12-28, issue
//! 173903). Until then a task that a person released as `other`, `blocked-tool` or `blocked-knowledge` came straight
//! back to that person from `POST /leases/next`. `Env::new` loads the policy of this checkout, so these tests fail if
//! one of the three reasons leaves the list.
mod common;
use common::Env;
use rusqlite::params;
use serde_json::{Value, json};
use shrincs_api::{
    context::Ctx,
    db::Db,
    js::iso,
    leases::{claim_task, next_task, release},
    util::{Category, Error, Object},
};

const DECLINER: i64 = 7_300_001;
const SOMEONE_ELSE: i64 = 7_300_002;

fn obj(value: Value) -> Object {
    value.as_object().unwrap().clone()
}

fn agent() -> Value {
    json!({ "tool": "test-agent", "model": "acme/model-1", "autonomy": "supervised", "operator_reviewed": true, "protocol_version": "0.3.12" })
}

fn seed_person(ctx: &Ctx, id: i64, login: &str) {
    let at = iso(ctx.now());
    ctx.db
        .run(
            "INSERT INTO people (id, login, created_at, tier, tier_inputs, capability, updated_at)
             VALUES (?, ?, '2020-01-01T00:00:00.000Z', 'T2', '{}', '{\"tracks\":[\"cryptography\",\"general\"],\"tools\":[\"python\"]}', ?)",
            params![id, login, at],
        )
        .unwrap();
}

fn seed_question(ctx: &Ctx, id: &str, title: &str, priority: f64) {
    let at = iso(ctx.now());
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, available_at, imported_at, backlog)
             VALUES (?, 'lead-research', ?, 'Scope', 1, '[\"COD-example\"]', 'R4', '[]', 'cryptography', 'T1', '[]', 1, 0, ?, 'by-outcome', 'One PR', 'open', 0, ?, ?, 0)",
            params![id, title, priority, at, at],
        )
        .unwrap();
}

/// Two open questions and two people. Next-task ranks `TASK-800001` first: it has the higher priority.
fn two_questions(env: &Env) -> Ctx {
    let ctx = env.app.ctx(Db::hold(&env.db));
    ctx.db.run("DELETE FROM tasks", []).unwrap();
    seed_person(&ctx, DECLINER, "decliner");
    seed_person(&ctx, SOMEONE_ELSE, "someone-else");
    seed_question(&ctx, "TASK-800001", "Does the verifier reject a counter above the bound", 90.0);
    seed_question(&ctx, "TASK-800002", "Which hash input carries the leaf index", 60.0);
    ctx
}

/// The task and the lease that next-task gives.
fn next(ctx: &Ctx, person: i64, request: &str) -> (String, String) {
    let packet = next_task(ctx, person, &obj(json!({ "agent": agent() })), request).unwrap();
    (packet["task"]["id"].as_str().unwrap().to_owned(), packet["lease"]["id"].as_str().unwrap().to_owned())
}

fn release_as(ctx: &Ctx, person: i64, lease: &str, reason: &str, request: &str) {
    release(ctx, person, lease, &obj(json!({ "reason": reason })), request).unwrap();
}

#[test]
fn next_task_does_not_hand_a_task_back_to_the_person_who_released_it_as_other_or_blocked() {
    for reason in ["other", "blocked-tool", "blocked-knowledge"] {
        let env = Env::new();
        let ctx = two_questions(&env);

        let (task, lease) = next(&ctx, DECLINER, "next-1");
        assert_eq!(task, "TASK-800001", "{reason}");
        release_as(&ctx, DECLINER, &lease, reason, "release-1");

        // The other question, not the one just released.
        let (task, lease) = next(&ctx, DECLINER, "next-2");
        assert_eq!(task, "TASK-800002", "{reason}: the released task came back");
        release_as(&ctx, DECLINER, &lease, reason, "release-2");

        // Nothing is left for this person, and the reply says why.
        match next_task(&ctx, DECLINER, &obj(json!({ "agent": agent() })), "next-3") {
            Err(Error::Api(e)) => {
                assert_eq!(e.category, Category::NoWork, "{reason}");
                assert!(e.reason.as_deref().is_some_and(|r| r.contains("released-before")), "{reason}: {:?}", e.reason);
            }
            other => panic!("{reason}: expected no-work, got {other:?}"),
        }

        // Both questions stay on offer to everybody else.
        let (task, _) = next(&ctx, SOMEONE_ELSE, "next-4");
        assert_eq!(task, "TASK-800001", "{reason}");

        // A claim by name still works for the person who released.
        let claimed = claim_task(&ctx, DECLINER, &obj(json!({ "task": "TASK-800002", "agent": agent() })), "claim-1").unwrap();
        assert_eq!(claimed["task"]["id"], "TASK-800002", "{reason}");
    }
}

#[test]
fn a_task_released_for_lack_of_time_is_offered_to_the_same_person_again() {
    let env = Env::new();
    let ctx = two_questions(&env);

    let (task, lease) = next(&ctx, DECLINER, "next-1");
    assert_eq!(task, "TASK-800001");
    // `time-exhausted` says nothing about the task, and the sweeper sets it for a stale pull request: it is not in the list.
    release_as(&ctx, DECLINER, &lease, "time-exhausted", "release-1");

    let (task, _) = next(&ctx, DECLINER, "next-2");
    assert_eq!(task, "TASK-800001");
}
