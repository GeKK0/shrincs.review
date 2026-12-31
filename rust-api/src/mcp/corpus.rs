//! Read-only index over the API's last import of main (`ctx.repo`) for the MCP server (ADR 0029). Built
//! once per imported content and state of the designations, and shared.
//!
//! An entry keeps the record, and reads texts, links,
//! pins and facts from it when a tool asks.
//!
//! The word index is a map in memory. It only says which entries hold a word: it ranks nothing. A word in the title counts 3, anywhere else 1, an exact identifier/symbol query
//! gets a strong case-insensitive boost above tokenized overlap, and equal scores come in the order of the IDs (`search` in tools.rs).
use crate::checker::interned::Id;
use crate::checker::packed_json::Json;
use super::{lists::Lists, related_records::{RelatedIndex, RelatedView, Retired}};
use crate::checker::loader::read_content;
use crate::{
    packed::{Packed, unpack},
    autoreview::{DesignationRow, public_designation},
    checker::{
        derive::{FindingOutcome, NodeAssessment, derive_all, derive_finding, derive_graveyard},
        finding_web::{FindingWebIndex, QuestionTasks},
        follow_ups::{DerivedLead, FollowUpLeads, FollowUpPolicy, follow_up_leads, normalise_text},
        knowledge_web::{BuildAtlasOptions, KnowledgeAtlas, build_knowledge_atlas},
        model::{RecordFile, RepoContent}, policy::Policy, text::{ascii_runs, has_word, tokens},
    },
    context::Ctx, js, latch::OneMaker, task_catalog::Loose, tasks::{LIVE_LEASE_SQL, MERGED_LEASE_SQL, SlotCounts, derive_ctx, live_state, memoized_reads}, window::task_window, util::{Object, Res, numbers, strings},
};
use indexmap::IndexMap;
use parking_lot::Mutex;
use rayon::prelude::*;
use rustc_hash::{FxBuildHasher, FxHashMap, FxHasher};
use serde_json::{Value, json};
use std::{
    cell::Cell,
    collections::{HashMap, HashSet},
    hash::{DefaultHasher, Hash, Hasher},
    path::Path,
    sync::{Arc, OnceLock, Weak},
    time::{Duration, Instant},
};

/// Kinds the MCP tools filter on. `node` covers the curated graph (SPC, CON, COD, IMP, QST, EXP, PRF, TVS, ADP).
pub const ENTRY_KINDS: [&str; 10] = ["finding", "review", "decision", "lead", "follow-up", "graveyard", "coverage", "task", "node", "pin"];

/// The text fields of a record, in order. "body" is the record's body, the others are front matter.
type Fields = &'static [&'static str];

#[derive(Clone)]
pub struct Entry {
    pub id: Id,
    /// One of ENTRY_KINDS.
    pub kind: &'static str,
    /// Record `type` (spec-section, concept, ...) or the kind for derived entries.
    pub typ: Id,
    pub baseline: Option<Id>,
    /// Derived state (finding outcome, lead state, follow-up state, task state at import, review verdict).
    pub state: Option<Id>,
    pub severity: Option<Id>,
    pub created: Id,
    pub updated: Id,
    pub authors: Box<[i64]>,
    pub targets: Box<[Id]>,
    /// Maintainer-gated text (baseline pins, maintainer-scoped tasks): returned as is.
    pub trusted: bool,
    record: Arc<RecordFile>,
    fields: Fields,
    facts: Facts,
}

/// Where the structured, non-prose fields of an entry come from (`facts`), which are safe to return as is.
#[derive(Clone)]
enum Facts {
    /// The place in `repo.findings`.
    Finding(usize),
    /// The place in the list. Its texts are the texts of the entry.
    FollowUp(Arc<FollowUpLeads>, u32),
    Record,
    Given(Box<Object>),
}

fn objects(v: Option<&Json>) -> impl Iterator<Item = &Json> {
    v.and_then(Json::as_array).into_iter().flatten().filter(|x| x.is_object() || x.is_array())
}

impl Entry {
    /// From the whole form, as the tests of views.ts pass one.
    pub fn from_json(v: &Value) -> Entry {
        let text = |k: &str| v.get(k).and_then(Value::as_str).map(Id::new);
        let id = |k: &str| text(k).unwrap_or_else(|| Id::new(""));
        let mut data = v.get("text").and_then(Value::as_object).cloned().unwrap_or_default();
        let body = data.shift_remove("body").and_then(|b| b.as_str().map(str::to_owned)).unwrap_or_default();
        data.extend(["links", "pins"].into_iter().filter_map(|k| Some((k.to_owned(), v.get(k)?.clone()))));
        Entry {
            id: id("id"), kind: ENTRY_KINDS.into_iter().find(|k| v["kind"] == **k).unwrap_or("node"), typ: id("type"),
            baseline: text("baseline"), state: text("state"), severity: text("severity"), created: id("created"), updated: id("updated"),
            authors: numbers(v.get("authors")).into(), targets: strings(v.get("targets")).iter().map(|t| Id::new(t)).collect(), trusted: v["trusted"] == true,
            record: Arc::new(RecordFile { path: v.get("path").and_then(Value::as_str).unwrap_or("").to_owned(), data: data.into(), body: body.into() }),
            fields: &["title", "summary", "claim", "narrower_claim", "reason", "hypothesis", "question", "why", "scope", "deliverable", "role", "body"],
            facts: Facts::Given(Box::new(v.get("facts").and_then(Value::as_object).cloned().unwrap_or_default())),
        }
    }

    /// One text field; "" when the record has none.
    pub fn text(&self, field: &str) -> &str {
        if let Facts::FollowUp(all, i) = &self.facts {
            let f = &all.0[*i as usize];
            return match field { "title" => &f.title, "question" => &f.question, "why" => &f.why, _ => "" };
        }
        if field == "body" { &self.record.body } else { self.record.str(field).unwrap_or("") }
    }
    /// The file of the record.
    pub fn path(&self) -> Option<&str> {
        match &self.facts { Facts::FollowUp(all, i) => Some(&all.0[*i as usize].source_path), _ => Some(self.record.path.as_str()).filter(|p| !p.is_empty()) }
    }
    /// Contributor-written text by field name; never returned raw (envelopes, views.rs).
    pub fn texts(&self) -> impl Iterator<Item = (&'static str, &str)> {
        self.fields.iter().map(|f| (*f, self.text(f)))
    }
    pub fn title(&self) -> &str {
        self.text("title")
    }
    pub fn links(&self) -> impl Iterator<Item = &Json> {
        objects(self.record.get("links").filter(|_| self.kind != "pin"))
    }
    pub fn pins(&self) -> impl Iterator<Item = &Json> {
        objects(self.record.get("pins").filter(|_| self.kind != "pin"))
    }
    /// A field of the front matter.
    pub fn raw(&self, key: &str) -> Option<&Json> {
        self.record.get(key)
    }
    /// The pinned paths of a baseline pin.
    pub fn pinned_paths(&self) -> impl Iterator<Item = &'static str> {
        self.record.get("paths").and_then(Json::as_object).into_iter().flat_map(|p| p.keys())
    }
    /// `facts.lane` of a baseline pin.
    pub fn lane(&self) -> Option<&str> {
        (self.kind == "pin").then(|| self.record.str("lane").unwrap_or("spec"))
    }
    /// `facts.subject`, when it is a text.
    pub fn subject(&self) -> Option<&str> {
        match &self.facts {
            Facts::Given(facts) => facts.get("subject")?.as_str(),
            _ if matches!(self.kind, "review" | "decision" | "graveyard") => self.record.str("subject"),
            _ => None,
        }
    }
    /// `facts.derived`: a null result that no record names, made from a decided finding.
    pub fn is_derived(&self) -> bool {
        matches!(&self.facts, Facts::Given(facts) if facts.get("derived") == Some(&Value::Bool(true)))
    }
    /// Whether a link points at the ID.
    pub fn links_to(&self, id: &str) -> bool {
        self.links().any(|l| target_of(l) == id)
    }
}

pub fn target_of(link: &Json) -> &str {
    link.get("target").and_then(Json::as_str).unwrap_or("")
}
pub fn pin_of(pin: &Json) -> &str {
    pin.get("pin").and_then(Json::as_str).unwrap_or("")
}

/// `baseline/R<n>/spec-versions.json`, by baseline.
type SpecVersions = HashMap<String, Value>;

/// What an import decides. Kept with the content.
struct StaticCorpus {
    entries: Vec<Entry>,
    index: FxHashMap<Id, u32>,
    /// The entries in the order of their lowercase IDs, for exact-ID lookup in any case. IDs that differ only by case follow each other.
    by_lower: Vec<u32>,
    /// target/link-target ID -> entries pointing at it (links, targets, subject).
    incoming: IndexMap<Id, Vec<u32>, FxBuildHasher>,
    follow_ups: Option<Arc<FollowUpLeads>>,
    /// `points.follow_up_credit` when the content was read.
    asker_credit: Value,
    baselines: Vec<String>,
    spec_versions: SpecVersions,
    last_updated: String,
    words: OnceLock<WordIndex>,
    duplicates: OnceLock<DupIndex>,
    related: OnceLock<RelatedIndex>,
    /// Who makes the two above, and what `Corpus::derived_related` holds.
    maker: OneMaker,
}

impl StaticCorpus {
    /// The entries with this ID in any case, by place.
    fn lowercase(&self, id: &str) -> &[u32] {
        let of = |i: u32| self.entries[i as usize].id.to_lowercase();
        let from = self.by_lower.partition_point(|&i| *of(i) < *id);
        &self.by_lower[from..][..self.by_lower[from..].iter().take_while(|&&i| of(i) == id).count()]
    }
}

pub struct Corpus {
    base: Arc<StaticCorpus>,
    /// States and severities now, by place in the static entries.
    live: Vec<(Option<Id>, Option<Id>)>,
    /// Null results derived from decided findings; their places follow the static entries.
    derived: Vec<Entry>,
    derived_index: HashMap<String, u32>,
    derived_lower_index: HashMap<String, u32>,
    derived_incoming: IndexMap<String, Vec<u32>>,
    derived_words: OnceLock<WordIndex>,
    pub outcomes: IndexMap<String, FindingOutcome>,
    follow_up_tasks: HashMap<String, (String, String)>,
    live_task_states: Arc<HashMap<String, String>>,
    node_statuses: Arc<Object>,
    assessments: Arc<HashMap<String, NodeAssessment>>,
    designations: HashMap<String, DesignationRow>,
    repo: Option<Arc<RepoContent>>,
    pub atlas: Arc<KnowledgeAtlas>,
    finding_web: Arc<OnceLock<Arc<FindingWebIndex>>>,
    atlas_built_at_ms: i64,
    /// `outcomes` changed after `atlas` was made: it is made again once `ATLAS_REBUILD_DEBOUNCE_MS` have passed.
    atlas_stale: bool,
    pub baseline_current: String,
    pub built_at: String,
    /// The same indexes of `derived`, and what the retired tasks count for in the static one.
    derived_duplicates: OnceLock<DupIndex>,
    derived_related: OnceLock<(RelatedIndex, Retired)>,
}

/// An entry with its state and severity now.
#[derive(Clone, Copy)]
pub struct Live<'a> {
    pub entry: &'a Entry,
    pub state: Option<&'a str>,
    pub severity: Option<&'a str>,
}

impl std::ops::Deref for Live<'_> {
    type Target = Entry;
    fn deref(&self) -> &Entry {
        self.entry
    }
}

impl Corpus {
    fn at(&self, i: u32) -> Live<'_> {
        match self.base.entries.get(i as usize) {
            Some(entry) => Live { entry, state: self.live[i as usize].0.map(Id::as_str), severity: self.live[i as usize].1.map(Id::as_str) },
            None => {
                let entry = &self.derived[i as usize - self.base.entries.len()];
                Live { entry, state: entry.state.map(Id::as_str), severity: entry.severity.map(Id::as_str) }
            }
        }
    }
    fn place(&self, id: &str) -> Option<u32> {
        self.base.index.get(id).or_else(|| self.derived_index.get(id)).copied()
    }
    pub fn get(&self, id: &str) -> Option<Live<'_>> {
        self.place(id).map(|i| self.at(i))
    }
    /// O(1) case-insensitive exact-ID lookup across static and derived entries.
    pub fn get_case_insensitive(&self, id: &str) -> Option<Live<'_>> {
        if let Some(e) = self.get(id) {
            return Some(e);
        }
        let lower = id.to_lowercase();
        self.base.lowercase(&lower).first().or_else(|| self.derived_lower_index.get(&lower)).copied().map(|i| self.at(i))
    }
    /// Lazily-built inverted index for `finding_web`, shared across requests and incremental patches that reuse `atlas`.
    pub fn finding_web_index(&self) -> Arc<FindingWebIndex> {
        self.finding_web.get_or_init(|| Arc::new(FindingWebIndex::build(&self.atlas))).clone()
    }
    /// Whether a postponed rebuild of the atlas is due.
    fn atlas_due(&self, now_ms: i64) -> bool {
        self.atlas_stale && debounce_over(self.atlas_built_at_ms, now_ms)
    }
    /// Identity pointer of the underlying `KnowledgeAtlas` (useful for verifying atlas reuse across incremental patches).
    pub fn atlas_ptr(&self) -> *const KnowledgeAtlas {
        Arc::as_ptr(&self.atlas)
    }
    pub fn has(&self, id: &str) -> bool {
        self.place(id).is_some()
    }
    pub fn len(&self) -> usize {
        self.base.entries.len() + self.derived.len()
    }
    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }
    pub fn entries(&self) -> impl Iterator<Item = Live<'_>> {
        (0..self.len() as u32).map(|i| self.at(i))
    }
    /// The entries that point at an ID.
    pub fn related(&self, id: &str) -> impl Iterator<Item = Live<'_>> {
        self.base.incoming.get(id).into_iter().chain(self.derived_incoming.get(id)).flatten().map(|i| self.at(*i))
    }
    pub fn follow_ups(&self) -> &[DerivedLead] {
        self.base.follow_ups.as_deref().map_or(&[], |f| &f.0)
    }
    pub fn baselines(&self) -> &[String] {
        &self.base.baselines
    }
    pub fn spec_versions(&self, baseline: &str) -> Option<&Value> {
        self.base.spec_versions.get(baseline)
    }
    pub fn last_updated(&self) -> &str {
        &self.base.last_updated
    }

    /// Extra structured, non-prose fields safe to return as is (enums, IDs, numbers).
    pub fn facts(&self, e: &Entry) -> Res<Object> {
        let mut out = Object::new();
        let mut put = |k: &str, v: Value| drop(out.insert(k.to_owned(), v));
        // `undefined` writes no key; `x ?? null` writes null.
        let raw = |k: &str| e.record.get(k).map(Json::to_value);
        let or_null = |k: &str| raw(k).unwrap_or(Value::Null);
        let lease = || e.record.str("lease").filter(|l| !l.is_empty()).map_or(Value::Null, Value::from);
        let given = |put: &mut dyn FnMut(&str, Value), keys: &[(&str, &str)]| keys.iter().for_each(|(name, k)| if let Some(v) = raw(k) { put(name, v) });
        match (&e.facts, e.kind) {
            (Facts::Given(facts), _) => return Ok((**facts).clone()),
            (Facts::Finding(i), _) => {
                let b = &self.repo.as_ref().expect("a finding has content").findings[*i];
                let o = self.outcomes.get(&*e.id);
                let claimed = e.record.str("claimed_severity");
                given(&mut put, &[("finding_type", "finding_type"), ("claimed_severity", "claimed_severity")]);
                put("verified_severity", json!(o.and_then(|o| o.verified_severity.as_ref())));
                given(&mut put, &[("task", "task")]);
                put("lease", lease());
                put("review_round", o.map_or(1, |o| o.review_round).into());
                put("reviews", b.reviews.iter().map(|r| or_null_of(r, "id")).collect());
                put("decisions", b.decisions.iter().map(|r| or_null_of(r, "id")).collect());
                put("evidence", json!(b.evidence));
                put("withdrawn", b.withdrawal.is_some().into());
                put("duplicate_of", json!(o.and_then(|o| o.duplicate_of.as_ref())));
                put("designation", self.designation(&e.id, claimed)?);
            }
            (Facts::FollowUp(all, i), _) => {
                let f = &all.0[*i as usize];
                put("source", f.source.as_str().into());
                put("suggested_kind", f.suggested_kind.as_str().into());
                put("promoted_to", json!(f.promoted_to));
                put("points", 0.into());
                put("task", self.follow_up_tasks.get(f.id.as_str()).map_or(Value::Null, |(id, state)| json!({ "id": id, "state": state })));
                put("asker_credit_centipoints", self.base.asker_credit.clone());
            }
            (_, "review") => {
                given(&mut put, &[("subject", "subject"), ("verdict", "verdict"), ("reproduction", "reproduction"), ("review_round", "review_round")]);
                put("duplicate_of", or_null("duplicate_of"));
            }
            (_, "decision") => given(&mut put, &[("subject", "subject"), ("decision_kind", "kind"), ("outcome", "outcome")]),
            (_, "lead") => {
                given(&mut put, &[("suggested_kind", "suggested_kind")]);
                for k in ["resulting_tasks", "resulting_findings", "from_follow_ups"] {
                    put(k, json!(e.record.strings(k)));
                }
            }
            (_, "graveyard") => {
                given(&mut put, &[("graveyard_kind", "kind"), ("reason_code", "reason_code"), ("subject", "subject")]);
                put("task", e.record.str("task").filter(|t| !t.is_empty()).map_or(Value::Null, Value::from));
                put("lease", lease());
            }
            (_, "coverage") => {
                given(&mut put, &[("task", "task"), ("lease", "lease")]);
                put("findings", json!(e.record.strings("findings")));
            }
            (_, "task") => {
                given(&mut put, &[
                    ("task_kind", "kind"), ("min_tier", "min_tier"), ("skill_track", "skill_track"), ("slots", "slots"), ("priority", "priority"), ("source", "source"),
                    ("points_basis", "points_basis"),
                ]);
                put("parent", or_null("parent"));
            }
            (_, "pin") => {
                given(&mut put, &[("key", "key")]);
                put("lane", e.lane().into());
                given(&mut put, &[("repo", "repo")]);
                put("branch", or_null("branch"));
                given(&mut put, &[("commit", "commit"), ("object_format", "object_format")]);
                put("first_party", (raw("first_party") == Some(Value::Bool(true))).into());
                put("upstream_pr", or_null("upstream_pr"));
                put("upstream_state", or_null("upstream_state"));
                given(&mut put, &[("license", "license"), ("family", "family")]);
                put("tier", or_null("tier"));
                put("paths", e.pinned_paths().collect());
                put("unverified", raw("unverified").filter(|v| !v.is_null()).unwrap_or_else(|| json!([])));
            }
            _ => put("designation", self.designation(&e.id, None)?),
        }
        Ok(out)
    }

    /// `facts.withdrawn` of a finding.
    pub fn is_withdrawn(&self, e: &Entry) -> bool {
        matches!(e.facts, Facts::Finding(i) if self.repo.as_ref().is_some_and(|r| r.findings[i].withdrawal.is_some()))
    }

    fn designation(&self, id: &str, claimed_severity: Option<&str>) -> Res<Value> {
        self.designations.get(id).map_or(Ok(Value::Null), |r| public_designation(r, claimed_severity, false))
    }

    // ---- search ---------------------------------------------------------------------------------------------------

    /// What the first search would build, while the others wait for the corpus anyway.
    fn warm(&self) {
        self.base.words.get_or_init(|| WordIndex::build(&self.base.entries));
        if !self.derived.is_empty() {
            self.derived_words.get_or_init(|| WordIndex::build(&self.derived));
        }
    }

    /// `score` for every entry that scores above zero: `EXACT_ID_SCORE` for the entry with the ID `raw`; for single
    /// record-ID queries, exact-ID plus full-identifier matching without splitting prefixes; otherwise, IDF-weighted
    /// title/body scoring across up to 16 query terms with stopword-aware minimum-term matching and a strong exact
    /// case-insensitive boost when `raw` is an identifier/symbol query (see `identifier_query`).
    pub fn scores(&self, words: &[String], raw: &str) -> Vec<(u32, Live<'_>)> {
        if let Some(id_q) = record_id_query(raw) {
            let mut score = vec![0u32; self.len()];
            score.par_iter_mut().enumerate().for_each(|(i, s)| *s = self.at(i as u32).entry.identifier_boost(id_q));
            for candidate in [id_q, raw] {
                if candidate.is_empty() {
                    continue;
                }
                let lower = candidate.to_lowercase();
                for &i in self.base.lowercase(&lower) {
                    score[i as usize] = EXACT_ID_SCORE;
                }
                if let Some(&i) = self.derived_lower_index.get(&lower) {
                    score[i as usize] = EXACT_ID_SCORE;
                }
            }
            return score.into_iter().enumerate().filter(|(_, s)| *s > 0).map(|(i, s)| (s, self.at(i as u32))).collect();
        }

        let mut query_terms: Vec<&str> = Vec::with_capacity(words.len().min(MAX_QUERY_TOKENS));
        for w in words.iter().take(MAX_QUERY_TOKENS) {
            if !w.is_empty() && !query_terms.contains(&w.as_str()) {
                query_terms.push(w.as_str());
            }
        }
        let has_informative = query_terms.iter().any(|w| !is_search_stopword(w));
        let informative_terms = query_terms.iter().filter(|w| !has_informative || !is_search_stopword(w)).count();
        let corpus_n = self.len().max(1) as f64;
        let base = || self.base.words.get_or_init(|| WordIndex::build(&self.base.entries));
        let derived = || self.derived_words.get_or_init(|| WordIndex::build(&self.derived));
        let base_len = self.base.entries.len();
        let mut score = vec![0u32; self.len()];
        let mut matched = vec![0u8; self.len()];
        let mut exact_or_ident = vec![false; self.len()];

        for &w in &query_terms {
            let informative = !has_informative || !is_search_stopword(w);
            if is_ascii_alnum(w) || !w.is_ascii() {
                let b_post = base().get(w);
                let d_post = (!self.derived.is_empty()).then(|| derived().get(w)).flatten();
                let df = b_post.as_ref().map_or(0, |(_, any)| any.len()) + d_post.as_ref().map_or(0, |(_, any)| any.len());
                if df == 0 {
                    continue;
                }
                let (body_w, title_w) = idf_weights(corpus_n, df, informative);
                if let Some((title, any)) = &b_post {
                    add_postings_weighted(&mut score, &mut matched, 0, title, any, body_w, title_w, informative);
                }
                if let Some((title, any)) = &d_post {
                    add_postings_weighted(&mut score, &mut matched, base_len, title, any, body_w, title_w, informative);
                }
                continue;
            }
            let mut parts: Vec<&[u8]> = Vec::new();
            ascii_runs(w, |r| parts.push(r));
            if parts.is_empty() {
                continue;
            }
            let mut hits: Vec<(usize, bool)> = Vec::new();
            collect_compound(w, &parts, base(), &self.base.entries, 0, &mut hits);
            if !self.derived.is_empty() {
                collect_compound(w, &parts, derived(), &self.derived, base_len, &mut hits);
            }
            if hits.is_empty() {
                continue;
            }
            let (body_w, title_w) = idf_weights(corpus_n, hits.len(), informative);
            for (idx, in_title) in hits {
                score[idx] = score[idx].saturating_add(if in_title { title_w } else { body_w });
                if informative {
                    matched[idx] = matched[idx].saturating_add(1);
                }
            }
        }
        for (s, &m) in score.iter_mut().zip(&matched) {
            if m > 1 {
                *s = s.saturating_add(u32::from(m) * 2);
            }
        }
        if let Some(ident) = identifier_query(raw) {
            let boosts: Vec<u32> = (0..self.len()).into_par_iter().map(|i| self.at(i as u32).entry.identifier_boost(ident)).collect();
            for (i, boost) in boosts.into_iter().enumerate() {
                if boost > 0 {
                    score[i] = score[i].saturating_add(boost);
                    exact_or_ident[i] = true;
                }
            }
        }
        if !raw.is_empty() {
            let raw_lower = raw.to_lowercase();
            for &i in self.base.lowercase(&raw_lower) {
                score[i as usize] = EXACT_ID_SCORE;
                exact_or_ident[i as usize] = true;
            }
            if let Some(&i) = self.derived_lower_index.get(&raw_lower) {
                score[i as usize] = EXACT_ID_SCORE;
                exact_or_ident[i as usize] = true;
            }
        }
        if informative_terms >= 2 {
            let min_terms = ((informative_terms as f64 * 0.6).ceil() as u8).clamp(2, informative_terms as u8);
            let strict: Vec<(u32, Live<'_>)> = score
                .iter()
                .enumerate()
                .filter(|&(i, &s)| s > 0 && (matched[i] >= min_terms || exact_or_ident[i]))
                .map(|(i, &s)| (s, self.at(i as u32)))
                .collect();
            if !strict.is_empty() {
                return strict;
            }
            for threshold in (1..min_terms).rev() {
                let mut fallback: Vec<(u32, Live<'_>)> = score
                    .iter()
                    .enumerate()
                    .filter(|&(i, &s)| s > 0 && matched[i] >= threshold)
                    .map(|(i, &s)| (s, self.at(i as u32)))
                    .collect();
                if !fallback.is_empty() {
                    if threshold == 1 && fallback.len() > FALLBACK_SINGLE_TERM_CAP {
                        fallback.sort_by(|a, b| b.0.cmp(&a.0).then_with(|| crate::checker::text::locale_cmp(&a.1.id, &b.1.id)));
                        fallback.truncate(FALLBACK_SINGLE_TERM_CAP);
                    }
                    return fallback;
                }
            }
        }
        score.into_iter().enumerate().filter(|(_, s)| *s > 0).map(|(i, s)| (s, self.at(i as u32))).collect()
    }

    /// `duplicate_check`: every compared entry that shares a word of three characters or the whole text with one of the drafts,
    /// with its highest similarity and whether it is a duplicate.
    pub fn similar(&self, drafts: &[Prepared], p: &FollowUpPolicy) -> Vec<(Live<'_>, f64, bool)> {
        let index = self.base.duplicates.get_or_init(|| DupIndex::build(&self.base.entries));
        let derived = self.derived_duplicates.get_or_init(|| DupIndex::build(&self.derived));
        let mut out = index.similar(drafts, p);
        out.extend(derived.similar(drafts, p).into_iter().map(|(i, best, dup)| (i + self.base.entries.len() as u32, best, dup)));
        out.into_iter().map(|(i, best, dup)| (self.at(i), best, dup)).filter(|(e, ..)| !(e.kind == "task" && e.state == Some("retired"))).collect()
    }

    /// Makes what `similar` and `related_index` keep. Called before them, so that the others wait for it outside.
    pub fn index_duplicates(&self, ctx: &Ctx) -> Res {
        let kept = || (self.base.duplicates.get().is_some() && self.base.related.get().is_some() && self.derived_duplicates.get().is_some() && self.derived_related.get().is_some()).then_some(());
        self.base.maker.get(ctx, "duplicates", kept, || { self.related_index(); Ok(()) })
    }

    /// What `rank_related_records` reads (related_records.rs): the static entries and the derived ones.
    pub(super) fn related_index(&self) -> RelatedView<'_> {
        let words = self.base.duplicates.get_or_init(|| DupIndex::build(&self.base.entries));
        let related = self.base.related.get_or_init(|| RelatedIndex::build(&self.base.entries));
        let derived_words = self.derived_duplicates.get_or_init(|| DupIndex::build(&self.derived));
        let (derived, retired) = self.derived_related.get_or_init(|| {
            let gone = self.base.entries.iter().enumerate().filter(|(i, e)| e.kind == "task" && self.live[*i].0.as_deref() == Some("retired"));
            (RelatedIndex::build(&self.derived), Retired::of(gone.map(|(i, e)| (i as u32, e))))
        });
        RelatedView { segments: [(words, related, 0), (derived_words, derived, self.base.entries.len() as u32)], retired }
    }
    pub(super) fn entry_at(&self, i: u32) -> Live<'_> {
        self.at(i)
    }

    /// target/link-target ID and the IDs of the entries pointing at it.
    pub fn incoming(&self) -> impl Iterator<Item = (&str, Vec<&str>)> {
        let new = self.derived_incoming.keys().filter(|id| !self.base.incoming.contains_key(id.as_str()));
        self.base.incoming.keys().map(|id| id.as_str()).chain(new.map(String::as_str)).map(|id| (id, self.related(id).map(|e| e.entry.id.as_str()).collect()))
    }
}

fn or_null_of(r: &RecordFile, key: &str) -> Value {
    r.get(key).map_or(Value::Null, Json::to_value)
}

// ---- building -----------------------------------------------------------------------------------------------------

/// Lightweight O(1) stamp of designations state without full-row materialization, sorting, or SHA-256 hashing (ADR 0035).
#[derive(Clone, PartialEq, Eq, Debug)]
pub(crate) struct DesignationVersion {
    audit_seq: i64,
    count: i64,
    latest: String,
    checksum: i64,
}

pub(crate) fn designation_version(ctx: &Ctx) -> Res<DesignationVersion> {
    // Four O(log N) covering-index rightmost seeks on `audit_op_seq`.
    let audit_seq = ctx.db.get::<i64>(
        "SELECT MAX(s) FROM (
            SELECT COALESCE(MAX(seq), 0) AS s FROM audit WHERE op = 'auto-review.designate'
            UNION ALL SELECT COALESCE(MAX(seq), 0) FROM audit WHERE op = 'auto-review.confirm'
            UNION ALL SELECT COALESCE(MAX(seq), 0) FROM audit WHERE op = 'auto-review.prover-verified'
            UNION ALL SELECT COALESCE(MAX(seq), 0) FROM audit WHERE op = 'auto-review.clear'
        )",
        [],
    )?.unwrap_or(0);
    // Single SQLite-side aggregate (no ORDER BY, no per-row Rust allocations, no SHA-256) so direct SQL writes
    // outside audit (e.g. replay/unit tests) are still detected deterministically.
    let (count, latest, checksum) = ctx.db.get::<(i64, String, i64)>(
        "SELECT COUNT(*),
            COALESCE(MAX(COALESCE(confirmed_at, prover_verified_at, at)), ''),
            COALESCE(SUM(
                LENGTH(object) * 31
                + LENGTH(verdict) * 7
                + COALESCE(UNICODE(verdict), 0) * 13
                + COALESCE(UNICODE(SUBSTR(verdict, 2, 1)), 0) * 17
                + COALESCE(UNICODE(effect), 0) * 5
                + COALESCE(UNICODE(severity), 0) * 3
                + COALESCE(LENGTH(confirmed_at), 0) * 19
                + COALESCE(LENGTH(prover_verified_at), 0) * 23
            ), 0)
         FROM designations",
        [],
    )?.unwrap_or((0, String::new(), 0));
    Ok(DesignationVersion { audit_seq, count, latest, checksum })
}

/// Maximum number of changed finding designations patched incrementally before falling back to a full rebuild.
const MAX_INCREMENTAL_PATCH: usize = 32;
/// Minimum corpus size above which `build_knowledge_atlas` rebuilds are debounced across single auto-review completions.
/// Smaller corpora (such as unit and replay fixtures) rebuild the atlas immediately when a finding outcome changes.
const ATLAS_DEBOUNCE_MIN_ENTRIES: usize = 500;
/// Debounce window (ms) for coalescing `build_knowledge_atlas` rebuilds during rapid auto-review completions.
const ATLAS_REBUILD_DEBOUNCE_MS: i64 = 30_000;

/// Whether the debounce window has passed, or the clock went back.
fn debounce_over(built_at_ms: i64, now_ms: i64) -> bool {
    !(0..ATLAS_REBUILD_DEBOUNCE_MS).contains(&now_ms.saturating_sub(built_at_ms))
}

/// The last corpus, with the content and designations it was built from. Requests at the same time share one build.
#[derive(Default)]
struct Cache {
    last: Mutex<Option<(Arc<RepoContent>, DesignationVersion, Arc<Corpus>)>>,
    maker: OneMaker,
}

/// Return the lazily-built `FindingWebIndex` if `atlas` belongs to the currently cached `Corpus`.
pub(crate) fn cached_finding_web_index(ctx: &Ctx, atlas: &KnowledgeAtlas) -> Option<Arc<FindingWebIndex>> {
    let cache = ctx.app.state.peek::<Cache>()?;
    let c = cache.last.lock().as_ref().filter(|(_, _, c)| std::ptr::eq(Arc::as_ptr(&c.atlas), atlas as *const KnowledgeAtlas)).map(|(_, _, c)| c.clone())?;
    Some(c.finding_web_index())
}

/// Drop any cached `Corpus` whose `RepoContent` no longer matches `app.content`, strictly outside both locks.
pub(crate) fn drop_stale_corpus(app: &crate::context::App) {
    let Some(cache) = app.state.peek::<Cache>() else { return };
    let current_ptr = app.content.read().repo.as_ref().map(Arc::as_ptr);
    let stale = {
        let mut guard = cache.last.lock();
        let is_stale = guard.as_ref().is_some_and(|(r, _, _)| current_ptr != Some(Arc::as_ptr(r)));
        if is_stale { guard.take() } else { None }
    };
    drop(stale);
}

/// The corpus of the content in force: the one kept, or one made now. A build or a patch takes its turn among the heavy jobs
/// (`App::heavy_turn`): a full build adds GB, and one beside a content sync took the API near its memory limit (2026-12-23).
/// Requests never wait for the turn.
pub fn corpus(ctx: &Ctx) -> Res<Arc<Corpus>> {
    corpus_in(ctx, false, None)
}

/// How long the corpus made after an import waits for the corpus and content before it to be freed. Requests that started before
/// the import keep them for a few seconds; a build that started meanwhile ran with both contents in memory and took the API past its
/// limit (2026-12-26: from 22.4 GB, with 18-19 GB once they were freed). After this, it is made anyway, as before.
const BEFORE_FREED_WAIT: Duration = Duration::from_secs(60);

/// How the corpus made after an import waited for the one before it to be freed, for the import's log line.
#[derive(Clone, Copy, Debug)]
pub struct Refreshed {
    pub waited_ms: u64,
    pub before_freed: bool,
}

/// The corpus and content an import replaced, which the new corpus waits for to be gone (`BEFORE_FREED_WAIT`).
struct Before {
    repo: Weak<RepoContent>,
    corpus: Weak<Corpus>,
    waited: Cell<Option<Refreshed>>,
}
impl Before {
    fn wait_freed(&self) {
        let started = Instant::now();
        loop {
            let freed = self.repo.strong_count() == 0 && self.corpus.strong_count() == 0;
            if freed || started.elapsed() >= BEFORE_FREED_WAIT {
                self.waited.set(Some(Refreshed { waited_ms: started.elapsed().as_millis() as u64, before_freed: freed }));
                return;
            }
            std::thread::sleep(Duration::from_millis(100));
        }
    }
}

/// After an import that put new content in force, with the import's turn: the corpus requests used meanwhile was the one of the
/// content before (`corpus` serves it while the turn is taken). It is made anew for the new content now, once, beside no other
/// heavy job. Nothing when no request has used a corpus.
///
/// The old corpus, and the old content it keeps, are dropped before the new one is made: made beside them, the new one was the
/// import's peak (+3.6 GB on 23.2 GB, 2026-12-23). Requests meanwhile find none and wait for this one (`OneMaker`). Dropped here, they
/// can still be held by requests that started before: the new one is made once they are gone (`BEFORE_FREED_WAIT`).
pub(crate) fn refresh_after_import(ctx: &Ctx) -> Res<Option<Refreshed>> {
    let Some(cache) = ctx.app.state.peek::<Cache>() else { return Ok(None) };
    let current = ctx.repo.as_ref().map(Arc::as_ptr);
    let old = {
        let mut kept = cache.last.lock();
        if kept.as_ref().is_some_and(|(r, _, _)| current != Some(Arc::as_ptr(r))) { kept.take() } else { None }
    };
    let Some(old) = old else { return Ok(None) };
    let before = Before { repo: Arc::downgrade(&old.0), corpus: Arc::downgrade(&old.2), waited: Cell::new(None) };
    drop(old);
    let _job = ctx.app.heavy_job("mcp-corpus");
    corpus_in(ctx, true, Some(&before))?;
    Ok(before.waited.get())
}

fn corpus_in(ctx: &Ctx, have_turn: bool, before: Option<&Before>) -> Res<Arc<Corpus>> {
    let Some(repo) = &ctx.repo else { return build(ctx, None).map(Arc::new) };
    let version = designation_version(ctx)?;
    let cache = ctx.app.state.get(Cache::default);
    // A postponed atlas is due even when no other designation follows the one that left it behind.
    let last = || cache.last.lock().as_ref().filter(|(r, v, c)| Arc::ptr_eq(r, repo) && *v == version && !c.atlas_due(ctx.now())).map(|k| k.2.clone());
    if let Some(c) = last() {
        return Ok(c);
    }
    let turn = if have_turn { None } else { ctx.app.try_heavy_turn("mcp-corpus") };
    if turn.is_none() && !have_turn {
        // Another heavy job has the turn. The corpus kept serves as it is meanwhile: designations that changed since, or the content an
        // import put in force (which makes it anew at its end), show once the turn is free. A request that waited for the turn instead
        // ran out of time, and each such request then made a corpus of its own: fifteen at once after a restart (2026-12-23).
        let kept = cache.last.lock().as_ref().map(|(_, _, c)| c.clone());
        if let Some(kept) = kept {
            return Ok(kept);
        }
    }
    // Without the turn and without any corpus (the first after a start), it is made beside the other job: one for all requests, as
    // `OneMaker` shares it, and recorded as such.
    let beside = turn.is_none() && !have_turn;
    let _turn = turn;
    cache.maker.get_once(ctx, "corpus", last, || {
        // Inside the maker: requests meanwhile wait for this one rather than make their own.
        if let Some(before) = before {
            before.wait_freed();
        }
        let _beside = beside.then(|| ctx.app.heavy_job("mcp-corpus-beside"));
        let prev = cache.last.lock().as_ref().filter(|(r, _, _)| Arc::ptr_eq(r, repo)).map(|(_, _, c)| c.clone());
        let c = if let Some(prev) = prev {
            match try_patch_corpus(ctx, repo, &prev)? {
                PatchOutcome::Unchanged => prev,
                PatchOutcome::Patched(patched) => Arc::new(*patched),
                PatchOutcome::FullRebuild => {
                    let c = Arc::new(build(ctx, Some(repo))?);
                    c.warm();
                    c
                }
            }
        } else {
            let c = Arc::new(build(ctx, Some(repo))?);
            c.warm();
            c
        };
        let _old = cache.last.lock().replace((repo.clone(), version.clone(), c.clone()));
        Ok(c)
    })
}

enum PatchOutcome {
    Unchanged,
    Patched(Box<Corpus>),
    FullRebuild,
}

fn designation_row_eq(a: &DesignationRow, b: &DesignationRow) -> bool {
    a.object == b.object
        && a.kind == b.kind
        && a.job == b.job
        && a.content_hash == b.content_hash
        && a.verdict == b.verdict
        && a.severity == b.severity
        && a.confidence.to_bits() == b.confidence.to_bits()
        && a.duplicate_of == b.duplicate_of
        && a.citations == b.citations
        && a.reasoning == b.reasoning
        && a.model == b.model
        && a.cost_micros.to_bits() == b.cost_micros.to_bits()
        && a.effect == b.effect
        && a.confirmed_by == b.confirmed_by
        && a.confirmed_at == b.confirmed_at
        && a.at == b.at
        && a.proof_related == b.proof_related
        && a.prover_verified_by == b.prover_verified_by
        && a.prover_verified_at == b.prover_verified_at
        && a.prover_evidence == b.prover_evidence
        && a.finding_hash == b.finding_hash
}

fn is_derived_graveyard_state(state: &str) -> bool {
    matches!(state, "withdrawn" | "refuted" | "duplicate")
}

/// Incrementally patch finding outcomes when only a small batch of finding designations changed,
/// avoiding full 123k-record `derive_all` and debouncing `build_knowledge_atlas` rebuilds.
fn try_patch_corpus(ctx: &Ctx, repo: &Arc<RepoContent>, prev: &Arc<Corpus>) -> Res<PatchOutcome> {
    let designations: HashMap<String, DesignationRow> = ctx.db.all::<DesignationRow>("SELECT * FROM designations", [])?.into_iter().map(|r| (r.object.clone(), r)).collect();
    let mut changed: Vec<String> = Vec::new();
    for (id, row) in &designations {
        if prev.designations.get(id).is_none_or(|old| !designation_row_eq(old, row)) {
            changed.push(id.clone());
        }
    }
    for id in prev.designations.keys() {
        if !designations.contains_key(id) {
            changed.push(id.clone());
        }
    }
    if changed.is_empty() && !prev.atlas_due(ctx.now()) {
        return Ok(PatchOutcome::Unchanged);
    }
    if changed.len() > MAX_INCREMENTAL_PATCH {
        return Ok(PatchOutcome::FullRebuild);
    }
    // Only finding designations can be patched without recomputing node supersessions.
    let mut finding_targets: Vec<(String, usize, usize)> = Vec::with_capacity(changed.len());
    for id in changed {
        let Some(&entry_idx) = prev.base.index.get(id.as_str()) else {
            return Ok(PatchOutcome::FullRebuild);
        };
        let Facts::Finding(finding_idx) = prev.base.entries[entry_idx as usize].facts else {
            return Ok(PatchOutcome::FullRebuild);
        };
        finding_targets.push((id, entry_idx as usize, finding_idx));
    }

    let assessment = memoized_reads(derive_ctx(ctx, Some(repo))?);
    let mut live = prev.live.clone();
    let mut outcomes = prev.outcomes.clone();
    let mut outcome_impacted = prev.atlas_stale;
    let mut derived_impacted = false;

    for (id, entry_idx, finding_idx) in finding_targets {
        let new_outcome = derive_finding(&repo.findings[finding_idx], &assessment)?;
        if let Some(old) = prev.outcomes.get(&id) {
            if old.state != new_outcome.state
                || old.verified_severity != new_outcome.verified_severity
                || old.duplicate_of != new_outcome.duplicate_of
                || old.review_round != new_outcome.review_round
                || old.reviews.len() != new_outcome.reviews.len()
            {
                outcome_impacted = true;
            }
            if is_derived_graveyard_state(&old.state) || is_derived_graveyard_state(&new_outcome.state) {
                derived_impacted = true;
            }
        } else {
            outcome_impacted = true;
            if is_derived_graveyard_state(&new_outcome.state) {
                derived_impacted = true;
            }
        }
        live[entry_idx].0 = Some(Id::new(&new_outcome.state));
        live[entry_idx].1 = new_outcome.verified_severity.as_deref().map(Id::new).or(prev.base.entries[entry_idx].severity);
        outcomes.insert(id, new_outcome);
    }

    let (derived, derived_index, derived_lower_index, derived_incoming) = if derived_impacted {
        let outcomes_vec: Vec<FindingOutcome> = outcomes.values().cloned().collect();
        let graveyard = derive_graveyard(repo, &outcomes_vec, &[])?;
        build_derived_entries(&prev.base, &graveyard)
    } else {
        (prev.derived.clone(), prev.derived_index.clone(), prev.derived_lower_index.clone(), prev.derived_incoming.clone())
    };

    let now_ms = ctx.now();
    let debounce_atlas = prev.base.entries.len() >= ATLAS_DEBOUNCE_MIN_ENTRIES && !debounce_over(prev.atlas_built_at_ms, now_ms);
    let atlas_stale = outcome_impacted && debounce_atlas;
    let (atlas, finding_web, atlas_built_at_ms) = if !outcome_impacted || debounce_atlas {
        (prev.atlas.clone(), prev.finding_web.clone(), prev.atlas_built_at_ms)
    } else {
        let outcomes_vec: Vec<FindingOutcome> = outcomes.values().cloned().collect();
        let atlas = crate::atlas_cache::build_atlas(ctx, repo, BuildAtlasOptions {
            policy: Some(ctx.policy.clone()),
            outcomes: Some(&outcomes_vec),
            node_statuses: Some(&prev.node_statuses),
            follow_ups: Some(prev.follow_ups()),
            dctx: Some(&assessment),
            assessments: Some(&prev.assessments),
            live_task_states: Some(&prev.live_task_states),
            ..Default::default()
        })?;
        (atlas, Arc::new(OnceLock::new()), now_ms)
    };

    Ok(PatchOutcome::Patched(Box::new(Corpus {
        base: prev.base.clone(),
        live,
        derived,
        derived_index,
        derived_lower_index,
        derived_incoming,
        derived_words: OnceLock::new(),
        outcomes,
        follow_up_tasks: prev.follow_up_tasks.clone(),
        live_task_states: prev.live_task_states.clone(),
        node_statuses: prev.node_statuses.clone(),
        assessments: prev.assessments.clone(),
        designations,
        repo: Some(repo.clone()),
        atlas,
        finding_web,
        atlas_built_at_ms,
        atlas_stale,
        baseline_current: prev.baseline_current.clone(),
        built_at: ctx.now_iso(),
        derived_duplicates: OnceLock::new(),
        derived_related: OnceLock::new(),
    })))
}

/// Resolve only the tasks touching a finding web's anchors. Lease state can change between imports, so keep this projection
/// out of the cached corpus.
pub fn question_tasks(ctx: &Ctx, ids: &[&str]) -> Res<QuestionTasks> {
    let of = |prefix: &str| js::stringify(&json!(ids.iter().filter(|id| id.starts_with(prefix)).collect::<Vec<_>>()));
    let window = task_window(ctx).enabled;
    let rows = ctx.db.all::<(String, String, String, Loose, i64, i64, i64, i64)>(&format!(
        "SELECT m.*, COUNT(*) FILTER (WHERE {LIVE_LEASE_SQL}) AS active,
        COUNT(*) FILTER (WHERE l.state = 'fulfilled') AS fulfilled,
        COUNT(*) FILTER (WHERE {MERGED_LEASE_SQL}) AS merged
      FROM (
        SELECT id AS key, id, base_state, slots, backlog FROM tasks
          WHERE synthetic = 0 AND id IN (SELECT value FROM json_each(?))
        UNION ALL
        SELECT subject AS key, id, base_state, slots, backlog FROM tasks
          WHERE synthetic = 1 AND kind = 'lead-research' AND subject_round = 1
            AND subject IN (SELECT value FROM json_each(?))
      ) m CROSS JOIN (SELECT ? AS now) clock
      LEFT JOIN leases l ON l.task = m.id AND l.state IN ('active', 'fulfilled') AND m.base_state = 'open'
      GROUP BY m.id"), [of("TASK-"), of("LEAD-auto-"), ctx.now_iso()])?;
    rows.into_iter().map(|(key, id, base, slots, backlog, active, fulfilled, merged)| {
        let waiting = window && backlog == 1 && base == "open";
        let state = if waiting { "backlog".to_owned() } else { live_state(ctx, &id, &base, slots.slots(), Some(SlotCounts { active, fulfilled }), Some(merged))? };
        Ok((key, (id, state)))
    }).collect()
}

/// `mk` with `common(d)`.
fn entry(r: &Arc<RecordFile>, kind: &'static str, fields: Fields) -> Entry {
    let created = Id::new(r.str("created").unwrap_or(""));
    Entry {
        id: Id::new(&js::string_of(r.get("id"))), kind, typ: Id::new(kind), baseline: r.str("baseline").map(Id::new), state: None, severity: None,
        updated: filled(r.str("updated")).unwrap_or(created), created, authors: r.authors().into(), targets: r.strings("targets").iter().map(|t| Id::new(t)).collect(), trusted: false,
        record: r.clone(), fields, facts: Facts::Record,
    }
}

fn filled(s: Option<&str>) -> Option<Id> {
    s.filter(|s| !s.is_empty()).map(Id::new)
}

/// `[str(d.subject), ...strs(d.targets)].filter(Boolean)`.
fn with_subject(r: &RecordFile) -> Box<[Id]> {
    r.str("subject").into_iter().chain(r.strings("targets").iter().map(String::as_str)).filter(|t| !t.is_empty()).map(Id::new).collect()
}

fn review(r: &Arc<RecordFile>) -> Entry {
    Entry {
        targets: with_subject(r), state: filled(r.str("verdict")), severity: r.data.pointer("/severity_assessment/level").and_then(Json::as_str).map(Id::new),
        ..entry(r, "review", &["title", "summary", "narrower_claim", "body"])
    }
}

fn decision(r: &Arc<RecordFile>) -> Entry {
    Entry {
        targets: filled(r.str("subject")).into_iter().collect(), state: filled(r.str("outcome")), severity: filled(r.str("verified_severity")),
        ..entry(r, "decision", &["title", "summary", "reason", "body"])
    }
}

fn static_entries(repo: &RepoContent, follow_ups: &Arc<FollowUpLeads>) -> Vec<Entry> {
    let maintainers: HashSet<i64> = repo.governance.maintainers.iter().map(|m| m.id).collect();
    let mut out: Vec<Entry> = vec![];
    for (i, b) in repo.findings.iter().enumerate() {
        out.push(Entry {
            state: Some("intake".into()), severity: Some(b.finding.str("claimed_severity").unwrap_or("").into()), facts: Facts::Finding(i),
            ..entry(&b.finding, "finding", &["title", "summary", "claim", "body"])
        });
        out.extend(b.reviews.iter().map(review));
        out.extend(b.decisions.iter().map(decision));
    }
    out.extend(repo.reviews.iter().map(review));
    out.extend(repo.decisions.iter().map(decision));
    out.extend(repo.leads.iter().map(|l| Entry { state: filled(l.str("state")), ..entry(l, "lead", &["title", "summary", "hypothesis", "body"]) }));
    out.extend(follow_ups.0.iter().enumerate().map(|(i, f)| {
        let data = json!({ "links": [{ "type": "derived-from", "target": f.source }] });
        Entry {
            id: Id::new(&f.id), kind: "follow-up", typ: "follow-up".into(), baseline: None, state: Some(Id::new(&f.state)), severity: f.severity_guess.as_deref().map(Id::new),
            created: f.created, updated: f.created, authors: f.credited.clone(), targets: f.targets.clone(), trusted: false,
            record: Arc::new(RecordFile { path: String::new(), data: data.into(), body: Default::default() }), fields: &["title", "question", "why"], facts: Facts::FollowUp(follow_ups.clone(), i as u32),
        }
    }));
    out.extend(repo.graveyard.iter().map(|g| Entry {
        targets: with_subject(g), state: filled(g.str("kind")), ..entry(g, "graveyard", &["title", "summary", "what_was_tried", "where_it_broke", "reusable_parts", "body"])
    }));
    out.extend(repo.coverage.iter().map(|c| Entry {
        state: Some(if c.strings("findings").is_empty() { "null-result" } else { "produced-findings" }.into()), ..entry(c, "coverage", &["title", "summary", "body"])
    }));
    out.extend(repo.tasks.iter().map(|t| {
        let authors = t.authors();
        let claimed = t.get("scope_author_maintainer").and_then(Json::as_bool) == Some(true);
        let trusted = claimed && (authors.is_empty() || authors.iter().any(|id| maintainers.contains(id)));
        Entry {
            state: Some(if js::truthy(t.get("retired")) { "retired" } else if js::truthy(t.get("paused")) { "paused" } else { "open" }.into()),
            trusted, ..entry(t, "task", &["title", "summary", "scope", "deliverable"])
        }
    }));
    out.extend(repo.nodes.iter().map(|n| Entry { typ: filled(n.str("type")).unwrap_or_else(|| "node".into()), ..entry(n, "node", &["title", "summary", "body"]) }));
    out.extend(repo.pins.iter().map(|p| {
        let pinned = Id::new(p.str("date_pinned").unwrap_or(""));
        Entry {
            typ: "baseline-pin".into(), created: pinned, updated: pinned, authors: Box::default(), targets: Box::default(), trusted: true, state: Some(p.str("lane").unwrap_or("spec").into()),
            ..entry(p, "pin", &["title", "summary", "role"])
        }
    }));
    let mut seen = HashSet::new();
    out.retain(|e| seen.insert(e.id));
    out.shrink_to_fit();
    out
}

/// `baseline/R<n>` in the checkout, and the spec-version map of each.
fn read_baselines(root: &Path) -> (Vec<String>, SpecVersions) {
    let dir = root.join("baseline");
    let number = |name: &str| name.strip_prefix('R').filter(|n| !n.is_empty() && n.bytes().all(|b| b.is_ascii_digit())).and_then(|n| n.parse::<f64>().ok());
    let mut names: Vec<String> = std::fs::read_dir(&dir).into_iter().flatten().flatten().filter_map(|e| e.file_name().into_string().ok()).filter(|n| number(n).is_some()).collect();
    names.sort();
    names.sort_by(|a, b| number(a).partial_cmp(&number(b)).unwrap());
    // A malformed file is left out: validate reports it.
    let versions = names.iter().filter_map(|n| Some((n.clone(), js::parse(&js::from_utf8(&read_content(root, &format!("baseline/{n}/spec-versions.json")).ok()?))?))).collect();
    (names, versions)
}

fn build_static(policy: &Policy, repo: Option<&RepoContent>) -> StaticCorpus {
    let follow_ups = repo.map(follow_up_leads);
    let entries = repo.zip(follow_ups.as_ref()).map(|(r, f)| static_entries(r, f)).unwrap_or_default();
    let mut incoming: IndexMap<Id, Vec<u32>, FxBuildHasher> = IndexMap::default();
    let mut last_updated = "";
    for (i, e) in entries.iter().enumerate() {
        let i = i as u32;
        for to in e.targets.iter().map(|t| t.as_str()).chain(e.links().map(target_of)).chain(e.pins().map(pin_of)).filter(|to| !to.is_empty() && e.id != *to) {
            match incoming.get_mut(to) {
                // A set: an entry that names a target twice is last in the list already.
                Some(l) => if l.last() != Some(&i) { l.push(i) },
                None => drop(incoming.insert(to.into(), vec![i])),
            }
        }
        if js::cmp(&e.updated, last_updated).is_gt() {
            last_updated = &e.updated;
        }
    }
    let (baselines, spec_versions) = repo.map(|r| read_baselines(Path::new(&r.root))).unwrap_or_default();
    let lower: Vec<String> = entries.iter().map(|e| e.id.to_lowercase()).collect();
    let mut by_lower: Vec<u32> = (0..entries.len() as u32).collect();
    by_lower.sort_by(|a, b| lower[*a as usize].cmp(&lower[*b as usize]));
    StaticCorpus {
        index: entries.iter().enumerate().map(|(i, e)| (e.id, i as u32)).collect(), by_lower, incoming, last_updated: last_updated.to_owned(), follow_ups,
        asker_credit: js::num(policy.number(&["points", "follow_up_credit"], 0.0)), baselines, spec_versions, words: OnceLock::new(), duplicates: OnceLock::new(), related: OnceLock::new(), maker: OneMaker::default(), entries,
    }
}

fn build_derived_entries(base: &StaticCorpus, graveyard: &[crate::checker::derive::DerivedGraveyardEntry]) -> (Vec<Entry>, HashMap<String, u32>, HashMap<String, u32>, IndexMap<String, Vec<u32>>) {
    let mut derived: Vec<Entry> = vec![];
    let mut derived_index: HashMap<String, u32> = HashMap::new();
    let mut derived_lower_index: HashMap<String, u32> = HashMap::new();
    let mut derived_incoming: IndexMap<String, Vec<u32>> = IndexMap::new();
    for g in graveyard.iter().filter(|g| g.derived) {
        if base.index.contains_key(g.id.as_str()) || derived_index.contains_key(&g.id) {
            continue;
        }
        let (i, at) = ((base.entries.len() + derived.len()) as u32, js::slice(&g.at, 0, 10).into_owned());
        derived_index.insert(g.id.clone(), i);
        derived_lower_index.insert(g.id.to_lowercase(), i);
        derived_incoming.entry(g.subject.clone()).or_default().push(i);
        derived.push(Entry {
            id: Id::new(&g.id), kind: "graveyard", typ: "graveyard".into(), baseline: None, state: Some(Id::new(&g.kind)), severity: None, created: Id::new(&at), updated: Id::new(&at),
            authors: g.authors.as_slice().into(), targets: [Id::new(&g.subject)].into(), trusted: false,
            record: Arc::new(RecordFile { path: String::new(), data: json!({ "summary": g.summary }).into(), body: Default::default() }), fields: &["summary"],
            facts: Facts::Given(match json!({ "graveyard_kind": g.kind, "reason_code": g.reason_code, "subject": g.subject, "derived": true }) { Value::Object(o) => o.into(), _ => unreachable!() }),
        });
    }
    (derived, derived_index, derived_lower_index, derived_incoming)
}

/// The static corpus of one content (`staticCache`).
struct StaticCache(Arc<StaticCorpus>);

fn build(ctx: &Ctx, repo: Option<&Arc<RepoContent>>) -> Res<Corpus> {
    let built_at = || ctx.now_iso();
    let now_ms = ctx.now();
    let Some(repo) = repo else {
        let empty = RepoContent { baseline_current: "R0".into(), governance: (*ctx.governance).clone(), ..Default::default() };
        return Ok(Corpus {
            base: Arc::new(build_static(&ctx.policy, None)), live: vec![], derived: vec![], derived_index: HashMap::new(), derived_lower_index: HashMap::new(), derived_incoming: IndexMap::new(), derived_words: OnceLock::new(), outcomes: IndexMap::new(),
            follow_up_tasks: HashMap::new(), live_task_states: Arc::new(HashMap::new()), node_statuses: Arc::new(Object::new()), assessments: Arc::new(HashMap::new()), designations: HashMap::new(), repo: None,
            atlas: Arc::new(build_knowledge_atlas(&empty, BuildAtlasOptions { policy: Some(ctx.policy.clone()), ..Default::default() })?),
            finding_web: Arc::new(OnceLock::new()), atlas_built_at_ms: now_ms, atlas_stale: false,
            baseline_current: "R0".into(), built_at: built_at(), derived_duplicates: OnceLock::new(), derived_related: OnceLock::new(),
        });
    };
    let base = repo.memo.get(|| StaticCache(Arc::new(build_static(&ctx.policy, Some(repo))))).0.clone();
    let assessment = memoized_reads(derive_ctx(ctx, Some(repo))?);
    let derived_all = derive_all(repo, &assessment, &[])?;
    let outcomes: IndexMap<String, FindingOutcome> = derived_all.findings.iter().map(|o| (o.id.clone(), o.clone())).collect();

    let mut live: Vec<(Option<Id>, Option<Id>)> = base.entries.iter().map(|e| (e.state, e.severity)).collect();
    let mut follow_up_tasks = HashMap::new();
    let mut live_task_states = HashMap::new();
    let tasks = ctx.db.all::<(String, String, Option<String>, i64)>(
        "SELECT id, base_state, subject, synthetic FROM tasks WHERE synthetic = 0 OR (synthetic = 1 AND kind = 'lead-research' AND subject IS NOT NULL)", [],
    )?;
    for (id, state, subject, synthetic) in tasks {
        if synthetic == 1 && let Some(subject) = subject.filter(|s| !s.is_empty()) {
            follow_up_tasks.insert(subject, (id, state));
        } else if synthetic == 0 {
            if let Some(i) = base.index.get(id.as_str()).filter(|i| base.entries[**i as usize].kind == "task") {
                live[*i as usize].0 = Some(Id::new(&state));
            }
            live_task_states.insert(id, state);
        }
    }
    let designations = ctx.db.all::<DesignationRow>("SELECT * FROM designations", [])?.into_iter().map(|r| (r.object.clone(), r)).collect();
    for (e, now) in base.entries.iter().zip(&mut live) {
        match e.kind {
            "finding" => {
                let o = outcomes.get(&*e.id);
                now.0 = Some(o.map_or("intake", |o| &o.state).into());
                if let Some(s) = o.and_then(|o| o.verified_severity.as_deref()) {
                    now.1 = Some(s.into());
                }
            }
            "node" => now.0 = derived_all.nodes.get(&*e.id).and_then(Value::as_str).map(Id::new),
            "graveyard" => {
                let amnesty = crate::checker::derive::is_amnesty_promoted_graveyard(&e.record)
                    && e.record.str("promoted_to_finding").is_some_and(|s| !s.is_empty());
                let state = if amnesty {
                    "superseded-by-finding"
                } else {
                    derived_all.nodes.get(&*e.id).and_then(Value::as_str).unwrap_or("accepted")
                };
                now.0 = Some(state.into());
            }
            _ => {}
        }
    }
    let (derived, derived_index, derived_lower_index, derived_incoming) = build_derived_entries(&base, &derived_all.graveyard);
    let atlas = crate::atlas_cache::build_atlas(ctx, repo, BuildAtlasOptions {
        policy: Some(ctx.policy.clone()), outcomes: Some(&derived_all.findings), node_statuses: Some(&derived_all.nodes), follow_ups: base.follow_ups.as_ref().map(|f| f.0.as_slice()), dctx: Some(&assessment),
        assessments: Some(&derived_all.assessments), live_task_states: Some(&live_task_states), ..Default::default()
    })?;
    Ok(Corpus {
        live, derived, derived_index, derived_lower_index, derived_incoming, derived_words: OnceLock::new(), outcomes, follow_up_tasks,
        live_task_states: Arc::new(live_task_states), node_statuses: Arc::new(derived_all.nodes), assessments: Arc::new(derived_all.assessments),
        designations, repo: Some(repo.clone()), atlas, finding_web: Arc::new(OnceLock::new()), atlas_built_at_ms: now_ms, atlas_stale: false,
        baseline_current: repo.baseline_current.clone(), built_at: built_at(), base, derived_duplicates: OnceLock::new(), derived_related: OnceLock::new(),
    })
}

// ---- words --------------------------------------------------------------------------------------------------------

/// Query tokens scored per entry. The MCP tools are unauthenticated, and each token costs time.
pub const MAX_QUERY_TOKENS: usize = 16;

/// Exact record-ID score (case-insensitive).
const EXACT_ID_SCORE: u32 = 1000;
/// Identifier/symbol boosts, each above typical tokenized word scores while staying below `EXACT_ID_SCORE`.
const IDENTIFIER_ID_BOOST: u32 = 500;
const IDENTIFIER_TITLE_BOOST: u32 = 300;
const IDENTIFIER_FIELD_BOOST: u32 = 180;
/// Bounded fallback cap when a multi-term query has zero conjunctive hits and falls back to single-term matches.
const FALLBACK_SINGLE_TERM_CAP: usize = 100;

/// Common English stopwords (3+ ASCII letters) ignored when counting distinct matched query terms.
const SEARCH_STOPWORDS: &[&str] = &[
    "the", "and", "for", "with", "that", "this", "from", "into", "when", "where", "what", "which", "who",
    "how", "why", "does", "did", "not", "are", "was", "were", "been", "being", "can", "could", "should",
    "would", "will", "may", "might", "must", "shall", "has", "have", "had", "having", "its", "their", "our",
    "your", "they", "them", "these", "those", "there", "here", "then", "than", "also", "only", "just",
    "more", "most", "some", "any", "all", "each", "both", "few", "many", "much", "other", "such", "own",
    "same", "very", "too", "about", "above", "after", "again", "against", "between", "before", "below",
    "under", "over", "through", "during", "without", "within", "across", "along", "around", "onto", "upon",
    "per", "via", "but", "nor", "yet", "because", "while", "until", "unless", "although", "though",
    "whether", "either", "neither",
];

fn is_search_stopword(w: &str) -> bool {
    SEARCH_STOPWORDS.contains(&w)
}

/// Whether `raw` is a single record-ID query (e.g. `FND-000001`, `LEAD-auto-FND-000001-1`, `GRV-012345`, `SPC-fxmss`),
/// matched without splitting on hyphens into generic prefix tokens.
pub fn record_id_query(raw: &str) -> Option<&str> {
    const KNOWN_PREFIXES: &[&str] = &[
        "fnd", "rev", "dec", "wdr", "cov", "task", "lead", "grv", "pin", "spc", "con", "cod", "imp", "qst",
        "exp", "prf", "tvs", "adp", "dig", "top", "dos", "ask", "imn", "lse", "mis", "bug",
    ];
    let mut s = raw.trim();
    for q in ['"', '`', '\''] {
        s = s.strip_prefix(q).and_then(|x| x.strip_suffix(q)).unwrap_or(s);
    }
    if s.is_empty() || !s.is_ascii() || s.bytes().any(|b| b.is_ascii_whitespace()) {
        return None;
    }
    let valid_tail = |t: &str| !t.is_empty() && t.bytes().all(|b| b.is_ascii_alphanumeric() || matches!(b, b'.' | b'_' | b'-'));
    if s.len() > 10 && s[..10].eq_ignore_ascii_case("lead-auto-") && valid_tail(&s[10..]) {
        return Some(s);
    }
    let (prefix, rest) = s.split_once('-')?;
    if !(2..=5).contains(&prefix.len()) || !prefix.bytes().all(|b| b.is_ascii_alphabetic()) || !valid_tail(rest) {
        return None;
    }
    let upper_prefix = prefix.bytes().all(|b| b.is_ascii_uppercase());
    let known_prefix = KNOWN_PREFIXES.iter().any(|p| prefix.eq_ignore_ascii_case(p));
    (upper_prefix || known_prefix).then_some(s)
}

/// IDF-weighted `(body_weight, title_weight)` for one query term given corpus size `N` and posting-list `df`.
fn idf_weights(corpus_n: f64, df: usize, informative: bool) -> (u32, u32) {
    if !informative {
        return (1, 2);
    }
    let idf = ((corpus_n + 1.0) / (df as f64 + 0.5)).ln().max(0.1);
    let body_w = (idf * 0.8).round().clamp(1.0, 6.0) as u32;
    let title_w = (idf * 2.0).round().clamp(f64::from(body_w) + 1.0, 14.0) as u32;
    (body_w, title_w)
}

/// Whether `raw` is a single identifier/symbol-like query (snake_case, camelCase, path, symbol or ID), and its trimmed
/// form. Plain multi-word prose and plain single lowercase words take tokenized search only.
pub fn identifier_query(raw: &str) -> Option<&str> {
    let mut s = raw.trim();
    for q in ['"', '`', '\''] {
        s = s.strip_prefix(q).and_then(|x| x.strip_suffix(q)).unwrap_or(s);
    }
    if s.len() < 3 || !s.is_ascii() || s.bytes().any(|b| b.is_ascii_whitespace()) || !s.bytes().any(|b| b.is_ascii_alphanumeric()) {
        return None;
    }
    let separator = s.bytes().any(|b| matches!(b, b'_' | b'-' | b'/' | b'.' | b':' | b'+' | b'$' | b'@'));
    let mixed_case = s.bytes().any(|b| b.is_ascii_lowercase()) && s.bytes().any(|b| b.is_ascii_uppercase());
    (separator || mixed_case).then_some(s)
}

/// Case-insensitive substring match without per-document allocations for ASCII identifiers.
pub fn contains_ignore_case(haystack: &str, needle: &str) -> bool {
    if needle.is_empty() {
        return true;
    }
    if needle.is_ascii() {
        let (hay, needle) = (haystack.as_bytes(), needle.as_bytes());
        return hay.len() >= needle.len() && hay.windows(needle.len()).any(|w| w.eq_ignore_ascii_case(needle));
    }
    let needle = needle.to_lowercase();
    haystack.to_lowercase().contains(&needle)
}

impl Entry {
    /// What one word adds to the score.
    fn score_word(&self, word: &str) -> u32 {
        if has_word(&self.title().to_lowercase(), word) {
            return 3;
        }
        u32::from(has_word(&self.id.to_lowercase(), word) || self.texts().filter(|(k, _)| *k != "title").any(|(_, t)| has_word(&t.to_lowercase(), word)))
    }

    /// Exact identifier/symbol boost when this entry names `needle` (ASCII case-insensitive substring): the ID weighs
    /// most, then the title, then any other text, target, path, pin path/symbol or link text.
    fn identifier_boost(&self, needle: &str) -> u32 {
        if contains_ignore_case(&self.id, needle) {
            return IDENTIFIER_ID_BOOST;
        }
        if contains_ignore_case(self.title(), needle) {
            return IDENTIFIER_TITLE_BOOST;
        }
        let field = |s: &str| !s.is_empty() && contains_ignore_case(s, needle);
        let checks = self.texts().any(|(k, t)| k != "title" && field(t))
            || self.path().is_some_and(field)
            || self.targets.iter().any(|t| field(t))
            || self.pins().any(|p| ["path", "symbol"].iter().any(|k| p.get(*k).and_then(Json::as_str).is_some_and(field)))
            || self.links().any(|l| ["target", "note"].iter().any(|k| l.get(*k).and_then(Json::as_str).is_some_and(field)))
            || self.pinned_paths().any(|p| contains_ignore_case(p, needle));
        if checks { IDENTIFIER_FIELD_BOOST } else { 0 }
    }
}

const SHARDS: usize = 32;
const MAX_IDENT_BYTES: usize = 128;

fn is_ascii_alnum(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_lowercase() || b.is_ascii_digit())
}

/// True for a compound ASCII identifier like `fnd-081361`, `task-083132`, or `ossl_ed448_pubkey_verify`.
fn is_ascii_ident(s: &str) -> bool {
    let b = s.as_bytes();
    if b.len() < 3 || b.len() > MAX_IDENT_BYTES {
        return false;
    }
    let alnum = |c: u8| c.is_ascii_lowercase() || c.is_ascii_digit();
    alnum(b[0]) && alnum(b[b.len() - 1])
        && b.iter().any(|&c| c == b'-' || c == b'_')
        && b.iter().all(|&c| alnum(c) || c == b'-' || c == b'_')
}

/// Calls `f` with each compound hyphenated/underscored ASCII identifier (e.g. `fnd-081361`, `ossl_ed448_pubkey_verify`)
/// in lowercased text, keeping security/symbol queries O(posting list) in `WordIndex`.
fn ident_runs(lower: &str, mut f: impl FnMut(&[u8])) {
    let is_ident_byte = |b: &u8| b.is_ascii_lowercase() || b.is_ascii_digit() || *b == b'-' || *b == b'_';
    let is_sep = |b: u8| b == b'-' || b == b'_';
    for raw in lower.as_bytes().split(|b| !is_ident_byte(b)) {
        let start = raw.iter().position(|&b| !is_sep(b));
        let end = raw.iter().rposition(|&b| !is_sep(b));
        let (Some(s), Some(e)) = (start, end) else { continue };
        let trimmed = &raw[s..=e];
        if trimmed.len() >= 3 && trimmed.len() <= MAX_IDENT_BYTES && trimmed.iter().any(|&b| is_sep(b)) {
            f(trimmed);
        }
    }
}

/// Intersect sorted posting lists starting from the shortest list.
fn intersect_sorted(lists: &[&[u32]]) -> Vec<u32> {
    if lists.is_empty() {
        return Vec::new();
    }
    let mut ordered: Vec<&[u32]> = lists.to_vec();
    ordered.sort_unstable_by_key(|l| l.len());
    let first = ordered[0];
    if first.is_empty() {
        return Vec::new();
    }
    let mut out = first.to_vec();
    for other in &ordered[1..] {
        out.retain(|id| other.binary_search(id).is_ok());
        if out.is_empty() {
            break;
        }
    }
    out
}

/// The entries with a word in the title, and those with it anywhere, in ascending order.
type Postings = (Vec<u32>, Vec<u32>);

/// The words of one shard. Most words are in one entry, and a list of its own for each took more memory than the numbers in it:
/// here all lists of a shard are in one piece, and a word has its place there.
#[derive(Default)]
struct Shard {
    /// In order.
    words: Box<[u64]>,
    /// For each word, where its title list starts, and where that ends and its list of all entries starts. That one ends where the
    /// next word starts.
    places: Box<[[u32; 2]]>,
    lists: Vec<u8>,
}

impl Shard {
    fn of(words: FxHashMap<u64, (Packed, Packed)>) -> Shard {
        let mut words: Vec<(u64, (Packed, Packed))> = words.into_iter().collect();
        words.sort_unstable_by_key(|w| w.0);
        let mut out = Shard { words: words.iter().map(|w| w.0).collect(), ..Default::default() };
        let mut places = Vec::with_capacity(words.len());
        let end = |lists: &Vec<u8>| u32::try_from(lists.len()).expect("a shard of the word index is below 4 GiB");
        for (_, (title, any)) in words {
            let start = end(&out.lists);
            out.lists.extend_from_slice(&title.bytes);
            let middle = end(&out.lists);
            out.lists.extend_from_slice(&any.bytes);
            places.push([start, middle]);
        }
        end(&out.lists);
        out.places = places.into();
        out.lists.shrink_to_fit();
        out
    }
}

/// Word -> entries, for ASCII alphanumeric words, compound hyphenated/underscored identifiers
/// (`FND-081361`, `TASK-083132`, `ossl_ed448_pubkey_verify`), and every Unicode token `tokens` emits
/// (NFKC-normalised and lowercased). Words are kept as 64-bit hashes.
struct WordIndex(Vec<Shard>);

/// Entries whose words are listed at a time while the index is built. The lists of all entries at once took 2.8 GB (2026-12-28).
const WORDS_BATCH: usize = 8192;

fn hash(word: &[u8]) -> u64 {
    let mut h = FxHasher::default();
    word.hash(&mut h);
    h.finish()
}

impl WordIndex {
    fn build(entries: &[Entry]) -> WordIndex {
        let mut shards: Vec<FxHashMap<u64, (Packed, Packed)>> = (0..SHARDS).map(|_| FxHashMap::default()).collect();
        for (batch, entries) in entries.chunks(WORDS_BATCH).enumerate() {
            let words: Vec<(Vec<u64>, Vec<u64>)> = entries.par_iter().map(|e| {
                let collect = |texts: &mut dyn Iterator<Item = &str>| {
                    let mut v = vec![];
                    texts.for_each(|t| {
                        let lower = t.to_lowercase();
                        ascii_runs(&lower, |w| v.push(hash(w)));
                        ident_runs(&lower, |w| v.push(hash(w)));
                        if !t.is_ascii() {
                            tokens(t).iter().for_each(|w| v.push(hash(w.as_bytes())));
                        }
                    });
                    v.sort_unstable();
                    v.dedup();
                    v
                };
                (collect(&mut std::iter::once(e.title())), collect(&mut std::iter::once(e.id.as_str()).chain(e.texts().map(|(_, t)| t))))
            }).collect();
            shards.par_iter_mut().enumerate().for_each(|(shard, m)| {
                // The words are in order, so those of a shard, which is their first five bits, are next to each other.
                let mine = |words: &'_ [u64]| {
                    let from = words.partition_point(|w| ((*w >> 59) as usize) < shard);
                    from..from + words[from..].partition_point(|w| (*w >> 59) as usize == shard)
                };
                for (i, (title, any)) in words.iter().enumerate() {
                    let i = (batch * WORDS_BATCH + i) as u32;
                    any[mine(any)].iter().for_each(|w| m.entry(*w).or_default().1.push(i));
                    title[mine(title)].iter().for_each(|w| m.entry(*w).or_default().0.push(i));
                }
            });
        }
        WordIndex(shards.into_par_iter().map(Shard::of).collect())
    }
    fn get_bytes(&self, word: &[u8]) -> Option<Postings> {
        let h = hash(word);
        let shard = &self.0[(h >> 59) as usize];
        let at = shard.words.binary_search(&h).ok()?;
        let [start, middle] = shard.places[at].map(|n| n as usize);
        let end = shard.places.get(at + 1).map_or(shard.lists.len(), |next| next[0] as usize);
        Some((unpack(&shard.lists[start..middle]), unpack(&shard.lists[middle..end])))
    }
    fn get(&self, word: &str) -> Option<Postings> {
        self.get_bytes(word.as_bytes())
    }
}

/// Add one posting list to `score` and `matched` at `offset` using IDF weights.
fn add_postings_weighted(score: &mut [u32], matched: &mut [u8], offset: usize, title: &[u32], any: &[u32], body_w: u32, title_w: u32, informative: bool) {
    let title_extra = title_w.saturating_sub(body_w);
    for &i in any {
        let idx = offset + i as usize;
        score[idx] = score[idx].saturating_add(body_w);
        if informative {
            matched[idx] = matched[idx].saturating_add(1);
        }
    }
    for &i in title {
        let idx = offset + i as usize;
        score[idx] = score[idx].saturating_add(title_extra);
    }
}

/// Collect `(global_entry_idx, in_title)` matches for a compound ASCII query against one index (static or derived).
fn collect_compound(word: &str, parts: &[&[u8]], index: &WordIndex, entries: &[Entry], offset: usize, out: &mut Vec<(usize, bool)>) {
    let exact = is_ascii_ident(word).then(|| index.get(word)).flatten();
    let (exact_title, exact_any) = exact.as_ref().map_or((&[][..], &[][..]), |(t, a)| (t.as_slice(), a.as_slice()));
    for &entry_idx in exact_any {
        out.push((offset + entry_idx as usize, exact_title.binary_search(&entry_idx).is_ok()));
    }
    // Every entry matching `has_word(_, w)` MUST contain every maximal `[a-z0-9]` run in `w`.
    // Intersect the parts' posting lists so compound/hyphenated/underscored queries stay O(min posting list).
    let part_postings: Option<Vec<Postings>> = parts.iter().map(|p| index.get_bytes(p)).collect();
    let Some(part_postings) = part_postings else { return };
    let any_lists: Vec<&[u32]> = part_postings.iter().map(|(_, any)| any.as_slice()).collect();
    let candidates = intersect_sorted(&any_lists);
    for entry_idx in candidates {
        if exact_title.binary_search(&entry_idx).is_ok() {
            continue;
        }
        if exact_any.binary_search(&entry_idx).is_ok() {
            if part_postings.iter().all(|(t, _)| t.binary_search(&entry_idx).is_ok())
                && has_word(&entries[entry_idx as usize].title().to_lowercase(), word)
            {
                if let Some(pos) = out.iter().position(|(idx, _)| *idx == offset + entry_idx as usize) {
                    out[pos].1 = true;
                }
            }
            continue;
        }
        let s = entries[entry_idx as usize].score_word(word);
        if s > 0 {
            out.push((offset + entry_idx as usize, s >= 3));
        }
    }
}

// ---- duplicates ---------------------------------------------------------------------------------------------------

/// A text as `duplicate_check` compares it: its normal form, None without letters or digits, and its distinct words. Both
/// as 64-bit hashes.
pub struct Prepared {
    norm: Option<u64>,
    pub(super) words: Vec<u64>,
}

impl Prepared {
    /// `words_of`: the text the words are taken from.
    fn new(norm: &str, words_of: &str) -> Prepared {
        Prepared { norm: (!norm.is_empty()).then(|| word_hash(norm)), words: tokens(words_of).iter().map(|w| word_hash(w)).collect() }
    }
    pub fn draft(text: &str) -> Prepared {
        Prepared::new(&normalise_text(text), text)
    }
}

/// A word, or a whole text, as `Prepared` keeps it.
pub(super) fn word_hash(word: &str) -> u64 {
    let mut h = DefaultHasher::new();
    word.hash(&mut h);
    h.finish()
}

/// Whether `duplicate_check` compares the entry: its kind, and at least one text.
pub(super) fn is_compared(e: &Entry) -> bool {
    matches!(e.kind, "lead" | "task" | "finding" | "follow-up" | "graveyard")
        && ["title", "claim", "hypothesis", "question", "summary"].into_iter().any(|k| e.fields.contains(&k) && !e.text(k).is_empty())
}

/// The texts of an entry that a draft is compared with; none for the kinds that are not compared.
pub(super) fn duplicate_texts(e: &Entry) -> Vec<Prepared> {
    if !matches!(e.kind, "lead" | "task" | "finding" | "follow-up" | "graveyard") {
        return vec![];
    }
    let of = |k: &'static str| Some(e.text(k)).filter(|_| e.fields.contains(&k));
    ["title", "claim", "hypothesis", "question", "summary"].into_iter().filter_map(of).map(|t| { let norm = normalise_text(t); Prepared::new(&norm, &norm) })
        .filter(|t| t.norm.is_some()).collect()
}

#[derive(Default)]
pub(super) struct DupIndex {
    /// The entry of each text and how many words it has.
    pub texts: Vec<(u32, u32)>,
    /// Whole text -> texts.
    pub norms: Lists,
    /// Word -> texts.
    pub words: Lists,
    /// Texts with no word of three characters.
    wordless: Vec<u32>,
}

impl DupIndex {
    fn build(entries: &[Entry]) -> DupIndex {
        let texts: Vec<Vec<Prepared>> = entries.par_iter().map(duplicate_texts).collect();
        let mut out = DupIndex { texts: Vec::with_capacity(texts.iter().map(Vec::len).sum()), ..Default::default() };
        let mut norms = Vec::with_capacity(out.texts.capacity());
        let mut words = Vec::with_capacity(texts.iter().flatten().map(|t| t.words.len()).sum());
        for (i, t) in texts.iter().enumerate().flat_map(|(i, texts)| texts.iter().map(move |t| (i as u32, t))) {
            let at = out.texts.len() as u32;
            out.texts.push((i, t.words.len() as u32));
            norms.push((t.norm.unwrap_or_default(), at));
            words.extend(t.words.iter().map(|w| (*w, at)));
            if t.words.is_empty() {
                out.wordless.push(at);
            }
        }
        (out.norms, out.words) = (Lists::of(norms), Lists::of(words));
        out
    }

    /// Entry, highest similarity, duplicate. Similarity is 1 for equal texts, and the Jaccard index of the words otherwise.
    fn similar(&self, drafts: &[Prepared], p: &FollowUpPolicy) -> Vec<(u32, f64, bool)> {
        let mut found: FxHashMap<u32, (f64, bool)> = FxHashMap::default();
        let mut shared = vec![0u32; self.texts.len()];
        for d in drafts {
            let Some(norm) = d.norm else { continue };
            for t in self.norms.get(norm) {
                found.insert(self.texts[*t as usize].0, (1.0, true));
            }
            d.words.iter().flat_map(|w| self.words.get(*w)).for_each(|t| shared[*t as usize] += 1);
            for ((entry, length), shared) in self.texts.iter().zip(&mut shared).filter(|(_, n)| **n > 0) {
                let n = f64::from(std::mem::take(shared));
                let (mine, theirs) = (d.words.len() as f64, f64::from(*length));
                let similarity = n / (mine + theirs - n);
                let best = found.entry(*entry).or_default();
                best.0 = best.0.max(similarity);
                best.1 |= mine >= p.min_tokens && theirs >= p.min_tokens && similarity >= p.similarity;
            }
        }
        // Two texts without words count as alike, for the entries found so far.
        if drafts.iter().any(|d| d.norm.is_some() && d.words.is_empty()) {
            for t in &self.wordless {
                if let Some(best) = found.get_mut(&self.texts[*t as usize].0) {
                    best.0 = 1.0;
                }
            }
        }
        found.into_iter().map(|(i, (best, dup))| (i, best, dup)).collect()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn identifier_queries_are_single_identifier_like_tokens() {
        assert_eq!(identifier_query(" r_chain_pre_coord "), Some("r_chain_pre_coord"));
        assert_eq!(identifier_query("`WCP_CONSTANT_SUM`"), Some("WCP_CONSTANT_SUM"));
        assert_eq!(identifier_query("\"MemPoolAccept\""), Some("MemPoolAccept"));
        assert_eq!(identifier_query("src/script/interpreter.cpp"), Some("src/script/interpreter.cpp"));
        assert_eq!(identifier_query("TASK-042059"), Some("TASK-042059"));
        assert_eq!(identifier_query("chain sum counter"), None);
        assert_eq!(identifier_query("signer"), None);
        assert_eq!(identifier_query("ab"), None);
        assert_eq!(identifier_query("*"), None);
        assert_eq!(identifier_query("naïve_field"), None);
        assert_eq!(identifier_query(""), None);
    }

    #[test]
    fn word_index_covers_unicode_words_and_marks_titles() {
        let entry = Entry::from_json(&json!({
            "id": "FND-000001", "kind": "finding", "type": "finding", "trusted": true,
            "text": { "title": "Naïve ﬁeld notes", "body": "Kōan and the counter" },
        }));
        let index = WordIndex::build(&[entry]);
        let postings = |w: &str| index.get(w);
        assert_eq!(postings("naïve"), Some((vec![0], vec![0])));
        assert_eq!(postings("field"), Some((vec![0], vec![0])));
        assert_eq!(postings("kōan"), Some((vec![], vec![0])));
        assert_eq!(postings("counter"), Some((vec![], vec![0])));
        assert!(index.get("absent").is_none());
    }

    /// Over several batches, every word has the entries that a plain walk over them finds, in order.
    #[test]
    fn word_index_lists_agree_with_a_plain_walk() {
        let title = |i: usize| format!("part{} every", i % 7);
        let body = |i: usize| format!("word{} only-{i} {}", i % 300, if i.is_multiple_of(5_000) { "rare" } else { "" });
        let n = 2 * WORDS_BATCH + 100;
        let entries: Vec<Entry> = (0..n).map(|i| Entry::from_json(&json!({ "id": format!("GRV-{i}"), "kind": "graveyard", "text": { "title": title(i), "body": body(i) } }))).collect();
        let index = WordIndex::build(&entries);
        for word in ["every", "part0", "part6", "word0", "word299", "rare", "only", "only-0", "only-8191", "only-8192", "only-16483", "grv-16384", "absent"] {
            let has = |text: String| text.split(' ').any(|w| w == word || w.split('-').any(|w| w == word));
            let titles: Vec<u32> = (0..n).filter(|&i| has(title(i))).map(|i| i as u32).collect();
            let any: Vec<u32> = (0..n).filter(|&i| has(title(i)) || has(body(i)) || format!("grv-{i}") == word).map(|i| i as u32).collect();
            assert_eq!(index.get(word), (!any.is_empty()).then_some((titles, any)), "{word}");
        }
        let mut packed = Packed::default();
        let numbers = [0, 0, 1, 127, 128, 255, 16_384, 2_097_152, u32::MAX];
        numbers.iter().for_each(|&i| packed.push(i));
        assert_eq!(unpack(&packed.bytes), numbers);
    }

    #[test]
    fn contains_ignore_case_is_case_fold_without_allocating_for_ascii() {
        assert!(contains_ignore_case("calls R_CHAIN_PRE_COORD here", "r_chain_pre_coord"));
        assert!(contains_ignore_case("src/script/interpreter.cpp", "SRC/SCRIPT/INTERPRETER.CPP"));
        assert!(contains_ignore_case("abc", "abc") && !contains_ignore_case("ab", "abc"));
        assert!(!contains_ignore_case("chain_pre_coord", "r_chain_pre_coord"));
        assert!(contains_ignore_case("é", ""));
    }

    #[test]
    fn similar_memoizes_derived_dup_index_once_and_matches_derived_entries() {
        let derived_entry = Entry {
            id: "GRV-auto-FND-000999".into(),
            kind: "graveyard",
            typ: "graveyard".into(),
            baseline: None,
            state: Some("refuted-finding".into()),
            severity: None,
            created: "2026-12-15".into(),
            updated: "2026-12-15".into(),
            authors: [42].into(),
            targets: ["SPC-state".into()].into(),
            trusted: false,
            record: Arc::new(RecordFile {
                path: String::new(),
                data: json!({ "summary": "Unique derived rollback counter invariant failure" }).into(),
                body: "".into(),
            }),
            fields: &["summary"],
            facts: Facts::Given(Box::default()),
        };
        let empty = RepoContent { baseline_current: "R0".into(), ..Default::default() };
        let policy = Arc::new(crate::checker::policy::Policy(json!({})));
        let atlas = Arc::new(build_knowledge_atlas(&empty, BuildAtlasOptions { policy: Some(policy.clone()), ..Default::default() }).unwrap());
        let corpus = Corpus {
            base: Arc::new(build_static(&policy, None)),
            live: vec![],
            derived: vec![derived_entry],
            derived_index: HashMap::from([("GRV-auto-FND-000999".into(), 0)]),
            derived_lower_index: HashMap::from([("grv-auto-fnd-000999".into(), 0)]),
            derived_incoming: IndexMap::new(),
            derived_words: OnceLock::new(),
            outcomes: IndexMap::new(),
            follow_up_tasks: HashMap::new(),
            live_task_states: Arc::new(HashMap::new()),
            node_statuses: Arc::new(Object::new()),
            assessments: Arc::new(HashMap::new()),
            designations: HashMap::new(),
            repo: None,
            atlas,
            finding_web: Arc::new(OnceLock::new()),
            atlas_built_at_ms: 0,
            atlas_stale: false,
            baseline_current: "R0".into(),
            built_at: "2026-12-15T00:00:00.000Z".into(),
            derived_duplicates: OnceLock::new(),
            derived_related: OnceLock::new(),
        };
        assert!(corpus.derived_duplicates.get().is_none());
        let drafts = vec![Prepared::draft("Unique derived rollback counter invariant failure")];
        let fp = crate::checker::follow_ups::follow_up_policy(&policy);

        let first = corpus.similar(&drafts, &fp);
        let ptr_after_first = corpus.derived_duplicates.get().expect("initialized on first similar()") as *const DupIndex;
        // Calling similar() directly should not eagerly build RelatedIndex.
        assert!(corpus.derived_related.get().is_none());

        let second = corpus.similar(&drafts, &fp);
        let ptr_after_second = corpus.derived_duplicates.get().expect("still cached") as *const DupIndex;
        assert_eq!(ptr_after_first, ptr_after_second, "derived DupIndex must be reused without rebuilding");

        let ids = |res: &[(Live<'_>, f64, bool)]| res.iter().map(|(e, s, d)| (e.id.to_string(), (*s * 1000.0).round() as i64, *d)).collect::<Vec<_>>();
        assert_eq!(ids(&first), vec![("GRV-auto-FND-000999".to_owned(), 1000, true)]);
        assert_eq!(ids(&second), ids(&first));

        // related_index() must share the exact same memoized derived DupIndex.
        let view = corpus.related_index();
        assert_eq!(view.segments[1].0 as *const DupIndex, ptr_after_first);
    }
}
