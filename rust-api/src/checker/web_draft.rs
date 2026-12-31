//! Single-record Knowledge Web validation (`web-digest` / `web-topic`) for MCP `validate_draft`.
//! Mirrors the per-node rules in `checker/src/knowledge-web.ts::validateKnowledgeWeb` (lines 1180-1275).
use super::{
    issues::{Issue, err, flag},
    knowledge_web::{KnowledgeAtlas, WebRecordInput, compute_inputs_merkle_root},
};
use crate::util::strings;
use regex::Regex;
use serde_json::Value;
use std::{
    collections::{HashMap, HashSet},
    sync::LazyLock,
};

fn parse_record_inputs(data: &Value, key: &str) -> Vec<WebRecordInput> {
    data.get(key)
        .and_then(Value::as_array)
        .into_iter()
        .flatten()
        .filter_map(|item| {
            let obj = item.as_object()?;
            let id = obj.get("id").and_then(Value::as_str)?.to_owned();
            let sha256 = obj.get("sha256").and_then(Value::as_str).unwrap_or("").to_owned();
            let state = obj.get("state").and_then(Value::as_str).unwrap_or("").to_owned();
            let severity = obj.get("severity").and_then(Value::as_str).map(str::to_owned);
            Some(WebRecordInput { id, sha256, state, severity })
        })
        .collect()
}

/// Extract `## Heading` sections from a Markdown body (matching `markdownSections` in `checker/src/knowledge-web.ts`).
fn markdown_sections(body: &str) -> HashMap<String, String> {
    static HEADING_SPLIT: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"(?m)^## ").unwrap());
    let normalized = body.replace("\r\n", "\n").replace('\r', "\n");
    let mut out = HashMap::new();
    for part in HEADING_SPLIT.split(&normalized).skip(1) {
        let (heading, content) = match part.find('\n') {
            Some(nl) => (part[..nl].trim().to_lowercase(), part[nl + 1..].trim().to_owned()),
            None => (part.trim().to_lowercase(), String::new()),
        };
        out.insert(heading, content);
    }
    out
}

/// Validate a single draft `web-digest` or `web-topic` record against the current `KnowledgeAtlas`.
pub fn validate_web_draft(kind: &str, path: &str, data: &Value, body: &str, atlas: &KnowledgeAtlas) -> Vec<Issue> {
    static BRACKET_CITE: LazyLock<Regex> =
        LazyLock::new(|| Regex::new(r"\[((?:FND|GRV|COV|TASK|SPC|COD|CON|IMP|DIG|TOP)-[A-Za-z0-9-]+)\]").unwrap());
    static SKIP_BULLET: LazyLock<Regex> =
        LazyLock::new(|| Regex::new(r"(?i)^-\s*(?:none|no accepted|nothing)\b").unwrap());

    if !matches!(kind, "web-digest" | "web-topic") {
        return vec![];
    }

    let mut issues = Vec::new();
    let is_digest = kind == "web-digest";
    let web_id = data.get("id").and_then(Value::as_str).unwrap_or("");
    let expected_prefix = if is_digest { "web/digests/DIG-" } else { "web/topics/TOP-" };
    if !path.starts_with(expected_prefix) {
        issues.push(err(
            path,
            "web.location",
            format!("{kind} files must live under {}", if is_digest { "web/digests/" } else { "web/topics/" }),
        ));
    }

    let stratum = data.get("stratum").and_then(Value::as_str).unwrap_or("");
    let cross_refs: HashSet<String> = strings(data.get("cross_stratum_refs")).into_iter().collect();
    let mut all_inputs = parse_record_inputs(data, "records");
    if !is_digest {
        all_inputs.extend(parse_record_inputs(data, "digests"));
    }

    let mut seen: HashSet<String> = HashSet::new();
    let mut declared_ids: HashSet<String> = HashSet::new();
    let mut dirty_deltas: Vec<(String, &'static str)> = Vec::new();

    for r in &all_inputs {
        if !seen.insert(r.id.clone()) {
            issues.push(err(path, "web.duplicate-input", format!("duplicate input record {} in {web_id}", r.id)));
            continue;
        }
        declared_ids.insert(r.id.clone());
        let Some(live) = atlas.records.get(&r.id) else {
            issues.push(err(path, "web.missing-input", format!("input record {} does not exist", r.id)));
            continue;
        };
        if live.stratum != stratum && !cross_refs.contains(&r.id) {
            issues.push(err(
                path,
                "web.stratum-boundary",
                format!(
                    "input {} belongs to stratum {}, not {stratum} (move it or declare in cross_stratum_refs)",
                    r.id, live.stratum
                ),
            ));
        }
        if live.amnesty_promoted_to.as_deref().is_some_and(|p| !p.is_empty()) && r.state != "superseded-by-finding" {
            dirty_deltas.push((r.id.clone(), "graveyard-upgraded"));
        } else if live.state != r.state {
            dirty_deltas.push((r.id.clone(), "state-changed"));
        } else if live.severity.as_deref() != r.severity.as_deref() {
            dirty_deltas.push((r.id.clone(), "severity-changed"));
        } else if !live.sha256.is_empty() && *live.sha256 != *r.sha256 {
            dirty_deltas.push((r.id.clone(), "content-changed"));
        }
    }

    let recorded_root = data.get("inputs_merkle_root").and_then(Value::as_str).unwrap_or("");
    let declared_merkle_root = compute_inputs_merkle_root(&all_inputs);
    if declared_merkle_root != recorded_root {
        issues.push(err(
            path,
            "web.merkle-mismatch",
            format!("inputs_merkle_root {recorded_root} does not match declared inputs ({declared_merkle_root})"),
        ));
    } else if !dirty_deltas.is_empty() {
        let preview = dirty_deltas
            .iter()
            .take(5)
            .map(|(id, reason)| format!("{id}:{reason}"))
            .collect::<Vec<_>>()
            .join(", ");
        issues.push(flag(
            path,
            "web.stale-merkle",
            format!("{web_id} has {} updated child record(s) ({preview})", dirty_deltas.len()),
        ));
    }

    if !body.trim().is_empty() {
        let secs = markdown_sections(body);
        if !is_digest {
            let has_break = secs.contains_key("confirmed discrepancies") || secs.contains_key("what breaks");
            let has_hold = secs.contains_key("verified invariants") || secs.contains_key("what holds");
            if !has_break {
                issues.push(err(
                    path,
                    "web.missing-section",
                    format!("web-topic {web_id} must include section \"## Confirmed discrepancies\" (or \"## What breaks\")"),
                ));
            }
            if !has_hold {
                issues.push(err(
                    path,
                    "web.missing-section",
                    format!("web-topic {web_id} must include section \"## Verified invariants\" (or \"## What holds\")"),
                ));
            }
        }

        let mut allowed_cite_ids: HashSet<String> = declared_ids;
        allowed_cite_ids.extend(cross_refs);
        allowed_cite_ids.extend(strings(data.get("targets")));

        for cap in BRACKET_CITE.captures_iter(body) {
            let cid = &cap[1];
            if !allowed_cite_ids.contains(cid) && !atlas.curated_node_ids.contains(cid) {
                issues.push(err(
                    path,
                    "web.undeclared-citation",
                    format!("citation [{cid}] is not in {web_id}'s declared records, targets, or cross_stratum_refs"),
                ));
            }
        }

        let mut check_bullets = |heading: &str, polarity: &str, allowed_prefixes: &[&str], kind_label: &str| {
            let Some(text) = secs.get(heading) else { return };
            for line in text.split('\n') {
                let trimmed = line.trim();
                if !trimmed.starts_with("- ") || SKIP_BULLET.is_match(trimmed) {
                    continue;
                }
                let matching: Vec<&str> = BRACKET_CITE
                    .captures_iter(trimmed)
                    .map(|cap| cap.get(1).unwrap().as_str())
                    .filter(|id| allowed_prefixes.iter().any(|p| id.starts_with(p)))
                    .collect();
                if matching.is_empty() {
                    issues.push(err(
                        path,
                        "web.uncited-claim",
                        format!(
                            "bullet in \"## {heading}\" must cite at least one {kind_label} in brackets (e.g. [{}000001])",
                            allowed_prefixes[0]
                        ),
                    ));
                }
                for cid in matching {
                    let Some(live) = atlas.records.get(cid) else { continue };
                    if polarity == "break" && matches!(live.state.as_str(), "refuted" | "withdrawn") {
                        issues.push(flag(
                            path,
                            "web.stale-citation",
                            format!("[{cid}] cited in \"## {heading}\" is now {}", live.state),
                        ));
                    }
                    if polarity == "hold"
                        && (live.amnesty_promoted_to.as_deref().is_some_and(|p| !p.is_empty())
                            || matches!(live.state.as_str(), "rejected" | "superseded-by-finding"))
                    {
                        let upgraded = live
                            .amnesty_promoted_to
                            .as_deref()
                            .filter(|p| !p.is_empty())
                            .map_or(String::new(), |p| format!(" (upgraded to {p})"));
                        issues.push(flag(
                            path,
                            "web.stale-citation",
                            format!("[{cid}] cited in \"## {heading}\" is now {}{upgraded}", live.state),
                        ));
                    }
                }
            }
        };

        check_bullets("confirmed discrepancies", "break", &["FND-"], "finding ID");
        check_bullets("what breaks", "break", &["FND-"], "finding ID");
        check_bullets("verified invariants", "hold", &["GRV-", "COV-"], "graveyard or coverage ID");
        check_bullets("what holds", "hold", &["GRV-", "COV-"], "graveyard or coverage ID");
    }

    issues
}
