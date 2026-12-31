//! Mission-scope gate for incoming finding PRs (`presubmit`, `shrincs-gate`, and MCP `validate_draft`).
//! Mirrors checker/src/finding-scope.ts (`checkFindingRecordScope`).
use crate::checker::packed_json::AnyJson;
use super::{
    issues::{Issue, err},
    locus::{MissionInput, classify_record_mission},
    policy::{DEFAULT_EXCLUDED_PIN_KEYS, DEFAULT_EXCLUDED_PIN_PATH_PREFIXES, Policy},
    pr::BranchInfo,
};
use crate::{
    js::{self, Folded},
    util::Res,
};
use indexmap::IndexSet;
use regex::Regex;
use serde_json::{Value, json};
use std::{
    collections::{HashMap, HashSet},
    sync::{Arc, LazyLock},
};

// `.` of JavaScript, which ends a line at `\r`, U+2028 and U+2029 too, is written out.
static PIN_ID_PREFIX_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^PIN-(?:R[0-9]+|EXT)-").unwrap());
static NET_NODE_REF_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^(?:IMP-net-node|PIN-[A-Za-z0-9_-]+-net-node|COD-net-node-[^\n\r\x{2028}\x{2029}]+)$").unwrap());
static NET_NODE_PIN_ID_RE: LazyLock<Folded> = LazyLock::new(|| Folded::new(r"^PIN-[A-Za-z0-9_-]+-net-node$"));
static GRAVEYARD_MD_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^graveyard/GRV-[^/]+\.md$").unwrap());
static LINE_PIN_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^[0-9]+(?:-[0-9]+)?$").unwrap());
static STRIP_ORG_NAMES_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"(?i-u)shrincsnet/[A-Za-z0-9_.-]+|shrincs\.review").unwrap());

/// Strip `shrincsnet/<repo>` and `shrincs.review` references so repository boilerplate such as
/// `"In shrincsnet/bitcoin-dev..."` or `"Searched shrincs.review..."` never false-matches `"shrincs"`.
pub fn strip_org_names(s: &str) -> String {
    STRIP_ORG_NAMES_RE.replace_all(s, "").into_owned()
}

/// Terms and identifiers establishing a concrete nexus to the Bitcoin SHRINCS upgrade.
fn has_shrincs_upgrade_nexus_re() -> Arc<js::Regex> {
    static RE: LazyLock<Arc<js::Regex>> = LazyLock::new(|| {
        js::regex(
            r"(?:libshrincs|shrincs(?!net)|p2mr|tripwire|checksigmux|secp521r1|p521|decaf448|schnorr448|curve448|ed448|goldilocks|golditree|signetblocktime)|(?:^|[^A-Za-z0-9])(?:0xc2|0xc4|p-?521|rfc[-_ ]?9496|sp[-_ ]?800[-_ ]?186|fips[-_ ]?186[-_ ]?5|bip[-_ ]?360|pk_mux|multi_mux|pk_mr|wots(?:\+c|\+tw|[-_]tw)?|fors|f?xmss|bxmss|uxmss|slh[-_ ]?dsa|sphincs\+?|h_grind|script_verify_p2mr|witness[-_ ]v2|pqc)(?:$|[^A-Za-z0-9])",
            "i",
        )
        .expect("valid HAS_SHRINCS_UPGRADE_NEXUS_RE")
    });
    RE.clone()
}

/// Pinned `shrincsnet/bitcoin-dev` paths dedicated purely to the SHRINCS / P2MR / P-521 upgrade.
static PINNED_SHRINCS_UPGRADE_PATH_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r"^(?:src/crypto/(?:shrincs|p21|p521)[^/]*|src/script/p2mr[^/]*|doc/p2mr-pqc\.md|contrib/p2mr/[^\n\r\x{2028}\x{2029}]+|src/test/(?:data/)?[^/]*(?:shrincs|p2mr|p521)[^/]*|test/functional/(?:[^\n\r\x{2028}\x{2029}]*/)?[^/]*(?:shrincs|p2mr|p521)[^/]*)$",
    )
});

/// Shared Bitcoin Core files modified for the SHRINCS / P2MR upgrade in `PIN-R4-net-node` (excluding `src/rpc/`).
static PINNED_SHRINCS_MODIFIED_CORE_PATH_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r"^(?:src/script/(?:interpreter|script_error|sigcache|solver|sign|descriptor)\.(?:cpp|h)|src/addresstype\.cpp|src/policy/policy\.(?:cpp|h)|src/validation\.(?:cpp|h)|src/consensus/params\.h|src/deploymentinfo\.cpp|src/kernel/chainparams\.(?:cpp|h)|src/chainparams\.cpp|src/node/miner\.cpp|src/test/transaction_tests\.cpp|src/test/fuzz/script_interpreter\.cpp|test/functional/test_framework/script\.py)$",
    )
});

/// The 3 SHRINCS-touched RPC files in `PIN-R4-net-node`, permitted ONLY when explicitly line-pinned (`lines` present).
static ALLOWED_NET_NODE_RPC_PATH_RE: LazyLock<Folded> = LazyLock::new(|| Folded::new(r"^src/rpc/(?:blockchain|rawtransaction|mempool)\.cpp$"));

static ANY_RPC_PIN_PATH_RE: LazyLock<Folded> = LazyLock::new(|| Folded::new(r"^src/rpc/"));

static RPC_TEXT_REF_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(r#"(?:^|[\s"'`(\[/_:-])(src/rpc/[A-Za-z0-9_./-]*)"#)
});

static QT_GUI_PIN_PATH_RE: LazyLock<Folded> = LazyLock::new(|| Folded::new(r"^(?:src/qt/|src/gui/)|\.ui$"));

static QT_GUI_TEXT_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r#"(?:^|[\s"'`(\[/_:-])(?:src/qt/|src/gui/|[A-Za-z0-9_./-]+\.ui(?:$|[\s"'`)\].?!,:;/_*&-]))|(?:^|[\s"'`(\[/_:-])(?:bitcoin-qt|QDialog|QWidget|QMainWindow|QMessageBox|PSBTOperationsDialog|WalletModel|ClientModel|OptionsModel|BitcoinGUI|GUIUtil|SendCoinsDialog|ReceiveCoinsDialog|CoinControlDialog|TransactionTableModel|AddressTableModel|RecentRequestsTableModel|SignVerifyMessageDialog|OpenURIDialog|RPCConsole|FreespaceChecker)(?:$|[\s"'`)\].?!,:;/_*&-])"#,
    )
});

static GRV_TARGET_ID_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^GRV-[0-9]+$").unwrap());
static META_GRV_CLAIM_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r"^(?:(?:in|for|on|at)[\s]+(?:[^,\n\r\x{2028}\x{2029}]+,[\s]+)?)?(?:(?:the[\s]+)?(?:merged|archived|prior|earlier)[\s]+)?(?:(?:(?:graveyard|null-result|audit|review)[\s]+)?(?:record|note)[\s]+)?(?:graveyard/)?grv-[0-9]+(?:\.md)?\b|^(?:the[\s]+)?(?:merged|archived|prior|earlier)[\s]+(?:graveyard|null-result)[\s]+(?:record|note)\b",
    )
});
static META_GRV_TITLE_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r"^(?:(?:a|the)[\s]+)?(?:(?:merged|archived|prior|earlier)[\s]+)?(?:null-result|graveyard)(?:[\s]+(?:record|note|audit|follow-up|pin))?\b|^(?:merged|archived|prior|earlier)[\s]+[^\n\r\x{2028}\x{2029}:]*\b(?:audit|review|note|record)\b|^record[\s]+(?:says|states|gives|claims|bounds|calls|lists|cites|counts|undercounts|overcounts|omits|reports|misstates|assigns|treats)\b|^grv-[0-9]+\b",
    )
});
static META_GRV_SEV_ARG_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r"\b(?:defect|discrepancy|error|errors|inaccuracy|contradiction|miscount|mispins?|omission)[\s]+in[\s]+(?:a[\s]+|an[\s]+|the[\s]+)?(?:merged|archived|prior|earlier)[\s]+(?:(?:null-result|graveyard|audit)[\s]+)?(?:record|note)\b|^purely[\s]+archival\b[^\n\r\x{2028}\x{2029}]*\b(?:record|discrepancy)\b",
    )
});
static GRV_OR_MIS_ID_RE: LazyLock<Folded> = LazyLock::new(|| Folded::new(r"\b(?:grv|mis)-[0-9]{4,}\b"));
static NO_UPSTREAM_DEFECT_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r"\b(?:no[\s]+(?:upstream[\s]+)?(?:upstream|c[\s]+code|c\+\+|rust|python|code|implementation|consensus|spec(?:ification)?|proof|rocq|lean|vst|library|security)[\s]+(?:defect|bug|vulnerability|flaw|error|issue|change)|does[\s]+not[\s]+claim[\s]+a[\s]+defect[\s]+in|implementation[\s]+is[\s]+(?:unchanged|correct|sound|unaffected)|upstream[\s]+(?:code|implementation|spec(?:ification)?)[\s]+(?:is[\s]+)?(?:unchanged|correct|sound|unaffected|holds)|clarity[\s]+defect[\s]+in[\s]+the[\s]+note|defect[\s]+is[\s]+(?:solely|strictly|only)[\s]+in[\s]+(?:the[\s]+)?(?:merged[\s]+|archived[\s]+)?(?:graveyard|null[- ]result|grv-[0-9]+|note|record))\b",
    )
});
static META_RECORD_SUBJECT_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(
        r"\b(?:(?:merged|archived|prior|earlier)[\s]+(?:[a-z0-9_.+-]+[\s]+){0,4}(?:(?:graveyard|null[- ]result|review|audit|research|truncation|smoothness|candidate|comparison|conductor|certificate|boundary|wipe|trace|seed|curve|nonce|cheon)[\s]+)?(?:record|note|report|audit|write-up|review|entry|claim|census|answer)s?|(?:null[- ]result|graveyard)[\s]+(?:record|note|claim|answer|entry|write-up|audit|report)s?|(?:record|note)[\s]+(?:claims|states|says|misstates|undercounts|overcounts|omits|uses|puts|gives|bounds|treats|substitutes|labels|cites|prints|assumes|asserts|leaves|calls))\b",
    )
});
static MIS_RECEIPT_TEXT_RE: LazyLock<Folded> = LazyLock::new(|| {
    Folded::new(r"\b(?:mis-[0-9]{4,}|misalignment[\s]+(?:cross-check|verification|proposal|claim)s?)\b")
});

struct PinEntry<'a> {
    pin: Option<&'a str>,
    path: Option<&'a str>,
    lines: Option<&'a str>,
    symbol: Option<&'a str>,
}

struct LinkEntry<'a> {
    link_type: Option<&'a str>,
    target: Option<&'a str>,
}

fn normalize_pin_path(p: Option<&str>) -> &str {
    let s = js::trim(p.unwrap_or(""));
    s.strip_prefix("./").or_else(|| s.strip_prefix('/')).unwrap_or(s)
}

fn has_line_pin(p: &PinEntry<'_>) -> bool {
    p.lines.is_some_and(|l| LINE_PIN_RE.is_match(js::trim(l)))
}

fn extract_pins(raw: Option<&impl AnyJson>) -> Vec<PinEntry<'_>> {
    let Some(items) = raw.and_then(AnyJson::list) else { return vec![] };
    items
        .iter()
        .filter_map(|item| {
            let obj = Some(item).filter(|v| v.has_fields())?;
            Some(PinEntry {
                pin: obj.field("pin").and_then(AnyJson::text),
                path: obj.field("path").and_then(AnyJson::text),
                lines: obj.field("lines").and_then(AnyJson::text),
                symbol: obj.field("symbol").and_then(AnyJson::text),
            })
        })
        .collect()
}

fn extract_links(raw: Option<&impl AnyJson>) -> Vec<LinkEntry<'_>> {
    let Some(items) = raw.and_then(AnyJson::list) else { return vec![] };
    items
        .iter()
        .filter_map(|item| {
            let obj = Some(item).filter(|v| v.has_fields())?;
            Some(LinkEntry {
                link_type: obj.field("type").and_then(AnyJson::text),
                target: obj.field("target").and_then(AnyJson::text),
            })
        })
        .collect()
}

/// Whether free text (such as a question title/body or follow-up prompt) targets desktop Qt / GUI components
/// (`src/qt/`, `src/gui/`, `*.ui`, `bitcoin-qt`, `PSBTOperationsDialog`, `WalletModel`, `QDialog`, etc.) that
/// `finding.out-of-scope-qt` unconditionally rejects at the PR gate (#214658, #218633).
pub fn is_qt_gui_out_of_scope_text(text: &str) -> bool {
    !text.is_empty() && QT_GUI_TEXT_RE.is_match(text)
}

fn check_qt_scope(file_path: &str, title: &str, summary: &str, claim: &str, pins: &[PinEntry<'_>]) -> Vec<Issue> {
    let has_qt_pin_path = pins.iter().any(|p| {
        let norm = normalize_pin_path(p.path);
        !norm.is_empty() && QT_GUI_PIN_PATH_RE.is_match(norm)
    });
    let has_qt_text = [title, summary, claim]
        .into_iter()
        .chain(pins.iter().map(|p| p.symbol.unwrap_or("")))
        .any(|s| !s.is_empty() && QT_GUI_TEXT_RE.is_match(s));
    if !(has_qt_pin_path || has_qt_text) {
        return vec![];
    }
    vec![err(
        file_path,
        "finding.out-of-scope-qt",
        "desktop Qt / GUI components (src/qt/, src/gui/, *.ui, bitcoin-qt, WalletModel, QDialog) are out of scope for the Bitcoin SHRINCS upgrade audit",
    )]
}

/// Core-library keys from `policy/strata.yaml` `core_library_pin_keys` (defaults to `DEFAULT_STRATA_POLICY`).
fn resolve_core_library_pin_keys(policy: Option<&Policy>) -> Vec<String> {
    let from_strata = policy
        .and_then(|p| p.at(&["strata", "core_library_pin_keys"]))
        .and_then(Value::as_array)
        .map(|arr| arr.iter().filter_map(Value::as_str).filter(|k| !k.is_empty()).map(str::to_owned).collect::<Vec<_>>());
    from_strata.unwrap_or_else(|| ["net-wallet", "net-miniscript"].iter().map(|k| (*k).to_owned()).collect())
}

/// Core-library targets (`IMP-<key>` / `COD-<key>-*`) from the policy's `core_library_pin_keys`.
fn is_core_library_target(target: &str, keys: &[String]) -> bool {
    if let Some(key) = target.strip_prefix("IMP-") {
        return keys.iter().any(|k| k == key);
    }
    if let Some(rest) = target.strip_prefix("COD-") {
        return keys
            .iter()
            .any(|key| rest.strip_prefix(key.as_str()).is_some_and(|after| after.starts_with('-') && after.len() > 1));
    }
    false
}

fn resolve_excluded_pin_keys(policy: Option<&Policy>) -> IndexSet<String> {
    let from_strata = policy
        .and_then(|p| p.at(&["strata", "inventory_only_pin_keys"]))
        .and_then(Value::as_array)
        .map(|arr| arr.iter().filter_map(Value::as_str).map(str::to_owned).collect::<Vec<_>>());
    let from_dispatch = policy
        .and_then(|p| p.at(&["dispatch", "replenish", "excluded_pin_keys"]))
        .and_then(Value::as_array)
        .map(|arr| arr.iter().filter_map(Value::as_str).filter(|k| !k.is_empty()).map(str::to_owned).collect::<Vec<_>>());
    if from_strata.is_none() && from_dispatch.is_none() {
        return DEFAULT_EXCLUDED_PIN_KEYS.iter().map(|&s| s.to_owned()).collect();
    }
    let mut keys: IndexSet<String> = from_strata.unwrap_or_default().into_iter().collect();
    if let Some(d) = from_dispatch {
        keys.extend(d);
    }
    keys
}

static EXCLUDED_PATH_TEXT_TOKEN_RE: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r#"(?:^|[\s"'`(\[/:=,-])\.?/?([A-Za-z0-9_.-]+(?:/[A-Za-z0-9_.-]+)+)"#).unwrap());

fn resolve_excluded_pin_path_prefixes(policy: Option<&Policy>) -> HashMap<String, (String, Vec<String>)> {
    let raw = policy
        .and_then(|p| p.at(&["dispatch", "excluded_pin_path_prefixes"]).or_else(|| p.at(&["dispatch", "replenish", "excluded_pin_path_prefixes"])))
        .and_then(Value::as_object);
    let mut out = HashMap::new();
    if let Some(map) = raw {
        for (key, value) in map {
            let Some(arr) = value.as_array() else { continue };
            let prefixes: Vec<String> = arr
                .iter()
                .filter_map(Value::as_str)
                .map(|p| normalize_pin_path(Some(p)).to_owned())
                .filter(|p| !p.is_empty())
                .collect();
            if !prefixes.is_empty() {
                out.insert(key.to_ascii_lowercase(), (key.clone(), prefixes));
            }
        }
        return out;
    }
    for &(key, list) in DEFAULT_EXCLUDED_PIN_PATH_PREFIXES {
        let prefixes: Vec<String> = list
            .iter()
            .map(|p| normalize_pin_path(Some(p)).to_owned())
            .filter(|p| !p.is_empty())
            .collect();
        if !prefixes.is_empty() {
            out.insert(key.to_ascii_lowercase(), (key.to_owned(), prefixes));
        }
    }
    out
}

fn match_excluded_pin_path_prefix<'a>(text_or_path: &str, prefixes: &'a [String]) -> Option<&'a str> {
    let norm = normalize_pin_path(Some(text_or_path)).to_ascii_lowercase();
    if norm.is_empty() {
        return None;
    }
    prefixes
        .iter()
        .find(|prefix| norm.starts_with(&prefix.to_ascii_lowercase()))
        .map(String::as_str)
}

fn find_excluded_path_token_in_text(text: &str, prefixes: &[String]) -> Option<String> {
    if text.is_empty() {
        return None;
    }
    for caps in EXCLUDED_PATH_TEXT_TOKEN_RE.captures_iter(text) {
        let token = caps.get(1).map_or("", |m| m.as_str()).trim_end_matches([')', ',', '.', ':', ';', '\'', '"', '`']);
        if !token.is_empty() && match_excluded_pin_path_prefix(token, prefixes).is_some() {
            return Some(token.to_owned());
        }
    }
    None
}

fn pin_key_from_pin_id(pin_id: Option<&str>) -> Option<&str> {
    let id = pin_id?;
    let m = PIN_ID_PREFIX_RE.find(id)?;
    let key = &id[m.end()..];
    (!key.is_empty()).then_some(key)
}

fn match_excluded_pin_key<'a>(raw_key: &str, excluded: &'a IndexSet<String>) -> Option<&'a str> {
    if let Some(found) = excluded.get(raw_key) {
        return Some(found.as_str());
    }
    let lower = raw_key.to_lowercase();
    excluded.iter().find(|k| k.to_lowercase() == lower).map(String::as_str)
}

fn excluded_key_from_target<'a>(target: &str, excluded: &'a IndexSet<String>) -> Option<&'a str> {
    if let Some(from_pin) = pin_key_from_pin_id(Some(target)) {
        return match_excluded_pin_key(from_pin, excluded);
    }
    if let Some(rest) = target.strip_prefix("IMP-") {
        return match_excluded_pin_key(rest, excluded);
    }
    if let Some(rest) = target.strip_prefix("COD-").or_else(|| target.strip_prefix("SPC-")) {
        let rest_lower = rest.to_lowercase();
        for key in excluded {
            let key_lower = key.to_lowercase();
            if rest_lower == key_lower || rest_lower.starts_with(&format!("{key_lower}-")) {
                return Some(key.as_str());
            }
            if let Some(short_lower) = key_lower.strip_prefix("impl-")
                && !short_lower.is_empty()
                && (rest_lower == short_lower || rest_lower.starts_with(&format!("{short_lower}-")))
            {
                return Some(key.as_str());
            }
        }
    }
    None
}

fn is_meta_graveyard_finding(
    targets: &[&str],
    links: &[LinkEntry<'_>],
    title: &str,
    claim: &str,
    severity_argument: &str,
) -> bool {
    if targets.iter().any(|t| GRV_TARGET_ID_RE.is_match(t)) {
        return true;
    }
    if links.iter().any(|l| {
        matches!(l.link_type, Some("refutes" | "supersedes")) && l.target.is_some_and(|t| GRV_TARGET_ID_RE.is_match(t))
    }) {
        return true;
    }
    let trimmed_claim = js::trim(claim);
    if !trimmed_claim.is_empty() && META_GRV_CLAIM_RE.is_match(trimmed_claim) {
        return true;
    }
    let trimmed_title = js::trim(title);
    if !trimmed_title.is_empty() && META_GRV_TITLE_RE.is_match(trimmed_title) {
        return true;
    }
    let trimmed_sev_arg = js::trim(severity_argument);
    if !trimmed_sev_arg.is_empty() && META_GRV_SEV_ARG_RE.is_match(trimmed_sev_arg) {
        return true;
    }
    false
}

/// Pure points-exclusion predicate (kept 100% identical to TS `isPointsExcludedMetaGraveyardFinding`):
/// whether an accepted finding critiques prose/line-counts/bounds inside a merged `GRV-*`/`MIS-*` record rather than
/// a defect in pinned upstream code, proofs, test vectors, or specifications (`points-12`, #102289, #68744).
/// Never matches `vector-gap`, `impl-bug`, or `sec` findings unless `targets` consists exclusively of `GRV-*`/`MIS-*` IDs.
pub fn is_points_excluded_meta_graveyard_finding(data: &impl AnyJson, effective_severity: &str) -> bool {
    let targets: Vec<&str> = data
        .field("targets")
        .and_then(AnyJson::list)
        .map(|a| a.iter().filter_map(AnyJson::text).collect())
        .unwrap_or_default();
    let targets_grv = targets.iter().any(|t| t.starts_with("GRV-") || t.starts_with("MIS-"));
    let only_targets_grv = !targets.is_empty() && targets.iter().all(|t| t.starts_with("GRV-") || t.starts_with("MIS-"));
    if only_targets_grv {
        return true;
    }

    let finding_type = data.field("finding_type").and_then(AnyJson::text).unwrap_or("");
    if !matches!(finding_type, "discrepancy" | "docs" | "math" | "ambiguity") {
        return false;
    }

    let has_mis_origin = data.field("misalignment_origin").is_some_and(AnyJson::has_fields);
    let parsed_links = extract_links(data.field("links"));
    let links_grv_or_mis = has_mis_origin
        || parsed_links
            .iter()
            .any(|l| l.target.is_some_and(|t| t.starts_with("GRV-") || t.starts_with("MIS-")));
    let refutes_or_supersedes_mis = parsed_links
        .iter()
        .any(|l| matches!(l.link_type, Some("refutes" | "supersedes")) && l.target.is_some_and(|t| t.starts_with("MIS-")));
    let str_field = |k: &str| data.field(k).and_then(AnyJson::text).unwrap_or("");
    let title = str_field("title");
    let summary = str_field("summary");
    let claim = str_field("claim");
    let sev_arg = str_field("severity_argument");
    let title_and_summary = format!("{title}\n{summary}");
    let full_claim_text = format!("{title_and_summary}\n{claim}\n{sev_arg}");

    if (targets_grv || links_grv_or_mis || GRV_OR_MIS_ID_RE.is_match(&full_claim_text))
        && NO_UPSTREAM_DEFECT_RE.is_match(&full_claim_text)
    {
        return true;
    }
    if effective_severity == "informational" {
        if targets_grv
            || refutes_or_supersedes_mis
            || is_meta_graveyard_finding(&targets, &parsed_links, title, claim, sev_arg)
            || GRV_OR_MIS_ID_RE.is_match(title)
        {
            return true;
        }
        if links_grv_or_mis && META_RECORD_SUBJECT_RE.is_match(&title_and_summary) {
            return true;
        }
    }
    false
}

/// Pure points-exclusion predicate (kept 100% identical to TS `isMisalignmentReceiptGraveyard`):
/// whether a graveyard record is a `#misalignment` verification receipt or `refuted-finding` record rather than
/// primary frontier null-result research (`points-12`, #68744).
pub fn is_misalignment_receipt_graveyard(data: &impl AnyJson) -> bool {
    if data.field("kind").and_then(AnyJson::text) == Some("refuted-finding") {
        return true;
    }
    if data.field("verdict").and_then(AnyJson::text).is_some_and(|v| !js::trim(v).is_empty()) {
        return true;
    }
    let str_field = |k: &str| data.field(k).and_then(AnyJson::text).unwrap_or("");
    let subject = str_field("subject");
    if subject.starts_with("MIS-") || subject.starts_with("GRV-") {
        return true;
    }
    let task = str_field("task");
    if task.starts_with("TASK-") && subject.starts_with("TASK-") && task != subject {
        return true;
    }
    if extract_links(data.field("links")).iter().any(|l| l.target.is_some_and(|t| t.starts_with("MIS-"))) {
        return true;
    }
    let text = format!(
        "{}\n{}\n{}\n{}",
        str_field("title"),
        str_field("summary"),
        str_field("what_was_tried"),
        str_field("where_it_broke"),
    );
    MIS_RECEIPT_TEXT_RE.is_match(&text)
}

#[derive(Default)]
pub struct FindingScopeOpts<'a> {
    pub branch: Option<&'a BranchInfo>,
    pub body: Option<&'a str>,
    pub policy: Option<&'a Policy>,
    pub amendment: bool,
    pub task_subject: Option<&'a str>,
}

fn is_amendment_exempt_rule(rule: &str) -> bool {
    matches!(
        rule,
        "finding.pin-required"
            | "finding.out-of-scope-rpc"
            | "finding.out-of-scope-excluded-pin"
            | "finding.out-of-scope-excluded-path"
            | "finding.unsolicited-aux-informational"
            | "finding.meta-graveyard-informational"
    )
}

/// Check an amended finding against both its base and head records.
/// Rule 0/B1/C/U1/M1 violations already present in the base record remain exempt; newly introduced violations are reported.
pub fn check_finding_record_scope_with_base(
    file_path: &str,
    data: &impl AnyJson,
    base_data: &impl AnyJson,
    opts: FindingScopeOpts<'_>,
) -> Res<Vec<Issue>> {
    if !opts.amendment {
        return check_finding_record_scope(file_path, data, opts);
    }
    let base_opts = FindingScopeOpts { branch: opts.branch, body: opts.body, policy: opts.policy, amendment: false, task_subject: opts.task_subject };
    let base_issues = check_finding_record_scope(file_path, base_data, base_opts)?;
    let head_opts = FindingScopeOpts { branch: opts.branch, body: opts.body, policy: opts.policy, amendment: false, task_subject: opts.task_subject };
    let head_issues = check_finding_record_scope(file_path, data, head_opts)?;
    Ok(head_issues
        .into_iter()
        .filter(|i| {
            !(is_amendment_exempt_rule(&i.rule)
                && base_issues.iter().any(|b| b.rule == i.rule && b.message == i.message))
        })
        .collect())
}

/// Check one parsed record front matter against the mission-scope rules.
/// Findings get Rules 0/A/B1/B2/C/U1; graveyard records get only Rule A (Qt/GUI out of scope), preserving the
/// finding-only distinctions for pins, RPC paths, net-node scope, excluded pins and unsolicited informationals.
///
/// Issue limits (#50963): core-library targets come from `policy/strata.yaml` `core_library_pin_keys` and are exempt
/// from Rule B2 unless the finding explicitly targets `net-node`, which still enforces B2. The points classifier's
/// treatment of `src/script/interpreter` as a core SHRINCS path is NOT a gate exemption: an interpreter pin still
/// needs a SHRINCS upgrade nexus here. AGENTS.md section 1.9 is context, not protocol, and `policy/points.yaml`
/// tiers describe scoring, not a blanket ban on all null results. No #51444 decision is encoded in this helper.
pub fn check_finding_record_scope(file_path: &str, data: &impl AnyJson, opts: FindingScopeOpts<'_>) -> Res<Vec<Issue>> {
    if opts.branch.is_some_and(|b| b.kind == "maintainer") {
        return Ok(vec![]);
    }
    let str_field = |k: &str| data.field(k).and_then(AnyJson::text).unwrap_or("");
    let pins = extract_pins(data.field("pins"));
    if GRAVEYARD_MD_RE.is_match(file_path) {
        return Ok(check_qt_scope(
            file_path,
            str_field("title"),
            str_field("summary"),
            str_field("claim"),
            &pins,
        ));
    }
    let targets: Vec<&str> = data.field("targets").and_then(AnyJson::list).map(|a| a.iter().filter_map(AnyJson::text).collect()).unwrap_or_default();
    let links = extract_links(data.field("links"));
    let task = str_field("task");
    let effective_task = if !task.is_empty() { task } else { opts.branch.and_then(|b| b.task.as_deref()).unwrap_or("") };
    let title = str_field("title");
    let summary = str_field("summary");
    let claim = str_field("claim");

    let mut issues: Vec<Issue> = vec![];

    // Rule 0: Every new finding PR must include at least one concrete entry in `pins:` with non-empty `pin` and `path`.
    // Amendments are exempt: findings merged before this rule have `pins: []` and must stay correctable.
    let concrete_pins: Vec<&PinEntry<'_>> = pins
        .iter()
        .filter(|p| p.pin.is_some_and(|s| !js::trim(s).is_empty()) && !normalize_pin_path(p.path).is_empty())
        .collect();
    if !opts.amendment && concrete_pins.is_empty() {
        issues.push(err(
            file_path,
            "finding.pin-required",
            "new findings must include at least one concrete entry in frontmatter `pins:` with both `pin` and `path` (empty `pins: []` is not permitted)",
        ));
    }

    // Rule A: Hard reject `bitcoin-qt` / desktop Qt GUI findings (`src/qt/**`, `src/gui/**`, `*.ui`, or Qt/GUI symbols).
    issues.extend(check_qt_scope(file_path, title, summary, claim, &pins));

    // Rule B1: Hard reject non-SHRINCS `src/rpc/**` paths and unpinned references to the 3 SHRINCS-touched RPC files.
    let mut line_pinned_allowed_rpc_paths: HashSet<String> = HashSet::new();
    let mut rpc_violation: Option<String> = None;
    for p in &pins {
        let norm = normalize_pin_path(p.path);
        if !ANY_RPC_PIN_PATH_RE.is_match(norm) {
            continue;
        }
        if !ALLOWED_NET_NODE_RPC_PATH_RE.is_match(norm) {
            rpc_violation = Some(format!(
                "unmodified upstream Bitcoin Core RPC path {norm} is out of scope (only line-pinned src/rpc/{{blockchain,rawtransaction,mempool}}.cpp are permitted)"
            ));
            break;
        }
        if !has_line_pin(p) {
            rpc_violation = Some(format!(
                "SHRINCS-touched RPC file {norm} must be explicitly line-pinned (set `lines:` in frontmatter `pins:`)"
            ));
            break;
        }
        line_pinned_allowed_rpc_paths.insert(norm.to_lowercase());
    }
    if rpc_violation.is_none() {
        let rpc_texts = [title, summary, claim].into_iter().chain(pins.iter().map(|p| p.symbol.unwrap_or("")));
        'outer: for text in rpc_texts {
            if text.is_empty() {
                continue;
            }
            let lower = text.to_ascii_lowercase();
            for caps in RPC_TEXT_REF_RE.as_regex().captures_iter(&lower) {
                let raw = caps.get(1).map_or("", |m| m.as_str());
                let ref_path = raw.trim_end_matches([')', ',', '.', ':', ';', '\'', '"', '`']);
                if !ALLOWED_NET_NODE_RPC_PATH_RE.is_match_lower(ref_path) {
                    let shown = if ref_path.is_empty() { "src/rpc/" } else { ref_path };
                    rpc_violation = Some(format!(
                        "unmodified upstream Bitcoin Core RPC reference ({shown}) is out of scope (only line-pinned src/rpc/{{blockchain,rawtransaction,mempool}}.cpp are permitted)"
                    ));
                    break 'outer;
                }
                if !line_pinned_allowed_rpc_paths.contains(ref_path) {
                    rpc_violation = Some(format!(
                        "RPC reference {ref_path} must be explicitly line-pinned in frontmatter `pins:` with `lines:`"
                    ));
                    break 'outer;
                }
            }
        }
    }
    let rpc_emitted = rpc_violation.is_some() && !opts.amendment;
    if let Some(ref msg) = rpc_violation && !opts.amendment {
        issues.push(err(file_path, "finding.out-of-scope-rpc", msg.clone()));
    }

    // Rule B2: Require verified SHRINCS/P2MR upgrade/modified paths on `net-node` (`bitcoin-dev`) with NO prose keyword bypass.
    let references_net_node = targets
        .iter()
        .copied()
        .chain(links.iter().map(|l| l.target.unwrap_or("")))
        .chain(pins.iter().map(|p| p.pin.unwrap_or("")))
        .any(|r| NET_NODE_REF_RE.is_match(r));
    let targets_net_node = targets.iter().any(|t| NET_NODE_REF_RE.is_match(t));
    let pins_only_net_node =
        !concrete_pins.is_empty() && concrete_pins.iter().all(|p| p.pin.is_some_and(|id| !id.is_empty() && NET_NODE_PIN_ID_RE.is_match(id)));
    let core_library_keys = resolve_core_library_pin_keys(opts.policy);
    let targets_core_library = targets.iter().any(|t| is_core_library_target(t, &core_library_keys));
    if references_net_node && (targets_net_node || pins_only_net_node || !targets_core_library) {
        let net_node_pins: Vec<&PinEntry<'_>> = concrete_pins.iter().copied().filter(|p| p.pin.is_none_or(|id| NET_NODE_PIN_ID_RE.is_match(id))).collect();
        let has_dedicated_upgrade_pin = net_node_pins.iter().any(|p| PINNED_SHRINCS_UPGRADE_PATH_RE.is_match(normalize_pin_path(p.path)));
        let has_modified_core_pin = net_node_pins.iter().any(|p| {
            let norm = normalize_pin_path(p.path);
            PINNED_SHRINCS_MODIFIED_CORE_PATH_RE.is_match(norm) || (ALLOWED_NET_NODE_RPC_PATH_RE.is_match(norm) && has_line_pin(p))
        });
        let mut parts: Vec<String> = vec![title.to_owned(), summary.to_owned(), claim.to_owned()];
        parts.extend(targets.iter().map(|t| (*t).to_owned()));
        parts.extend(pins.iter().map(|p| format!("{} {}", p.path.unwrap_or(""), p.symbol.unwrap_or(""))));
        let full_nexus_text = strip_org_names(&parts.join(" "));
        let has_upgrade_nexus = has_shrincs_upgrade_nexus_re().is_match(&full_nexus_text);
        let passes_net_node_scope = has_dedicated_upgrade_pin || (has_modified_core_pin && has_upgrade_nexus);

        let only_rpc_pins = !net_node_pins.is_empty() && net_node_pins.iter().all(|p| ANY_RPC_PIN_PATH_RE.is_match(normalize_pin_path(p.path)));
        // Another rule says it already: the violation of the RPC rule, or the missing pins.
        let rpc_says_it = rpc_emitted && only_rpc_pins && has_upgrade_nexus;
        let pins_say_it = concrete_pins.is_empty() && has_upgrade_nexus;
        if !passes_net_node_scope && !rpc_says_it && !pins_say_it {
            issues.push(err(
                file_path,
                "finding.out-of-scope-generic-node",
                "net-node findings must cite a verified SHRINCS/P2MR upgrade or modified path from PIN-R4-net-node (unmodified upstream Bitcoin Core / CWallet paths are out of scope even when prose mentions SHRINCS or P2MR)",
            ));
        }
    }

    // Rule C: Reject findings scoped to excluded inventory-only / related-work-only pins.
    // Amendments to a finding already on the base branch are exempt, so merged records can still be corrected.
    let excluded_pins = resolve_excluded_pin_keys(opts.policy);
    let concrete_pin_keys: Vec<&str> = pins.iter().filter_map(|p| pin_key_from_pin_id(p.pin)).collect();
    let excluded_pin_hits: Vec<&str> = concrete_pin_keys.iter().filter_map(|k| match_excluded_pin_key(k, &excluded_pins)).collect();
    let in_scope_pin_hits = concrete_pin_keys.iter().filter(|k| match_excluded_pin_key(k, &excluded_pins).is_none()).count();
    let excluded_target_hits: Vec<&str> = targets.iter().filter_map(|t| excluded_key_from_target(t, &excluded_pins)).collect();
    let all_pins_excluded = !concrete_pin_keys.is_empty() && in_scope_pin_hits == 0;
    if !opts.amendment && (all_pins_excluded || !excluded_target_hits.is_empty()) {
        let mut matched_keys: Vec<&str> = excluded_pin_hits.into_iter().chain(excluded_target_hits).collect();
        matched_keys.sort_by(|a, b| js::cmp(a, b));
        matched_keys.dedup();
        issues.push(err(
            file_path,
            "finding.out-of-scope-excluded-pin",
            format!("pins/targets [{}] are inventory-only or related-work-only repos outside active SHRINCS review scope", matched_keys.join(", ")),
        ));
    }

    // Rule C2 (#146301): Reject new findings targeting per-pin excluded non-consensus path prefixes
    // (`policy/dispatch.yaml` `excluded_pin_path_prefixes`), checking both `pins[].path` and path tokens in
    // `title`, `claim`, and `evidence` when the finding pins that key. Amendments to pre-existing records stay exempt.
    if !opts.amendment && !concrete_pin_keys.is_empty() {
        let excluded_path_prefixes = resolve_excluded_pin_path_prefixes(opts.policy);
        if !excluded_path_prefixes.is_empty() {
            let evidence = str_field("evidence");
            let mut checked_keys: HashSet<&str> = HashSet::new();
            let mut matched: Vec<String> = Vec::new();
            for p in &pins {
                let Some(raw_key) = pin_key_from_pin_id(p.pin) else { continue };
                let Some((rule_key, prefixes)) = excluded_path_prefixes.get(&raw_key.to_ascii_lowercase()) else { continue };
                let norm_path = normalize_pin_path(p.path);
                if !norm_path.is_empty() && match_excluded_pin_path_prefix(norm_path, prefixes).is_some() {
                    matched.push(format!("{rule_key}:{norm_path}"));
                }
                if checked_keys.insert(rule_key.as_str()) {
                    for field in [title, claim, evidence] {
                        if let Some(hit) = find_excluded_path_token_in_text(field, prefixes) {
                            matched.push(format!("{rule_key}:{hit}"));
                            break;
                        }
                    }
                }
            }
            if !matched.is_empty() {
                matched.sort_by(|a, b| js::cmp(a, b));
                matched.dedup();
                issues.push(err(
                    file_path,
                    "finding.out-of-scope-excluded-path",
                    format!("excluded non-consensus pin path(s) [{}] are outside active SHRINCS review scope (#146301)", matched.join(", ")),
                ));
            }
        }
    }

    // Rule U1: Reject unsolicited informational findings targeting external/inventory-only software.
    // Amendments are exempt, so an author can still correct a merged finding or lower it to informational.
    if !opts.amendment && effective_task == "unsolicited-finding" {
        let claimed_severity = str_field("claimed_severity");
        let finding_type = str_field("finding_type");
        if claimed_severity == "informational" {
            let valid_pins: Vec<Value> = pins
                .iter()
                .filter_map(|p| {
                    let pin = p.pin.filter(|s| !s.is_empty())?;
                    let mut obj = json!({ "pin": pin, "path": p.path.unwrap_or("") });
                    if let Some(sym) = p.symbol.filter(|s| !s.is_empty()) {
                        obj["symbol"] = sym.into();
                    }
                    Some(obj)
                })
                .collect();
            let valid_links: Vec<Value> = links
                .iter()
                .filter_map(|l| {
                    let target = l.target.filter(|s| !s.is_empty())?;
                    Some(json!({ "type": l.link_type.unwrap_or("about"), "target": target }))
                })
                .collect();
            let default_policy = Policy::default();
            let policy = opts.policy.unwrap_or(&default_policy);
            let cls = classify_record_mission(
                &MissionInput {
                    id: data.field("id").and_then(AnyJson::text).map(str::to_owned),
                    targets: targets.iter().map(|t| (*t).to_owned()).collect(),
                    pins: valid_pins,
                    links: valid_links,
                    finding_type: (!finding_type.is_empty()).then(|| finding_type.to_owned()),
                    subject: None,
                    title: Some(title.to_owned()),
                    summary: Some(summary.to_owned()),
                    claim: Some(claim.to_owned()),
                    explicit_stratum: None,
                },
                None,
                policy,
                policy.at(&["points"]),
            )?;
            if matches!(cls.mission_tier, "auxiliary-apps" | "inventory-only") {
                issues.push(err(
                    file_path,
                    "finding.unsolicited-aux-informational",
                    "unsolicited informational findings targeting external/inventory-only ecosystem software are out of scope; submit low+ findings or use assigned tasks",
                ));
            }
        }
    }

    // Rule M1 (#102289, #117424): Reject standalone informational findings whose subject is disputing merged `GRV-*`
    // graveyard / null-result prose on non-`#misalignment` tasks (bypassing `null_result_daily_cap`, whip-sawing reviewers,
    // and retiring real research tasks unanswered). Genuine `low+` upstream defects citing a `GRV-*`, prior-art `cites`
    // links on informational code/spec findings, `#misalignment` verification tasks, and amendments to pre-existing merged
    // records stay allowed.
    let is_misalignment_subject = opts.task_subject.is_some_and(|s| s.ends_with("#misalignment"));
    if !opts.amendment && !is_misalignment_subject {
        let claimed_severity = str_field("claimed_severity");
        let severity_argument = str_field("severity_argument");
        if claimed_severity == "informational"
            && is_meta_graveyard_finding(&targets, &links, title, claim, severity_argument)
        {
            issues.push(err(
                file_path,
                "finding.meta-graveyard-informational",
                "informational findings disputing merged GRV-* graveyard/null-result prose are out of scope on non-misalignment tasks (#102289); report real upstream code/spec defects as low+ findings, or supersede/cite graveyard records via a linked graveyard/GRV-* record (supersedes/cites) or platform errata issue",
            ));
        }
    }

    Ok(issues)
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn excluded_pin_path_prefixes_reject_non_consensus_modules_and_allow_core_paths() {
        let fnd_path = "findings/FND-090001/finding.md";
        let musig = json!({
            "id": "FND-090001",
            "title": "MuSig nonce bug",
            "summary": "Non-consensus module.",
            "claim": "MuSig nonce handling in p521.",
            "evidence": "Checked source.",
            "targets": ["IMP-ext-libsecp521r1"],
            "pins": [{ "pin": "PIN-R4-ext-libsecp521r1", "path": "p521/src/modules/musig/main_impl.h" }]
        });
        let issues = check_finding_record_scope(fnd_path, &musig, FindingScopeOpts::default()).unwrap();
        assert_eq!(issues.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(), vec!["finding.out-of-scope-excluded-path"]);

        // Text token in evidence/claim when pinning that key is also caught.
        let ecdsa_in_evidence = json!({
            "id": "FND-090002",
            "title": "Header mismatch",
            "summary": "Checks header.",
            "claim": "Signature check diverges.",
            "evidence": "Inspect `p521/include/secp521r1_ecdsa_s2c.h` lines 10-20.",
            "targets": ["IMP-ext-libsecp521r1"],
            "pins": [{ "pin": "PIN-R4-ext-libsecp521r1", "path": "p521/src/secp521r1.c" }]
        });
        let text_issues = check_finding_record_scope(fnd_path, &ecdsa_in_evidence, FindingScopeOpts::default()).unwrap();
        assert_eq!(text_issues.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(), vec!["finding.out-of-scope-excluded-path"]);

        // Core consensus p521 path remains allowed.
        let core_p521 = json!({
            "id": "FND-090003",
            "title": "Scalar reduction edge case in p521",
            "summary": "Core scalar check.",
            "claim": "Scalar reduction in p521/src/scalar_impl.h misses carry.",
            "evidence": "Reviewed p521/src/scalar_impl.h.",
            "targets": ["IMP-ext-libsecp521r1"],
            "pins": [{ "pin": "PIN-R4-ext-libsecp521r1", "path": "p521/src/scalar_impl.h" }]
        });
        assert!(check_finding_record_scope(fnd_path, &core_p521, FindingScopeOpts::default()).unwrap().is_empty());

        // Amendments keep pre-existing violations exempt and report newly introduced ones.
        assert!(check_finding_record_scope(fnd_path, &musig, FindingScopeOpts { amendment: true, ..FindingScopeOpts::default() }).unwrap().is_empty());
        assert!(check_finding_record_scope_with_base(fnd_path, &musig, &musig, FindingScopeOpts { amendment: true, ..FindingScopeOpts::default() }).unwrap().is_empty());
        let added = check_finding_record_scope_with_base(fnd_path, &musig, &core_p521, FindingScopeOpts { amendment: true, ..FindingScopeOpts::default() }).unwrap();
        assert_eq!(added.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(), vec!["finding.out-of-scope-excluded-path"]);
    }
}
