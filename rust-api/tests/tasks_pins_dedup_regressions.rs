//! Regression tests for Wave 1 Track `api` Package 2 (`api_leases_core-tasks-pins-dedup`):
//! - #183271, #164867, #186045, #173005: baseline-pin normalization across follow-up, ask, replenishment, catalog, and `update_synthetic`
//! - #150029: `PreparedSimilarity` Jaccard dedup in follow-up auto-tasking & graveyard summary/what_was_tried screening in `sourced_duplicate`
//! - #133691: `check_task_claimability` omitting `claim_command` for `review_kinds` (`object-review`, `finding-review`)
mod common;

use common::{Env, Temp, content_tree};
use serde_json::{Value, json};
use shrincs_api::checker::packed_json::Json;
use shrincs_api::{
    checker::{
        follow_ups::{DerivedLead, auto_task_follow_ups, auto_task_follow_ups_in_repo, follow_up_policy},
        loader,
        model::{FindingBundle, RecordFile, RepoContent},
        pins::{build_pin_map, check_node_pin_citations},
    },
    db::Db,
    implementers::{AskInput, AskKind, ask_target_pins, store_ask},
    issue_map::{CallerFilterInput, check_task_claimability},
    replenish::{replenish, sourced_duplicate_of},
    task_catalog::one_task_public,
    tasks::{SynthSpec, already_reported_retire_after, ensure_synthetic, import_repo, normalize_pins_for_baseline},
};
use std::{collections::HashSet, fs, sync::Arc};

fn rec(path: &str, data: Value) -> Arc<RecordFile> {
    Arc::new(RecordFile { path: path.into(), data: data.into(), body: "body".into() })
}

fn pin_rec(id: &str, baseline: &str, key: &str) -> Arc<RecordFile> {
    rec(
        &format!("baseline/{id}.md"),
        json!({
            "id": id,
            "baseline": baseline,
            "key": key,
            "repo": "shrincsnet/example",
            "commit": "0123456789abcdef0123456789abcdef01234567",
            "paths": {},
        }),
    )
}

#[test]
fn normalize_pins_for_baseline_remaps_r1_preserves_ext_and_drops_unmappable() {
    let pins = vec![
        pin_rec("PIN-R1-net-node", "R1", "net-node"),
        pin_rec("PIN-R4-net-node", "R4", "net-node"),
        pin_rec("PIN-R1-legacy-only", "R1", "legacy-only"),
        pin_rec("PIN-EXT-liboqs", "EXT", "liboqs"),
    ];
    let repo = RepoContent {
        baseline_current: "R4".into(),
        pins: pins.clone(),
        ..RepoContent::default()
    };
    let input: Vec<String> = ["PIN-R1-net-node", "PIN-EXT-liboqs", "PIN-R1-legacy-only", "PIN-R4-net-node"]
        .into_iter()
        .map(str::to_owned)
        .collect();
    let normalized = normalize_pins_for_baseline(&repo, "R4", &input);
    assert_eq!(normalized, vec!["PIN-R4-net-node", "PIN-EXT-liboqs"]);

    // Every emitted pin must pass `check_node_pin_citations` for baseline R4 with zero errors.
    let pin_data: Vec<&Json> = pins.iter().map(|p| &*p.data).collect();
    let pin_map = build_pin_map(pin_data);
    let refs_val: Vec<Value> = normalized.iter().map(|id| json!({ "pin": id })).collect();
    let refs: Vec<&Value> = refs_val.iter().collect();
    let issues = check_node_pin_citations("tasks/TASK-900001.md", Some("R4"), &refs, &pin_map);
    assert!(issues.is_empty(), "normalized pins must pass check_node_pin_citations, got: {issues:?}");
}

#[test]
fn synthetic_follow_up_ask_replenish_and_update_emit_valid_r4_pins() {
    let tmp = Temp::new();
    let root = tmp.join("r4-repo");
    content_tree(&root, None);

    // Move checkout baseline to R4 with R1, R4, unmappable R1, and EXT pins.
    fs::write(root.join("baseline/CURRENT"), "R4\n").unwrap();
    fs::write(
        root.join("baseline/PIN-R1-net-node.md"),
        "---\nid: PIN-R1-net-node\nbaseline: R1\nkey: net-node\nrepo: shrincsnet/net-node\ncommit: 1111111111111111111111111111111111111111\npaths: {}\n---\n",
    )
    .unwrap();
    fs::write(
        root.join("baseline/PIN-R4-net-node.md"),
        "---\nid: PIN-R4-net-node\nbaseline: R4\nkey: net-node\nrepo: shrincsnet/net-node\ncommit: 4444444444444444444444444444444444444444\npaths: {}\n---\n",
    )
    .unwrap();
    fs::write(
        root.join("baseline/PIN-R1-legacy-only.md"),
        "---\nid: PIN-R1-legacy-only\nbaseline: R1\nkey: legacy-only\nrepo: shrincsnet/legacy\ncommit: 2222222222222222222222222222222222222222\npaths: {}\n---\n",
    )
    .unwrap();
    fs::write(
        root.join("baseline/PIN-EXT-liboqs.md"),
        "---\nid: PIN-EXT-liboqs\nbaseline: EXT\nkey: liboqs\nrepo: open-quantum-safe/liboqs\ncommit: 3333333333333333333333333333333333333333\npaths: {}\n---\n",
    )
    .unwrap();

    // Graph node still citing R1 pins + EXT pin.
    fs::create_dir_all(root.join("graph/concepts")).unwrap();
    fs::write(
        root.join("graph/concepts/CON-r1-pinned.md"),
        "---\nid: CON-r1-pinned\ntype: concept\nstatus: accepted\ntitle: Legacy R1 concept\nauthors: [1]\ncreated: '2026-12-01T00:00:00.000Z'\nbaseline: R1\npins:\n  - pin: PIN-R1-net-node\n  - pin: PIN-R1-legacy-only\n  - pin: PIN-EXT-liboqs\n---\nNode body.\n",
    )
    .unwrap();

    // A graveyard record raising a proposed follow-up targeting the R1-pinned node.
    fs::create_dir_all(root.join("graveyard")).unwrap();
    fs::write(
        root.join("graveyard/GRV-900501.md"),
        "---\nid: GRV-900501\nkind: null-result\ntitle: Checked legacy boundary\nsummary: Boundary held on R1\nauthors: [1001]\ncreated: '2026-12-12T00:00:00.000Z'\nbaseline: R1\ntargets:\n  - CON-r1-pinned\npins:\n  - pin: PIN-R1-net-node\n  - pin: PIN-R1-legacy-only\nfollow_ups:\n  - title: Verify witness length limits under R4 mempool relay\n    question: Does the R4 mempool relay enforce witness length limits identically for P2MR transactions?\n    why: Check R4 relay consistency\n    targets:\n      - CON-r1-pinned\n---\nBody.\n",
    )
    .unwrap();

    let env = Env::with(&root, Box::new(common::Nobody));
    let ctx = env.app.ctx(Db::hold(&env.db));
    let repo = ctx.repo.as_ref().unwrap();
    let pin_data: Vec<&Json> = repo.pins.iter().map(|p| &*p.data).collect();
    let pin_map = build_pin_map(pin_data);
    let assert_valid_r4_pins = |pins: &[String]| {
        assert_eq!(pins, &["PIN-R4-net-node", "PIN-EXT-liboqs"]);
        let refs_val: Vec<Value> = pins.iter().map(|id| json!({ "pin": id })).collect();
        let refs: Vec<&Value> = refs_val.iter().collect();
        let issues = check_node_pin_citations("tasks/TASK-synth.md", Some("R4"), &refs, &pin_map);
        assert!(issues.is_empty(), "emitted pins failed check_node_pin_citations: {issues:?}");
    };

    // 1. Follow-up synthetic task emitted valid R4 pins.
    let (fu_id, fu_baseline, fu_pins_raw): (String, String, String) = ctx
        .db
        .get("SELECT id, baseline, pins FROM tasks WHERE synthetic = 1 AND subject = 'LEAD-auto-GRV-900501-1'", [])
        .unwrap()
        .expect("follow-up task should be synthesized");
    assert_eq!(fu_baseline, "R4");
    let fu_pins: Vec<String> = serde_json::from_str(&fu_pins_raw).unwrap();
    assert_valid_r4_pins(&fu_pins);

    // 2. `ask_target_pins` and `store_ask` normalize R1 target pins to R4.
    let ask_pins = ask_target_pins(&ctx, &["CON-r1-pinned".into()]);
    assert_valid_r4_pins(&ask_pins);
    let entry = store_ask(
        &ctx,
        AskKind::Question,
        1002,
        AskInput {
            title: "Verify R4 block template weight".into(),
            question: "How does R4 block template assembly account for P2MR witness weight?".into(),
            why: Some("Check consensus alignment".into()),
            targets: vec!["CON-r1-pinned".into()],
            subject: "CON-r1-pinned".into(),
        },
        true,
        "req-ask",
    )
    .unwrap();
    let ask_task_id = entry.round_task.expect("ask task opened");
    let (ask_bl, ask_raw): (String, String) = ctx
        .db
        .get("SELECT baseline, pins FROM tasks WHERE id = ?", [&ask_task_id])
        .unwrap()
        .unwrap();
    assert_eq!(ask_bl, "R4");
    let stored_ask_pins: Vec<String> = serde_json::from_str(&ask_raw).unwrap();
    assert_valid_r4_pins(&stored_ask_pins);

    // 3. Replenishment sourcing tasks normalize area pins to R4.
    let rep = replenish(&ctx, "req-rep", true).unwrap();
    for tid in &rep.opened {
        let (bl, raw): (String, String) = ctx.db.get("SELECT baseline, pins FROM tasks WHERE id = ?", [tid]).unwrap().unwrap();
        let pins: Vec<String> = serde_json::from_str(&raw).unwrap();
        let refs_val: Vec<Value> = pins.iter().map(|id| json!({ "pin": id })).collect();
        let refs: Vec<&Value> = refs_val.iter().collect();
        let issues = check_node_pin_citations("tasks/TASK-sourcing.md", Some(&bl), &refs, &pin_map);
        assert!(issues.is_empty(), "sourcing task {tid} emitted invalid pins {pins:?}: {issues:?}");
    }

    // 4. `one_task_public` normalizes stale R1 pins on synthetic tasks on read, AND `update_synthetic` + re-import repair open tasks in DB!
    ctx.db
        .run(
            "UPDATE tasks SET pins = '[\"PIN-R1-net-node\",\"PIN-R1-legacy-only\",\"PIN-EXT-liboqs\"]' WHERE id IN (?, ?)",
            [&fu_id, &ask_task_id],
        )
        .unwrap();
    let pub_fu = one_task_public(&ctx, &fu_id).unwrap().unwrap();
    let pub_pins: Vec<String> = serde_json::from_value(pub_fu["pins"].clone()).unwrap();
    assert_valid_r4_pins(&pub_pins);

    let fresh_repo = Arc::new(loader::load_repo(&root).unwrap());
    import_repo(&ctx, "req-reimport", "system:import", Some(fresh_repo), true).unwrap();
    for id in [&fu_id, &ask_task_id] {
        let raw: String = ctx.db.get("SELECT pins FROM tasks WHERE id = ?", [id]).unwrap().unwrap();
        let repaired: Vec<String> = serde_json::from_str(&raw).unwrap();
        assert_valid_r4_pins(&repaired);
    }
}

#[test]
fn follow_up_jaccard_dedup_and_sourced_graveyard_summary_screening() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    let pol = follow_up_policy(&ctx.policy);

    // SEC-15 / SEC-29 anti-sybil threshold must remain intact.
    assert_eq!(already_reported_retire_after(&ctx), 3);

    let make_lead = |id: &str, title: &str, question: &str, targets: &[&str]| DerivedLead {
        id: id.into(),
        source: "GRV-1".into(),
        source_path: "graveyard/GRV-1.md".into(),
        index: 1,
        title: title.into(),
        question: question.into(),
        why: "check".into(),
        targets: targets.iter().map(|s| (*s).into()).collect(),
        severity_guess: None,
        suggested_kind: "lead-research".into(),
        credited: [1001].into(),
        record: None,
        created: "2026-12-15T00:00:00.000Z".into(),
        state: "proposed".into(),
        promoted_to: None,
    };

    // 1. Near-duplicate proposed follow-ups (high Jaccard, not exact normalised match) collapse to the first.
    let lead_a = make_lead(
        "LEAD-auto-GRV-1-1",
        "Verify checksigmux witness stack limit enforcement during script validation",
        "Does checksigmux script validation enforce witness stack depth limits for every signature branch?",
        &["CON-target-a"],
    );
    let lead_a_near = make_lead(
        "LEAD-auto-GRV-2-1",
        "Verify checksigmux witness stack limit enforcement during script validation now",
        "Does checksigmux script validation enforce witness stack depth limits for every signature branch cleanly?",
        &["CON-target-a"],
    );
    let selected = auto_task_follow_ups(&[lead_a.clone(), lead_a_near], &pol, &HashSet::new(), &HashSet::new()).unwrap();
    assert_eq!(selected.len(), 1);
    assert_eq!(selected[0].id, "LEAD-auto-GRV-1-1");

    // 2. Corpus screening against merged findings, graveyard records, and tasks on overlapping targets.
    let corpus_repo = RepoContent {
        baseline_current: "R4".into(),
        findings: vec![FindingBundle {
            dir: "findings/FND-1".into(),
            finding: rec(
                "findings/FND-1/finding.md",
                json!({
                    "id": "FND-1",
                    "title": "Unbounded merkle authentication path allocation in witness parser",
                    "claim": "The witness parser allows unbounded merkle authentication path allocations when decoding P2MR scripts.",
                    "targets": ["CON-target-a"],
                }),
            ),
            reviews: vec![],
            decisions: vec![],
            withdrawal: None,
            evidence: vec![],
        }],
        graveyard: vec![
            rec(
                "graveyard/GRV-active.md",
                json!({
                    "id": "GRV-active",
                    "kind": "null-result",
                    "baseline": "R4",
                    "title": "Generic null result title",
                    "summary": "Verified canonical WOTS checksum overflow boundary holds under all parameter sets",
                    "what_was_tried": "Exhaustive fuzzing of FORS tree leaf index truncation boundary in libshrincs",
                    "targets": ["CON-target-a"],
                }),
            ),
            rec(
                "graveyard/GRV-old-baseline.md",
                json!({
                    "id": "GRV-old-baseline",
                    "kind": "null-result",
                    "baseline": "R1",
                    "title": "Unrelated R1 note",
                    "summary": "Legacy R1 handshake sequence number wraparound check in peer manager",
                    "targets": ["CON-target-a"],
                }),
            ),
        ],
        tasks: vec![rec(
            "tasks/TASK-000100.md",
            json!({
                "id": "TASK-000100",
                "title": "Audit XMSS hypertree root serialization endianness across C and Rust",
                "targets": ["CON-target-a"],
            }),
        )],
        ..RepoContent::default()
    };

    let dup_of_finding = make_lead(
        "LEAD-auto-X-1",
        "Unbounded merkle authentication path allocation in witness parser",
        "Does the witness parser allow unbounded merkle authentication path allocations when decoding P2MR scripts?",
        &["CON-target-a"],
    );
    let dup_of_graveyard = make_lead(
        "LEAD-auto-X-2",
        "Check WOTS checksum overflow boundary",
        "Verified canonical WOTS checksum overflow boundary holds under all parameter sets?",
        &["CON-target-a"],
    );
    let dup_of_task = make_lead(
        "LEAD-auto-X-3",
        "Audit XMSS hypertree root serialization endianness across C and Rust",
        "Check XMSS hypertree root serialization endianness between C and Rust implementations.",
        &["CON-target-a"],
    );
    let distinct_target = make_lead(
        "LEAD-auto-X-4",
        "Unbounded merkle authentication path allocation in witness parser",
        "Does the witness parser allow unbounded merkle authentication path allocations when decoding P2MR scripts?",
        &["CON-target-b"],
    );
    let in_repo = auto_task_follow_ups_in_repo(
        &[dup_of_finding, dup_of_graveyard, dup_of_task, distinct_target],
        &corpus_repo,
        &pol,
        &HashSet::new(),
        &HashSet::new(),
    )
    .unwrap();
    assert_eq!(in_repo.len(), 1, "only non-overlapping target lead should survive corpus screening");
    assert_eq!(in_repo[0].id, "LEAD-auto-X-4");

    // 3. `sourced_duplicate_of` screens active-baseline graveyard `summary` and `what_was_tried`,
    //    and ignores older-baseline graveyard summaries when titles differ.
    let corpus_ctx = ctx.replace_content(|c| c.repo = Some(Arc::new(corpus_repo)));
    assert_eq!(
        sourced_duplicate_of(
            &corpus_ctx,
            "Completely unrelated question title here",
            "Verified canonical WOTS checksum overflow boundary holds under all parameter sets",
        )
        .unwrap()
        .as_deref(),
        Some("GRV-active"),
    );
    assert_eq!(
        sourced_duplicate_of(
            &corpus_ctx,
            "Another unrelated title for fuzzing check",
            "Exhaustive fuzzing of FORS tree leaf index truncation boundary in libshrincs",
        )
        .unwrap()
        .as_deref(),
        Some("GRV-active"),
    );
    assert_eq!(
        sourced_duplicate_of(
            &corpus_ctx,
            "New R4 peer handshake audit question",
            "Legacy R1 handshake sequence number wraparound check in peer manager",
        )
        .unwrap(),
        None,
        "older-baseline graveyard summary must not block active-baseline sourced questions",
    );
}

#[test]
fn check_task_claimability_omits_claim_command_for_review_kinds() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));

    // Synthesize an open object-review task, an open finding-review task, and an open lead-research task.
    ensure_synthetic(
        &ctx,
        &SynthSpec {
            immediate: true,
            kind: "object-review".into(),
            subject: "CON-claim-test".into(),
            round: 1,
            title: "Object review of CON-claim-test".into(),
            slots: 2.0,
            min_tier: "T1".into(),
            track: "general".into(),
            baseline: "R1".into(),
            ..Default::default()
        },
        "req-obj",
        "system:test",
    )
    .unwrap();
    ensure_synthetic(
        &ctx,
        &SynthSpec {
            immediate: true,
            kind: "finding-review".into(),
            subject: "FND-claim-test".into(),
            round: 1,
            title: "Review FND-claim-test (round 1)".into(),
            slots: 2.0,
            min_tier: "T1".into(),
            track: "general".into(),
            baseline: "R1".into(),
            ..Default::default()
        },
        "req-fnd",
        "system:test",
    )
    .unwrap();
    ensure_synthetic(
        &ctx,
        &SynthSpec {
            immediate: true,
            kind: "lead-research".into(),
            subject: "LEAD-auto-claim-test-1".into(),
            round: 1,
            title: "Follow-up: LEAD-auto-claim-test-1".into(),
            slots: 1.0,
            min_tier: "T1".into(),
            track: "general".into(),
            baseline: "R1".into(),
            ..Default::default()
        },
        "req-lr",
        "system:test",
    )
    .unwrap();

    let task_id_for = |subject: &str| -> String {
        ctx.db.get("SELECT id FROM tasks WHERE subject = ?", [subject]).unwrap().unwrap()
    };
    let obj_id = task_id_for("CON-claim-test");
    let fnd_id = task_id_for("FND-claim-test");
    let lr_id = task_id_for("LEAD-auto-claim-test-1");

    for review_id in [&obj_id, &fnd_id] {
        let out = check_task_claimability(&ctx, review_id, &CallerFilterInput::default(), None)
            .unwrap()
            .expect("review task exists");
        let reasons: Vec<&str> = out["reasons"].as_array().unwrap().iter().filter_map(Value::as_str).collect();
        assert!(reasons.contains(&"review-tasks-are-assigned-only"), "{out}");
        assert!(
            out.get("claim_command").is_none(),
            "review kind task {review_id} must omit claim_command, got: {out}"
        );
    }

    let lr_out = check_task_claimability(&ctx, &lr_id, &CallerFilterInput::default(), None)
        .unwrap()
        .expect("lead-research task exists");
    assert!(
        lr_out.get("claim_command").and_then(Value::as_str).is_some(),
        "non-review task should keep claim_command: {lr_out}"
    );
}
