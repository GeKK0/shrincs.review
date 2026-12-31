//! Follow-up questions raised to the swarm (ADR 0016). Mirrors checker/src/follow-ups.ts.
//! Not ported: `validateFollowUps` and the gate's checks (part 3).
use crate::checker::{interned::Id, packed_json::Json, part::Part};
use super::{envelope::envelope, issues::{Issue, err}, model::{RecordFile, RepoContent}, policy::Policy, text::{locale_cmp, tokens}};
use crate::{context::Ctx, js, util::{Res, numbers, strings}};
use rayon::prelude::*;
use rustc_hash::{FxHashMap, FxHashSet};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};
use std::{collections::{HashMap, HashSet}, sync::{Arc, LazyLock}};
use unicode_normalization::UnicodeNormalization;

/// Subjects of the tasks made from follow-ups start with this (the derived lead ID).
pub const FOLLOW_UP_SUBJECT_PREFIX: &str = "LEAD-auto-";

/// `policy.rates.follow_ups` over the defaults.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct FollowUpPolicy {
    /// Max follow-ups per PR (and per record).
    pub per_pr: f64,
    /// Max follow-ups per person (first author of the carrying record) in any rolling window.
    pub per_person_window: f64,
    pub window_days: f64,
    /// Token Jaccard similarity at or above which two titles/questions are duplicates.
    pub similarity: f64,
    /// Texts with fewer distinct tokens are compared by exact normalised equality only.
    pub min_tokens: f64,
    /// ADR 0033: on import each open (proposed) follow-up becomes a synthetic lead-research task.
    pub auto_task: bool,
    /// ADR 0033: at most this many auto tasks per asker per UTC day (carrying record's `created`).
    pub auto_tasks_per_person_per_day: f64,
    /// ADR 0033: slots on each auto task.
    pub auto_task_slots: f64,
}

pub fn follow_up_policy(policy: &Policy) -> FollowUpPolicy {
    let n = |k: &str, d: f64| policy.num(&["rates", "follow_ups", k]).unwrap_or(d);
    FollowUpPolicy {
        per_pr: n("per_pr", 3.0), per_person_window: n("per_person_window", 10.0), window_days: n("window_days", 7.0), similarity: n("similarity", 0.8),
        min_tokens: n("min_tokens", 3.0), auto_task: policy.at(&["rates", "follow_ups", "auto_task"]).is_none_or(|v| crate::js::truthy(Some(v))),
        auto_tasks_per_person_per_day: n("auto_tasks_per_person_per_day", 3.0), auto_task_slots: n("auto_task_slots", 1.0),
    }
}

/// A proposed lead derived from one merged follow-up entry. Contributor text: always serve it enveloped.
#[derive(Clone, Debug)]
pub struct DerivedLead {
    /// LEAD-auto-<record-id>-<n>
    pub id: Id,
    /// Record ID carrying the follow-up.
    pub source: Id,
    pub source_path: Part,
    /// 1-based position in the record's follow_ups list.
    pub index: usize,
    pub title: Part,
    pub question: Part,
    pub why: Part,
    pub targets: Box<[Id]>,
    pub severity_guess: Option<Id>,
    pub suggested_kind: Id,
    /// Attribution only (authors of the carrying record). Never feeds points (ADR 0016).
    pub credited: Box<[i64]>,
    /// The record carrying the follow-up. None for a lead that a test made.
    pub record: Option<Arc<RecordFile>>,
    pub created: Id,
    /// `proposed` until a `LEAD-` file promotes it; then that lead's recorded state.
    pub state: Id,
    pub promoted_to: Option<Id>,
}

impl DerivedLead {
    /// The agent of the record.
    pub fn agent(&self) -> Option<&Json> {
        self.record.as_ref()?.get("agent")
    }
}

/// Every merged record that carries a `follow_ups` list, by date and ID. Redacted findings are skipped, with their reviews.
fn carriers(repo: &RepoContent) -> Vec<&Arc<RecordFile>> {
    let redacted = |d: &Arc<RecordFile>| d.str("kind") == Some("redaction") || d.str("outcome") == Some("redacted");
    let mut out: Vec<&Arc<RecordFile>> = repo.findings.iter().filter(|b| !b.decisions.iter().any(redacted)).flat_map(|b| std::iter::once(&b.finding).chain(&b.reviews))
        .chain(&repo.reviews).chain(&repo.coverage).chain(&repo.graveyard)
        .chain(repo.nodes.iter().filter(|n| {
            let name = n.path.rsplit('/').next().unwrap_or("");
            matches!(name.split('-').next(), Some("CON" | "SPC" | "COD" | "IMP" | "DIG" | "TOP" | "DOS"))
        }))
        .filter(|r| r.get("follow_ups").is_some_and(|f| !f.is_null())).collect();
    out.sort_by(|a, b| locale_cmp(a.str("created").unwrap_or(""), b.str("created").unwrap_or("")).then_with(|| locale_cmp(a.id(), b.id())));
    out
}

/// The follow-up leads of one content, derived once: `follow_up_leads(repo)`.
pub struct FollowUpLeads(pub Vec<DerivedLead>, HashMap<Id, u32>);

impl FollowUpLeads {
    fn new(leads: Vec<DerivedLead>) -> FollowUpLeads {
        let at = leads.iter().enumerate().map(|(i, d)| (d.id, i as u32)).collect();
        FollowUpLeads(leads, at)
    }
    /// The last lead with an ID.
    pub fn get(&self, id: &str) -> Option<&DerivedLead> {
        self.1.get(id).map(|&i| &self.0[i as usize])
    }
}

/// `derive_follow_ups(repo)`, kept with the content. Only its records decide the leads, so every reader of one content
/// shares one list: the import, the snapshot, the live status, the task map, work packets, node pages and MCP.
pub fn follow_up_leads(repo: &RepoContent) -> Arc<FollowUpLeads> {
    repo.memo.get(|| FollowUpLeads::new(derive_follow_ups(repo)))
}

/// Derive proposed leads from every merged follow-up (deterministic order: record created, record ID, index).
pub fn derive_follow_ups(repo: &RepoContent) -> Vec<DerivedLead> {
    let mut leads: Vec<&Arc<RecordFile>> = repo.leads.iter().collect();
    leads.sort_by(|a, b| locale_cmp(a.id(), b.id()));
    let mut promoted: HashMap<String, &RecordFile> = HashMap::new();
    for l in leads {
        for f in l.strings("from_follow_ups") {
            promoted.entry(f).or_insert(l);
        }
    }
    let mut out = vec![];
    for r in carriers(repo) {
        for (i, e) in r.get("follow_ups").and_then(Json::as_array).into_iter().flatten().enumerate() {
            let text = |k: &str| e.get(k).and_then(Json::as_str);
            let (Some(_), Some(_)) = (text("title"), text("question")) else { continue };
            // A text of this follow-up, by the same way from the record.
            let part = |k: &str| Part::of(r, |r| r.get("follow_ups")?.as_array()?[i].get(k)?.as_str());
            let id = format!("LEAD-auto-{}-{}", r.id(), i + 1);
            let lead = promoted.get(&id);
            out.push(DerivedLead {
                source: r.id().into(), source_path: Part::of(r, |r| Some(&r.path)), index: i + 1, title: part("title"), question: part("question"),
                why: part("why"), targets: strings(e.get("targets")).iter().map(|t| Id::new(t)).collect(), severity_guess: text("severity_guess").map(Id::new),
                suggested_kind: text("suggested_kind").unwrap_or("lead-research").into(), credited: numbers(r.get("authors")).into(),
                record: Some(r.clone()), created: r.str("created").unwrap_or("").into(),
                state: lead.map_or("proposed", |l| l.str("state").unwrap_or("")).into(), promoted_to: lead.map(|l| l.id().into()), id: id.as_str().into(),
            });
        }
    }
    out
}

/// ADR 0033 + #150029: which open follow-ups become tasks on import. Proposed (not promoted) only; deduped with
/// `PreparedSimilarity` token-Jaccard similarity against earlier accepted follow-ups (and, when `repo` is provided,
/// against merged findings, graveyard records, and tasks on overlapping targets); at most
/// `auto_tasks_per_person_per_day` per first asker per UTC day unless bypassed by a campaign.
/// Deterministic over the merged tree.
pub fn select_follow_up_indices(
    leads: &[DerivedLead],
    repo: Option<&RepoContent>,
    p: &FollowUpPolicy,
    bypass_daily_cap: &HashSet<String>,
    exclude: &HashSet<String>,
) -> Vec<usize> {
    if !p.auto_task {
        return Vec::new();
    }
    select_prepared(leads, &prepare_selection(leads, repo, p), p, bypass_daily_cap, exclude)
}

/// What the selection reads of the leads and the merged records, which the content and the similarity rule alone decide. An
/// import makes it before it takes the writer: comparing texts there held up all other writes for 14 s (2026-12-28).
pub struct PreparedSelection {
    rule: (u64, u64),
    /// Per lead its question and title; None for one that is not proposed, has no text, or repeats a merged record on one of its
    /// targets.
    texts: Vec<Option<[Text; 2]>>,
}

fn similarity_rule(p: &FollowUpPolicy) -> (u64, u64) {
    (p.similarity.to_bits(), p.min_tokens.to_bits())
}

/// `prepare_selection` of `follow_up_leads(repo)`, kept with the content.
pub fn prepared_selection(repo: &RepoContent, p: &FollowUpPolicy) -> Arc<PreparedSelection> {
    let of = || prepare_selection(&follow_up_leads(repo).0, Some(repo), p);
    let kept = repo.memo.get(of);
    if kept.rule == similarity_rule(p) { kept } else { Arc::new(of()) }
}

fn prepare_selection(leads: &[DerivedLead], repo: Option<&RepoContent>, p: &FollowUpPolicy) -> PreparedSelection {
    let texts: Vec<Option<[PreparedSimilarity; 2]>> = leads.par_iter()
        .map(|d| (d.state == "proposed").then(|| [&d.question, &d.title].map(|t| PreparedSimilarity::new(t))).filter(|t| !t.iter().all(PreparedSimilarity::is_empty)))
        .collect();
    let mut ids = TextIds::default();
    let mut texts: Vec<Option<[Text; 2]>> = texts.into_iter().map(|t| t.map(|t| t.map(|t| ids.text(t)))).collect();
    if let Some(repo) = repo {
        let wanted = leads.iter().zip(&texts).filter(|(_, t)| t.is_some()).flat_map(|(d, _)| d.targets.iter().map(|t| t.as_str())).filter(|t| !t.is_empty()).collect();
        let corpus = build_follow_up_corpus_by_target(repo, &wanted, &mut ids);
        texts.par_iter_mut().zip(leads).for_each(|(text, d)| {
            let repeats = |[question, title]: &[Text; 2]| {
                d.targets.iter().filter_map(|t| corpus.get(t.as_str())).any(|pool| pool.matches(question, p) || pool.matches(title, p))
            };
            if text.as_ref().is_some_and(repeats) {
                *text = None;
            }
        });
    }
    PreparedSelection { rule: similarity_rule(p), texts }
}

/// `select_follow_up_indices` of the leads that `prepared` was made from.
pub fn select_prepared(
    leads: &[DerivedLead],
    prepared: &PreparedSelection,
    p: &FollowUpPolicy,
    bypass_daily_cap: &HashSet<String>,
    exclude: &HashSet<String>,
) -> Vec<usize> {
    if !p.auto_task {
        return Vec::new();
    }
    assert_eq!(leads.len(), prepared.texts.len(), "prepared from other follow-ups");
    let mut accepted = SimilarityPool::default();
    let mut per_day: HashMap<(Option<i64>, String), i64> = HashMap::new();
    let mut out = Vec::new();
    for (idx, (d, texts)) in leads.iter().zip(&prepared.texts).enumerate() {
        let Some([question, title]) = texts.as_ref().filter(|_| !exclude.contains(d.id.as_str())) else { continue };
        if accepted.matches(question, p) || accepted.matches(title, p) {
            continue;
        }
        if !bypass_daily_cap.contains(d.id.as_str()) {
            let n = per_day.entry((d.credited.first().copied(), js::slice(&d.created, 0, 10).into_owned())).or_default();
            if *n as f64 >= p.auto_tasks_per_person_per_day {
                continue;
            }
            *n += 1;
        }
        accepted.insert(question);
        accepted.insert(title);
        out.push(idx);
    }
    out
}

/// ADR 0033: which open follow-ups become tasks on import. Proposed (not promoted) only; dedupe with
/// `PreparedSimilarity` token-Jaccard similarity (first wins); at most `auto_tasks_per_person_per_day` per first
/// asker per UTC day unless bypassed by a campaign. Deterministic over the merged tree.
///
/// `bypass_daily_cap`: derived lead IDs that bypass `auto_tasks_per_person_per_day` (budgeted campaign waves); `exclude`:
/// those that get no task (tasks at or beyond `max_follow_up_depth`).
pub fn auto_task_follow_ups(leads: &[DerivedLead], p: &FollowUpPolicy, bypass_daily_cap: &HashSet<String>, exclude: &HashSet<String>) -> Res<Vec<DerivedLead>> {
    Ok(select_follow_up_indices(leads, None, p, bypass_daily_cap, exclude).into_iter().map(|i| leads[i].clone()).collect())
}

/// Same as [`auto_task_follow_ups`], additionally screening proposed follow-ups against merged findings, graveyard
/// records, and tasks on overlapping targets via `PreparedSimilarity` (#150029).
pub fn auto_task_follow_ups_in_repo(
    leads: &[DerivedLead],
    repo: &RepoContent,
    p: &FollowUpPolicy,
    bypass_daily_cap: &HashSet<String>,
    exclude: &HashSet<String>,
) -> Res<Vec<DerivedLead>> {
    Ok(select_follow_up_indices(leads, Some(repo), p, bypass_daily_cap, exclude).into_iter().map(|i| leads[i].clone()).collect())
}

/// A `PreparedSimilarity` with numbers for its texts, from one `TextIds`.
#[derive(Clone)]
struct Text {
    /// The number of the normalised text; None without letters or digits.
    norm: Option<u32>,
    /// The numbers of its words, ascending.
    words: Box<[u32]>,
}

/// The number of each word and of each normalised text, in the order of first use.
#[derive(Default)]
struct TextIds {
    words: FxHashMap<String, u32>,
    norms: FxHashMap<String, u32>,
}

impl TextIds {
    fn text(&mut self, t: PreparedSimilarity) -> Text {
        let number = |of: &mut FxHashMap<String, u32>, t: String| {
            let next = of.len() as u32;
            *of.entry(t).or_insert(next)
        };
        let mut words: Box<[u32]> = t.tokens.into_iter().map(|w| number(&mut self.words, w)).collect();
        words.sort_unstable();
        Text { norm: (!t.norm.is_empty()).then(|| number(&mut self.norms, t.norm)), words }
    }
}

/// Texts that `matches` compares a candidate with, by the rule of `PreparedSimilarity::matches_prepared`.
#[derive(Default)]
struct SimilarityPool {
    norms: FxHashSet<u32>,
    /// By word: the items with that word.
    by_word: FxHashMap<u32, Vec<u32>>,
    /// Per item, its words.
    items: Vec<Box<[u32]>>,
}

impl SimilarityPool {
    fn insert(&mut self, item: &Text) {
        if !item.norm.is_some_and(|n| self.norms.insert(n)) {
            return;
        }
        let idx = self.items.len() as u32;
        for &w in &item.words {
            self.by_word.entry(w).or_default().push(idx);
        }
        self.items.push(item.words.clone());
    }

    /// Looks up the candidate's rarest words first, and stops where no item that is still unseen can reach the similarity.
    /// The lists of common words name almost every item: with them, an import takes time by the square of the follow-ups.
    fn matches(&self, candidate: &Text, p: &FollowUpPolicy) -> bool {
        let Some(norm) = candidate.norm else { return false };
        if self.norms.contains(&norm) {
            return true;
        }
        let n = candidate.words.len();
        if (n as f64) < p.min_tokens {
            return false;
        }
        let enough = |shared: usize, m: usize| shared as f64 / (n + m - shared) as f64 >= p.similarity;
        let mut rarest: Vec<&[u32]> = candidate.words.iter().filter_map(|w| self.by_word.get(w)).map(Vec::as_slice).collect();
        rarest.sort_unstable_by_key(|l| l.len());
        for (i, list) in rarest.iter().enumerate() {
            // An item that is in none of the lists before shares at most the words from here on.
            let most = rarest.len() - i;
            if !enough(most, most) {
                break;
            }
            for &idx in *list {
                let item = &self.items[idx as usize];
                let m = item.len();
                if (m as f64) >= p.min_tokens && enough(most.min(m), m) && enough(shared_words(&candidate.words, item), m) {
                    return true;
                }
            }
        }
        false
    }
}

/// How many numbers two ascending lists have in common.
fn shared_words(a: &[u32], b: &[u32]) -> usize {
    let (mut i, mut j, mut n) = (0, 0, 0);
    while i < a.len() && j < b.len() {
        match a[i].cmp(&b[j]) {
            std::cmp::Ordering::Less => i += 1,
            std::cmp::Ordering::Greater => j += 1,
            std::cmp::Ordering::Equal => (i, j, n) = (i + 1, j + 1, n + 1),
        }
    }
    n
}

fn build_follow_up_corpus_by_target(repo: &RepoContent, wanted: &HashSet<&str>, ids: &mut TextIds) -> HashMap<String, SimilarityPool> {
    let mut by_target: HashMap<String, SimilarityPool> = HashMap::new();
    if wanted.is_empty() {
        return by_target;
    }
    let redacted = |d: &Arc<RecordFile>| d.str("kind") == Some("redaction") || d.str("outcome") == Some("redacted");
    let mut index_record = |r: &RecordFile, keys: &[&str]| {
        let overlap: Vec<String> = r.strings("targets").into_iter().filter(|t| wanted.contains(t.as_str())).collect();
        if overlap.is_empty() {
            return;
        }
        let prepared: Vec<Text> = keys.iter().filter_map(|k| r.str(k)).map(PreparedSimilarity::new).filter(|t| !t.is_empty()).map(|t| ids.text(t)).collect();
        if prepared.is_empty() {
            return;
        }
        for target in overlap {
            let pool = by_target.entry(target).or_default();
            for item in &prepared {
                pool.insert(item);
            }
        }
    };
    for b in repo.findings.iter().filter(|b| b.withdrawal.is_none() && !b.decisions.iter().any(redacted)) {
        index_record(&b.finding, &["title", "claim"]);
    }
    for g in &repo.graveyard {
        index_record(g, &["title", "summary", "what_was_tried"]);
    }
    for t in repo.tasks.iter().filter(|t| !js::truthy(t.get("retired"))) {
        index_record(t, &["title"]);
    }
    by_target
}

/// The public form of derived leads, with contributor text enveloped. `boundary`: None draws one, also when there is no lead.
pub fn follow_up_views<'a>(ctx: &Ctx, leads: impl IntoIterator<Item = &'a DerivedLead>, boundary: Option<&str>) -> Vec<Value> {
    let boundary = boundary.map_or_else(|| super::envelope::new_boundary(ctx), str::to_owned);
    leads.into_iter().map(|d| {
        let wrap = |text: &str| envelope(ctx, text, &d.id, d.credited.first().copied(), Some(&boundary));
        json!({
            "id": d.id, "source": d.source, "state": d.state, "promoted_to": d.promoted_to, "suggested_kind": d.suggested_kind, "severity_guess": d.severity_guess,
            "targets": d.targets, "credited": d.credited, "created": d.created, "points": 0,
            "title": wrap(&d.title), "question": wrap(&d.question), "why": wrap(&d.why),
        })
    }).collect()
}

/// Lowercase, Unicode-normalised, punctuation to spaces, collapsed.
pub fn normalise_text(s: &str) -> String {
    static SPLIT: LazyLock<regex::Regex> = LazyLock::new(|| regex::Regex::new(r"[^\p{L}\p{N}]+").unwrap());
    let norm = if s.is_ascii() { s.to_ascii_lowercase() } else { s.nfkc().collect::<String>().to_lowercase() };
    SPLIT.replace_all(&norm, " ").trim().to_owned()
}

/// What a stored text and a new one can have in common at most, without its words: hashes of 32 bits.
struct Print {
    norm: u32,
    /// In order. Two words with one hash are there twice.
    words: Box<[u32]>,
}

impl Print {
    fn of(t: &PreparedSimilarity) -> Print {
        let hash = |t: &str| { let mut h = rustc_hash::FxHasher::default(); std::hash::Hash::hash(t, &mut h); (std::hash::Hasher::finish(&h) >> 32) as u32 };
        let mut words: Box<[u32]> = t.tokens.iter().map(|w| hash(w)).collect();
        words.sort_unstable();
        Print { norm: hash(&t.norm), words }
    }
    /// False only when `PreparedSimilarity::matches` is: equal words have equal hashes, so the two share at most as many words as hashes.
    fn may_match(&self, o: &Print, p: &FollowUpPolicy) -> bool {
        if self.norm == o.norm {
            return true;
        }
        let (n, m) = (self.words.len(), o.words.len());
        if (n as f64) < p.min_tokens || (m as f64) < p.min_tokens {
            return false;
        }
        let shared = shared_words(&self.words, &o.words);
        (n + m == 0) || shared as f64 / (n + m - shared) as f64 >= p.similarity
    }
}

/// A new title and question, to compare with every stored one. The stored texts are the same in each request and their words were
/// worked out each time: 2 s for a question (2026-12-28).
pub struct Asked([(PreparedSimilarity, Print); 2]);

impl Asked {
    pub fn new(title: &str, question: &str) -> Asked {
        Asked([title, question].map(|t| { let t = PreparedSimilarity::new(t); let print = Print::of(&t); (t, print) }))
    }
    /// Whether one of the two `matches` a stored text.
    pub fn repeats(&self, stored: &str, p: &FollowUpPolicy) -> bool {
        /// By SHA-256 of the text.
        static KNOWN: LazyLock<parking_lot::RwLock<FxHashMap<[u8; 32], Arc<Print>>>> = LazyLock::new(Default::default);
        const MAX: usize = 200_000;
        let key: [u8; 32] = Sha256::digest(stored).into();
        let known = KNOWN.read().get(&key).cloned();
        let print = known.unwrap_or_else(|| {
            let new = Arc::new(Print::of(&PreparedSimilarity::new(stored)));
            let mut all = KNOWN.write();
            if all.len() >= MAX {
                all.clear();
            }
            all.insert(key, new.clone());
            new
        });
        self.0.iter().any(|(t, own)| own.may_match(&print, p) && t.matches(stored, p))
    }
}

/// Shared words over all words of two texts, as `tokens` gives them; 1 for two texts without any.
pub fn jaccard(a: &[String], b: &[String]) -> f64 {
    if a.is_empty() && b.is_empty() {
        return 1.0;
    }
    let shared = a.iter().filter(|t| b.contains(t)).count();
    shared as f64 / (a.len() + b.len() - shared) as f64
}

/// Pre-normalised & pre-tokenized needle for repeated `similar` comparisons against a large corpus.
#[derive(Clone)]
pub struct PreparedSimilarity {
    norm: String,
    tokens: Vec<String>,
}

impl PreparedSimilarity {
    pub fn new(text: &str) -> Self {
        let norm = normalise_text(text);
        let toks = if norm.is_empty() { vec![] } else { tokens(text) };
        Self { norm, tokens: toks }
    }

    pub fn is_empty(&self) -> bool {
        self.norm.is_empty()
    }

    /// The normalised text.
    pub fn norm(&self) -> &str {
        &self.norm
    }

    /// Its distinct words.
    pub fn tokens(&self) -> &[String] {
        &self.tokens
    }

    /// Mathematically equivalent to `similar(a, b, p)` when both texts are pre-prepared.
    pub fn matches_prepared(&self, other: &PreparedSimilarity, p: &FollowUpPolicy) -> bool {
        if self.norm.is_empty() || other.norm.is_empty() {
            return false;
        }
        if self.norm == other.norm {
            return true;
        }
        if (self.tokens.len() as f64) < p.min_tokens || (other.tokens.len() as f64) < p.min_tokens {
            return false;
        }
        jaccard(&self.tokens, &other.tokens) >= p.similarity
    }

    /// Mathematically equivalent to `similar(other, original, p)` without re-normalising/re-tokenizing `original`.
    pub fn matches(&self, other: &str, p: &FollowUpPolicy) -> bool {
        if self.norm.is_empty() {
            return false;
        }
        let nb = normalise_text(other);
        if nb.is_empty() {
            return false;
        }
        if self.norm == nb {
            return true;
        }
        if (self.tokens.len() as f64) < p.min_tokens {
            return false;
        }
        let tb = tokens(other);
        if (tb.len() as f64) < p.min_tokens {
            return false;
        }
        jaccard(&self.tokens, &tb) >= p.similarity
    }
}

/// Two texts are duplicates when equal after normalisation, or (both long enough) token-Jaccard ≥ the threshold.
pub fn similar(a: &str, b: &str, p: &FollowUpPolicy) -> bool {
    let (na, nb) = (normalise_text(a), normalise_text(b));
    if na.is_empty() || nb.is_empty() {
        return false;
    }
    if na == nb {
        return true;
    }
    let (ta, tb) = (tokens(a), tokens(b));
    if (ta.len() as f64) < p.min_tokens || (tb.len() as f64) < p.min_tokens {
        return false;
    }
    jaccard(&ta, &tb) >= p.similarity
}

/// `follow_up_min` / `follow_up_max` of each task that has one, by task ID.
pub fn follow_up_task_bounds(tasks: &[Arc<RecordFile>]) -> HashMap<&str, (Option<f64>, Option<f64>)> {
    let number = |t: &RecordFile, key: &str| t.get(key).and_then(Json::as_f64);
    tasks.iter().map(|t| (t.id(), (number(t, "follow_up_min"), number(t, "follow_up_max")))).filter(|(_, b)| b.0.is_some() || b.1.is_some()).collect()
}

fn is_exempt_graveyard_follow_up_min_reason(reason: Option<&str>) -> bool {
    matches!(
        reason,
        Some(
            "already-known"
                | "outside-model"
                | "wrong-assumption"
                | "not-reproducible"
                | "blocked-tool"
                | "blocked-knowledge"
                | "time-exhausted"
                | "arithmetic-error"
                | "misread-spec"
                | "blocked-cost"
                | "by-design"
                | "duplicate"
                | "out-of-scope"
        )
    )
}

/// Check one deliverable's front-matter `follow_ups` count against its task's `follow_up_min` / `follow_up_max`. Findings,
/// graveyards (including a `TASK-` subject fallback) and coverage notes answer tasks; prior-work, out-of-model,
/// false-premise, non-reproducible and blocked/discontinued graveyards are exempt from the minimum, while normal
/// `claim-survived` null results continue to require `follow_up_min` (#106082).
pub fn check_follow_up_task_bounds(path: &str, kind: &str, data: &Value, bounds: &HashMap<&str, (Option<f64>, Option<f64>)>) -> Vec<Issue> {
    if !matches!(kind, "finding" | "graveyard" | "coverage") {
        return vec![];
    }
    let text = |key: &str| data.get(key).and_then(Value::as_str);
    let Some(id) = text("task").or_else(|| text("subject").filter(|s| kind == "graveyard" && s.starts_with("TASK-"))) else { return vec![] };
    let Some((min, max)) = bounds.get(id) else { return vec![] };
    let count = data.get("follow_ups").and_then(Value::as_array).map_or(0, Vec::len);
    let mut out = vec![];
    if let Some(max) = max.filter(|max| count as f64 > *max) {
        out.push(err(path, "follow-up.max", format!("follow_ups: task {id} allows at most {} follow-ups (has {count})", js::number_text(max))));
    }
    let exempt = kind == "graveyard" && is_exempt_graveyard_follow_up_min_reason(text("reason_code"));
    if let Some(min) = min.filter(|min| !exempt && *min > 0.0 && (count as f64) < *min) {
        out.push(err(path, "follow-up.min", format!("follow_ups: task {id} requires at least {} follow-ups in front matter (has {count})", js::number_text(min))));
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    /// `Asked` finds what comparing the texts themselves finds, also from the second time on.
    #[test]
    fn asked_repeats_what_the_texts_match() {
        let words = ["counter", "reuse", "signature", "état", "leaf", "index", "hash", "tree", "Tapscript", "limit", "sum", "chain"];
        let mut seed = 7_usize;
        let mut next = |n: usize| { seed = seed.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1); (seed >> 33) % n };
        let mut text = || (0..next(9)).map(|_| words[next(words.len())]).collect::<Vec<_>>().join([" ", "-", ", "][next(3)]);
        let mut found = [0; 2];
        for (similarity, min_tokens) in [(0.6, 3.0), (0.8, 4.0), (0.5, 0.0)] {
            let p = FollowUpPolicy { similarity, min_tokens, ..follow_up_policy(&Policy::default()) };
            for _ in 0..3_000 {
                let (title, question, stored) = (text(), text(), text());
                let exact = [&title, &question].iter().any(|t| PreparedSimilarity::new(t).matches(&stored, &p));
                let asked = Asked::new(&title, &question);
                assert_eq!([asked.repeats(&stored, &p), asked.repeats(&stored, &p)], [exact; 2], "{title} | {question} | {stored}");
                found[usize::from(exact)] += 1;
            }
        }
        assert!(found.iter().all(|n| *n > 200), "{found:?}");
    }

    /// The lookup by rare words finds what a comparison with every earlier item finds.
    #[test]
    fn similarity_pool_agrees_with_comparing_every_item() {
        let mut seed = 7_u64;
        let mut next = |n: u64| {
            seed = seed.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1_442_695_040_888_963_407);
            (seed >> 33) % n
        };
        for similarity in [0.0, 0.5, 0.8, 1.0] {
            let p = FollowUpPolicy { similarity, min_tokens: 3.0, ..follow_up_policy(&Policy::default()) };
            let (mut pool, mut ids, mut all, mut found) = (SimilarityPool::default(), TextIds::default(), Vec::<PreparedSimilarity>::new(), 0);
            for _ in 0..600 {
                // Half are an earlier text with up to three words changed, so that many pairs are near the limit.
                let mut words: Vec<String> = match next(2) {
                    0 if !all.is_empty() => all[next(all.len() as u64) as usize].tokens.clone(),
                    _ => (0..next(14)).map(|_| format!("word{}", next(40))).collect(),
                };
                for _ in 0..next(4) {
                    if !words.is_empty() {
                        let at = next(words.len() as u64) as usize;
                        words[at] = format!("word{}", next(60));
                    }
                }
                let text = PreparedSimilarity::new(&words.join(" "));
                let expected = !text.is_empty()
                    && all.iter().any(|o| text.norm == o.norm || (text.tokens.iter().any(|t| o.tokens.contains(t)) && text.matches_prepared(o, &p)));
                let numbered = ids.text(text.clone());
                assert_eq!(pool.matches(&numbered, &p), expected, "{similarity} {words:?}");
                found += usize::from(expected);
                pool.insert(&numbered);
                all.push(text);
            }
            assert!(found > 20 && found < 600, "{similarity}: {found}");
        }
    }
}
