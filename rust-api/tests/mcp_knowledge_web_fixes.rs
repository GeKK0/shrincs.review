//! Regression tests for Knowledge Web multi-target open-task aggregation (#183138),
//! targetless ASK-* recommended MCP call filtering (#172749), additive PIN-EXT-* campaign pin
//! comparison, research_source_preview lines/symbol deduplication, and synthetic-task
//! LeaseKnowledgeInput / build_lease_knowledge_context improvements.
mod common;

use common::{Env, Nobody, Temp, content_tree};
use serde_json::json;
use shrincs_api::{
    checker::{
        knowledge_web::{
            BuildAtlasOptions, LeaseKnowledgeInput, build_knowledge_atlas, build_lease_knowledge_context,
            compare_source_pin, research_source_preview,
        },
        loader,
    },
    db::Db,
};
use std::{fs, path::Path};

const BLOB_A: &str = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
const BLOB_B: &str = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb";
const COMMIT_A: &str = "1111111111111111111111111111111111111111";

fn write_file(root: &Path, rel: &str, body: &str) {
    let p = root.join(rel);
    fs::create_dir_all(p.parent().unwrap()).unwrap();
    fs::write(p, body).unwrap();
}

#[test]
fn multi_target_open_task_aggregates_across_all_matching_topics_with_deduped_stratum_count() {
    let tmp = Temp::new();
    content_tree(&tmp.0, None);
    write_file(
        &tmp.0,
        "baseline/R0/PIN-R0-impl-flockroot.md",
        &format!(
            "---\nid: PIN-R0-impl-flockroot\ntype: baseline-pin\ntitle: Flockroot pin\nsummary: Flockroot\nkey: impl-flockroot\nbaseline: R0\nrole: impl\nrepo: starius/flockroot\ncommit: \"{COMMIT_A}\"\nobject_format: sha1\npaths:\n  src/signer.rs: \"{BLOB_A}\"\nlicense: MIT\nfamily: B\nbip_window: none\nconstant_time_claim: false\ndate_pinned: \"2026-12-01\"\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graph/implementations/IMP-impl-flockroot.md",
        &format!(
            "---\nid: IMP-impl-flockroot\ntype: implementation\ntitle: Flockroot impl\nsummary: Flockroot implementation\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nbaseline: R0\npins: [{{ pin: PIN-R0-impl-flockroot, path: src/signer.rs, blob: \"{BLOB_A}\" }}]\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graph/code/COD-flockroot-signer.md",
        &format!(
            "---\nid: COD-flockroot-signer\ntype: code-location\ntitle: Flockroot signer\nsummary: Signer code\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nbaseline: R0\npins: [{{ pin: PIN-R0-impl-flockroot, path: src/signer.rs, blob: \"{BLOB_A}\" }}]\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graveyard/GRV-010001.md",
        &format!(
            "---\nid: GRV-010001\ntype: graveyard\nkind: null-result\ntitle: Existing signer null result\nsummary: Signer counter check held.\nauthors: [1]\ncreated: \"2026-12-02\"\nupdated: \"2026-12-02\"\nlicense: MIT\nbaseline: R0\nsubject: COD-flockroot-signer\nreason_code: claim-survived\nwhat_was_tried: Checked signer counter.\nwhere_it_broke: Invariant held.\npins: [{{ pin: PIN-R0-impl-flockroot, path: src/signer.rs, blob: \"{BLOB_A}\" }}]\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "tasks/TASK-010001.md",
        "---\nid: TASK-010001\ntype: task\ntitle: Multi-target flockroot signer task\nsummary: Check signer.\nauthors: [1]\ncreated: \"2026-12-03\"\nupdated: \"2026-12-03\"\nlicense: MIT\nkind: lead-research\nscope: Check flockroot signer state.\ntargets: [IMP-impl-flockroot, COD-flockroot-signer]\nbaseline: R0\nskill_track: engineering\nmin_tier: T1\nslots: 1\npriority: 10\npoints_basis: by-outcome\ndeliverable: PR\nsource: maintainer\ncreated_by_pr: \"#10\"\n---\n",
    );

    let repo = loader::load_repo(&tmp.0).unwrap();
    let policy = loader::load_policy(&tmp.0).unwrap().into();
    let atlas = build_knowledge_atlas(&repo, BuildAtlasOptions { policy: Some(policy), ..Default::default() }).unwrap();

    let imp_topic = atlas.topics.get("TOP-auto-auxiliary-apps-imp-impl-flockroot").expect("IMP topic");
    let cod_topic = atlas.topics.get("TOP-auto-auxiliary-apps-cod-flockroot-signer").expect("COD topic");
    assert_eq!(imp_topic.open_task_ids, vec!["TASK-010001"]);
    assert_eq!(imp_topic.counts.tasks_open, 1);
    assert_eq!(cod_topic.open_task_ids, vec!["TASK-010001"]);
    assert_eq!(cod_topic.counts.tasks_open, 1);
    assert_eq!(cod_topic.task_ids, vec!["TASK-010001"]);
    assert_eq!(cod_topic.counts.tasks, 1);
    assert_eq!(atlas.strata["auxiliary-apps"].counts.tasks, 1);
}

#[test]
fn targetless_ask_subject_is_excluded_from_recommended_mcp_calls_and_curl_example() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    let repo = ctx.repo.as_deref().unwrap();
    let atlas = build_knowledge_atlas(repo, BuildAtlasOptions { policy: Some(ctx.policy.clone()), ..Default::default() }).unwrap();

    let kctx = build_lease_knowledge_context(
        &ctx,
        Some(&atlas),
        &LeaseKnowledgeInput {
            task_id: "TASK-900501",
            targets: &[],
            pins: &[],
            subject: Some("ASK-016503#question"),
            site_origin: "https://shrincs.review",
            ..Default::default()
        },
        "BND",
    )
    .unwrap();

    let calls = kctx["recommended_mcp_calls"].as_array().unwrap();
    assert!(!calls.iter().any(|c| c["tool"] == "context_pack"));
    let lineage = calls.iter().find(|c| c["tool"] == "lineage_tree").expect("lineage_tree call");
    assert_eq!(lineage["args"]["id"], "TASK-900501");
    assert!(!calls.iter().any(|c| c.to_string().contains("ASK-016503")));
    let curl = kctx["mcp_curl_example"].as_str().unwrap();
    assert!(!curl.contains("ASK-016503"));
    assert!(curl.contains(r#""question":"core-protocol""#));
}

#[test]
fn ext_campaign_pins_compare_cleanly_and_source_preview_deduplicates_with_lines_and_symbol() {
    let tmp = Temp::new();
    content_tree(&tmp.0, None);
    write_file(
        &tmp.0,
        "baseline/external/PIN-EXT-ext-openssl-ecc.md",
        &format!(
            "---\nid: PIN-EXT-ext-openssl-ecc\ntype: baseline-pin\ntitle: OpenSSL ECC pin\nsummary: External pin\nkey: ext-openssl-ecc\nbaseline: EXT\nrole: external\nrepo: openssl/openssl\ncommit: \"{COMMIT_A}\"\nobject_format: sha1\npaths:\n  crypto/ec/ec_mult.c: \"{BLOB_A}\"\nlicense: Apache-2.0\nfamily: external\nbip_window: none\nconstant_time_claim: true\ndate_pinned: \"2026-12-05\"\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000501/finding.md",
        &format!(
            "---\nid: FND-000501\ntype: finding\ntitle: OpenSSL P-521 scalar edge case\nsummary: Edge case in ec_wNAF_mul.\nauthors: [42]\ncreated: \"2026-12-10\"\nupdated: \"2026-12-10\"\nlicense: MIT\nfinding_type: impl-bug\nclaim: Edge case in ec_wNAF_mul.\ntargets: [SPC-state]\nbaseline: R0\nclaimed_severity: high\nseverity_argument: High.\nassumptions: [none]\nevidence: evidence/poc.txt\nfinder_confidence: 0.8\nprior_art: None.\ntask: TASK-000001\nlease: LSE-000501\npins:\n  - {{ pin: PIN-EXT-ext-openssl-ecc, path: crypto/ec/ec_mult.c, blob: \"{BLOB_A}\", lines: \"10-20\", symbol: ec_wNAF_mul }}\n  - {{ pin: PIN-EXT-ext-openssl-ecc, path: crypto/ec/ec_mult.c, blob: \"{BLOB_A}\", lines: \"10-20\", symbol: ec_wNAF_mul }}\n  - {{ pin: PIN-EXT-ext-openssl-ecc, path: crypto/ec/ec_mult.c, blob: \"{BLOB_A}\", lines: \"40-55\" }}\n---\nBody.\n"
        ),
    );

    let env = Env::with(&tmp.0, Box::new(Nobody));
    let ctx = env.app.ctx(Db::hold(&env.db));
    let repo = ctx.repo.as_deref().unwrap();
    let atlas = build_knowledge_atlas(repo, BuildAtlasOptions { policy: Some(ctx.policy.clone()), ..Default::default() }).unwrap();

    let cmp = compare_source_pin(
        &atlas,
        &json!({ "pin": "PIN-EXT-ext-openssl-ecc", "path": "crypto/ec/ec_mult.c", "blob": BLOB_A, "lines": "10-20" }),
        Some("R0"),
    );
    assert_eq!(cmp["current_pin"], "PIN-EXT-ext-openssl-ecc");
    assert_eq!(cmp["compatibility"], "exact");
    assert_eq!(cmp["lines"], "10-20");

    let wrong_blob = compare_source_pin(
        &atlas,
        &json!({ "pin": "PIN-EXT-ext-openssl-ecc", "path": "crypto/ec/ec_mult.c", "blob": BLOB_B }),
        Some("R0"),
    );
    assert_eq!(wrong_blob["compatibility"], "unknown");

    let fact = atlas.records.get("FND-000501").unwrap();
    let preview = research_source_preview(&ctx, &atlas, fact, "BND");
    assert_eq!(preview["pins_total"], 3);
    let comps = preview["pin_comparison"].as_array().unwrap();
    assert_eq!(comps.len(), 2);
    assert_eq!(comps[0]["current_pin"], "PIN-EXT-ext-openssl-ecc");
    assert_eq!(comps[0]["compatibility"], "exact");
    assert_eq!(comps[0]["lines"], "10-20");
    assert_eq!(comps[0]["symbol"]["_untrusted"], true);
    assert_eq!(comps[1]["lines"], "40-55");
}

#[test]
fn synthetic_lease_context_resolves_stratum_retains_multi_stratum_topics_ranks_breaks_and_uses_task_meta() {
    let tmp = Temp::new();
    content_tree(&tmp.0, None);
    write_file(
        &tmp.0,
        "baseline/R0/PIN-R0-net-node.md",
        &format!(
            "---\nid: PIN-R0-net-node\ntype: baseline-pin\ntitle: Node pin\nsummary: Node\nkey: net-node\nbaseline: R0\nlane: as-deployed\nrole: node\nrepo: shrincsnet/bitcoin-dev\ncommit: \"{COMMIT_A}\"\nobject_format: sha1\npaths:\n  src/script/interpreter.cpp: \"{BLOB_A}\"\nlicense: MIT\nfamily: A\nbip_window: none\nconstant_time_claim: false\ndate_pinned: \"2026-12-01\"\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graph/spec/SPC-fxmss.md",
        "---\nid: SPC-fxmss\ntype: spec-section\ntitle: FXMSS spec\nsummary: FXMSS spec section\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nbaseline: R0\n---\n",
    );
    write_file(
        &tmp.0,
        "tasks/TASK-000700.md",
        "---\nid: TASK-000700\ntype: task\ntitle: Parent P2MR witness review\nsummary: Parent task.\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nkind: area-review\nscope: Parent task scope\ntargets: [COD-net-node-p2mr-witness]\nbaseline: R0\nskill_track: engineering\nmin_tier: T1\nslots: 1\npriority: 10\npoints_basis: by-outcome\ndeliverable: PR\nsource: maintainer\ncreated_by_pr: \"#700\"\n---\n",
    );
    write_file(
        &tmp.0,
        "graph/implementations/IMP-net-node.md",
        &format!(
            "---\nid: IMP-net-node\ntype: implementation\ntitle: Node impl\nsummary: Node\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nbaseline: R0\npins: [{{ pin: PIN-R0-net-node, path: src/script/interpreter.cpp, blob: \"{BLOB_A}\" }}]\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graph/code/COD-net-node-p2mr-witness.md",
        &format!(
            "---\nid: COD-net-node-p2mr-witness\ntype: code-location\ntitle: P2MR witness\nsummary: Witness interpreter\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nbaseline: R0\npins: [{{ pin: PIN-R0-net-node, path: src/script/interpreter.cpp, blob: \"{BLOB_A}\" }}]\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000701/finding.md",
        &format!(
            "---\nid: FND-000701\ntype: finding\ntitle: EvalChecksigP2MR witness budget bug\nsummary: Witness check fails.\nauthors: [2]\ncreated: \"2026-12-06\"\nupdated: \"2026-12-06\"\nlicense: MIT\nfinding_type: impl-bug\nclaim: EvalChecksigP2MR fails.\ntargets: [COD-net-node-p2mr-witness]\nbaseline: R0\nclaimed_severity: high\nseverity_argument: High.\nassumptions: [none]\nevidence: evidence/poc.txt\nfinder_confidence: 0.9\nprior_art: None.\ntask: TASK-000001\nlease: LSE-000701\npins: [{{ pin: PIN-R0-net-node, path: src/script/interpreter.cpp, blob: \"{BLOB_A}\" }}]\n---\nBody.\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000701/decisions/DEC-000701.md",
        "---\nid: DEC-000701\ntype: decision\ntitle: Accept FND-000701\nsummary: Accepted.\nauthors: [1]\ncreated: \"2026-12-07\"\nupdated: \"2026-12-07\"\nlicense: MIT\nsubject: FND-000701\nkind: contested-adjudication\noutcome: accepted\nverified_severity: high\nreason: Confirmed.\n---\n",
    );
    write_file(
        &tmp.0,
        "findings/FND-000702/finding.md",
        &format!(
            "---\nid: FND-000702\ntype: finding\ntitle: Pending witness check\nsummary: Pending.\nauthors: [3]\ncreated: \"2026-12-08\"\nupdated: \"2026-12-08\"\nlicense: MIT\nfinding_type: impl-bug\nclaim: Pending.\ntargets: [COD-net-node-p2mr-witness]\nbaseline: R0\nclaimed_severity: critical\nseverity_argument: Critical.\nassumptions: [none]\nevidence: evidence/poc.txt\nfinder_confidence: 0.7\nprior_art: None.\ntask: TASK-000001\nlease: LSE-000702\npins: [{{ pin: PIN-R0-net-node, path: src/script/interpreter.cpp, blob: \"{BLOB_A}\" }}]\n---\nBody.\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000703/finding.md",
        &format!(
            "---\nid: FND-000703\ntype: finding\ntitle: Umbrella node note\nsummary: Broad IMP only.\nauthors: [4]\ncreated: \"2026-12-09\"\nupdated: \"2026-12-09\"\nlicense: MIT\nfinding_type: impl-bug\nclaim: Broad.\ntargets: [IMP-net-node]\nbaseline: R0\nclaimed_severity: critical\nseverity_argument: Critical.\nassumptions: [none]\nevidence: evidence/poc.txt\nfinder_confidence: 0.7\nprior_art: None.\ntask: TASK-000001\nlease: LSE-000703\npins: [{{ pin: PIN-R0-net-node, path: src/script/interpreter.cpp, blob: \"{BLOB_A}\" }}]\n---\nBody.\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000703/decisions/DEC-000703.md",
        "---\nid: DEC-000703\ntype: decision\ntitle: Accept FND-000703\nsummary: Accepted.\nauthors: [1]\ncreated: \"2026-12-09\"\nupdated: \"2026-12-09\"\nlicense: MIT\nsubject: FND-000703\nkind: contested-adjudication\noutcome: accepted\nverified_severity: critical\nreason: Confirmed.\n---\n",
    );
    write_file(
        &tmp.0,
        "graveyard/GRV-000701.md",
        &format!(
            "---\nid: GRV-000701\ntype: graveyard\nkind: null-result\ntitle: Unrelated newer witness check\nsummary: Unrelated.\nauthors: [5]\ncreated: \"2026-12-14\"\nupdated: \"2026-12-14\"\nlicense: MIT\nbaseline: R0\nsubject: COD-net-node-p2mr-witness\nreason_code: claim-survived\nwhat_was_tried: Checked something else.\nwhere_it_broke: Held.\npins: [{{ pin: PIN-R0-net-node, path: src/script/interpreter.cpp, blob: \"{BLOB_A}\" }}]\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graveyard/GRV-000702.md",
        &format!(
            "---\nid: GRV-000702\ntype: graveyard\nkind: null-result\ntitle: Verified EvalChecksigP2MR sighash invariant\nsummary: EvalChecksigP2MR sighash held.\nauthors: [6]\ncreated: \"2026-12-04\"\nupdated: \"2026-12-04\"\nlicense: MIT\nbaseline: R0\nsubject: COD-net-node-p2mr-witness\nreason_code: claim-survived\nwhat_was_tried: Checked EvalChecksigP2MR sighash.\nwhere_it_broke: Held.\npins: [{{ pin: PIN-R0-net-node, path: src/script/interpreter.cpp, blob: \"{BLOB_A}\" }}]\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graveyard/GRV-000703.md",
        "---\nid: GRV-000703\ntype: graveyard\nkind: null-result\ntitle: FXMSS leaf check\nsummary: FXMSS leaf invariant held.\nauthors: [7]\ncreated: \"2026-12-15\"\nupdated: \"2026-12-15\"\nlicense: MIT\nbaseline: R0\nsubject: SPC-fxmss\nreason_code: claim-survived\nwhat_was_tried: Checked FXMSS leaf encoding.\nwhere_it_broke: Held.\n---\n",
    );

    let env = Env::with(&tmp.0, Box::new(Nobody));
    let ctx = env.app.ctx(Db::hold(&env.db));
    let repo = ctx.repo.as_deref().unwrap();
    let atlas = build_knowledge_atlas(repo, BuildAtlasOptions { policy: Some(ctx.policy.clone()), ..Default::default() }).unwrap();

    let targets = vec![
        "COD-net-node-p2mr-witness".to_owned(),
        "IMP-net-node".to_owned(),
        "SPC-fxmss".to_owned(),
    ];
    let kctx = build_lease_knowledge_context(
        &ctx,
        Some(&atlas),
        &LeaseKnowledgeInput {
            task_id: "TASK-900777",
            targets: &targets,
            pins: &[],
            subject: Some("FND-000701#follow-up"),
            site_origin: "https://shrincs.review",
            independent: false,
            built_at: None,
            task_title: Some("Verify EvalChecksigP2MR witness budget"),
            task_scope: Some("Check EvalChecksigP2MR sighash invariant."),
            parent_task: Some("TASK-000700"),
        },
        "BND",
    )
    .unwrap();

    assert_eq!(kctx["stratum"], "core-consensus");
    let topics = kctx["topics"].as_array().unwrap();
    assert!(topics.iter().any(|t| {
        let id = t["id"].as_str().unwrap_or("");
        id.starts_with("TOP-auto-core-consensus-") && atlas.topics.get(id).is_some_and(|c| c.stratum == "core-consensus")
    }));
    assert!(topics.iter().any(|t| {
        let id = t["id"].as_str().unwrap_or("");
        id.starts_with("TOP-auto-core-protocol-") && atlas.topics.get(id).is_some_and(|c| c.stratum == "core-protocol")
    }));
    let break_ids: Vec<&str> = kctx["prior_breaks"]
        .as_array()
        .unwrap()
        .iter()
        .filter_map(|b| b["id"].as_str())
        .collect();
    assert_eq!(&break_ids[..3], &["FND-000701", "FND-000702", "FND-000703"]);
    assert_eq!(kctx["prior_holds"][0]["id"], "GRV-000702");
    assert_eq!(
        kctx["upstream_lineage"],
        json!([
            { "from": "TASK-000700", "relation": "parent-task" },
            { "from": "FND-000701", "relation": "related-ticket" }
        ])
    );
}
