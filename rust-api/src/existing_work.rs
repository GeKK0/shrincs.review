//! What a new question is compared with: the texts of every task, finding, lead, graveyard record and follow-up of the content.
//! Without this index each question normalised and split all of them again, about 11 s of work (2026-12-28).
use crate::{
    checker::{follow_ups::{FollowUpPolicy, PreparedSimilarity, follow_up_leads}, model::RepoContent},
    packed::{Packed, numbers},
};
use rayon::prelude::*;
use rustc_hash::FxHashMap;
use std::{hash::{DefaultHasher, Hash, Hasher}, ops::Range, sync::Arc};

const SHARDS: usize = 32;
/// Records whose texts are split at a time while the index is made.
const BATCH: usize = 8192;

/// The records in the order they are compared, each with its texts.
struct Records<'a> {
    repo: &'a RepoContent,
    follow_ups: Arc<crate::checker::follow_ups::FollowUpLeads>,
}

impl Records<'_> {
    /// Where tasks, findings, leads, graveyard records and follow-ups end.
    fn ends(&self) -> [usize; 5] {
        let r = self.repo;
        let mut end = 0;
        [r.tasks.len(), r.findings.len(), r.leads.len(), r.graveyard.len(), self.follow_ups.0.len()].map(|n| { end += n; end })
    }
    /// The ID and the texts of a record, by its place in the order.
    fn at(&self, i: usize) -> (&str, [&str; 3]) {
        let ends = self.ends();
        fn text(field: Option<&str>) -> &str {
            field.unwrap_or("")
        }
        let r = self.repo;
        if i < ends[0] {
            let t = &r.tasks[i];
            (t.id(), [text(t.str("title")), "", ""])
        } else if i < ends[1] {
            let f = &r.findings[i - ends[0]].finding;
            (f.id(), [text(f.str("title")), text(f.str("claim")), ""])
        } else if i < ends[2] {
            let l = &r.leads[i - ends[1]];
            (l.id(), [text(l.str("title")), text(l.str("hypothesis")), ""])
        } else if i < ends[3] {
            let g = &r.graveyard[i - ends[2]];
            // `summary` and `what_was_tried` only on the active baseline (#150029).
            let active = g.str("baseline").is_none_or(|b| b.is_empty() || b == r.baseline_current);
            let more = |k: &str| text(g.str(k).filter(|_| active));
            (g.id(), [text(g.str("title")), more("summary"), more("what_was_tried")])
        } else {
            let f = &self.follow_ups.0[i - ends[3]];
            (&f.id, [&f.title, &f.question, ""])
        }
    }
}

struct ExistingWork {
    /// Per text, the place of its record in `Records`, ascending, and how many words it has.
    texts: Vec<(u32, u32)>,
    /// Word, or whole normalised text, -> the texts with it: a place in `lists`.
    places: Vec<FxHashMap<u64, Range<u32>>>,
    lists: Vec<Vec<u8>>,
}

fn key(whole: bool, text: &str) -> u64 {
    let mut h = DefaultHasher::new();
    (whole, text).hash(&mut h);
    h.finish()
}

fn existing_work(repo: &RepoContent) -> Arc<ExistingWork> {
    repo.memo.get(|| ExistingWork::of(&Records { repo, follow_ups: follow_up_leads(repo) }))
}

/// Makes the index, before an import puts the content in force.
pub fn prepare_existing_work(repo: &RepoContent) {
    existing_work(repo);
}

impl ExistingWork {
    fn of(records: &Records) -> ExistingWork {
        let n = records.ends()[4];
        let mut texts = vec![];
        let mut shards: Vec<FxHashMap<u64, Packed>> = (0..SHARDS).map(|_| FxHashMap::default()).collect();
        for start in (0..n).step_by(BATCH) {
            let batch: Vec<(u32, u32, Vec<u64>)> = (start..n.min(start + BATCH)).into_par_iter().flat_map_iter(|i| {
                records.at(i).1.into_iter().map(PreparedSimilarity::new).filter(|t| !t.is_empty()).map(move |t| {
                    let keys = t.tokens().iter().map(|w| key(false, w)).chain([key(true, t.norm())]).collect();
                    (i as u32, t.tokens().len() as u32, keys)
                })
            }).collect();
            let first = texts.len() as u32;
            shards.par_iter_mut().enumerate().for_each(|(shard, lists)| {
                for (i, (_, _, keys)) in (first..).zip(&batch) {
                    keys.iter().filter(|k| (**k >> 59) as usize == shard).for_each(|k| lists.entry(*k).or_default().push(i));
                }
            });
            texts.extend(batch.into_iter().map(|(record, words, _)| (record, words)));
        }
        texts.shrink_to_fit();
        let (places, lists) = shards.into_par_iter().map(|shard| {
            let (mut places, mut lists) = (FxHashMap::with_capacity_and_hasher(shard.len(), Default::default()), vec![]);
            for (key, list) in shard {
                let start = lists.len() as u32;
                lists.extend_from_slice(&list.bytes);
                places.insert(key, start..u32::try_from(lists.len()).expect("a shard of the index is below 4 GiB"));
            }
            lists.shrink_to_fit();
            (places, lists)
        }).unzip();
        ExistingWork { texts, places, lists }
    }

    fn with(&self, key: u64) -> impl Iterator<Item = u32> {
        let shard = (key >> 59) as usize;
        self.places[shard].get(&key).into_iter().flat_map(move |at| numbers(&self.lists[shard][at.start as usize..at.end as usize]))
    }

    /// The texts that `wanted` matches, by `PreparedSimilarity::matches`.
    fn matching(&self, wanted: &PreparedSimilarity, p: &FollowUpPolicy, out: &mut Vec<u32>) {
        if wanted.is_empty() {
            return;
        }
        out.extend(self.with(key(true, wanted.norm())));
        let n = wanted.tokens().len();
        if (n as f64) < p.min_tokens {
            return;
        }
        let mut shared = vec![0u32; self.texts.len()];
        wanted.tokens().iter().for_each(|w| self.with(key(false, w)).for_each(|i| shared[i as usize] += 1));
        for (i, (&(_, m), &shared)) in (0..).zip(self.texts.iter().zip(&shared)) {
            if shared > 0 && f64::from(m) >= p.min_tokens && f64::from(shared) / (n as f64 + f64::from(m) - f64::from(shared)) >= p.similarity {
                out.push(i);
            }
        }
    }
}

/// The first of `records` that one of the texts repeats and `accept` takes.
fn first_repeated(records: &Records, wanted: &[PreparedSimilarity; 2], p: &FollowUpPolicy, among: Range<usize>, accept: impl Fn(usize) -> bool) -> Option<String> {
    let index = existing_work(records.repo);
    let mut texts = vec![];
    wanted.iter().for_each(|w| index.matching(w, p, &mut texts));
    texts.sort_unstable();
    texts.into_iter().map(|t| index.texts[t as usize].0 as usize).filter(|i| among.contains(i) && accept(*i)).find_map(|i| {
        let (id, texts) = records.at(i);
        // Two words could have one hash: the texts themselves decide.
        texts.iter().any(|t| wanted.iter().any(|w| w.matches(t, p))).then(|| id.to_owned())
    })
}

/// The first task, finding, lead, graveyard record or follow-up that repeats a question.
pub fn repeated_work(repo: &RepoContent, title: &str, question: &str, p: &FollowUpPolicy) -> Option<String> {
    let records = Records { repo, follow_ups: follow_up_leads(repo) };
    first_repeated(&records, &[title, question].map(PreparedSimilarity::new), p, 0..usize::MAX, |_| true)
}

/// The first open follow-up that repeats a question.
pub fn repeated_follow_up(repo: &RepoContent, title: &str, question: &str, p: &FollowUpPolicy) -> Option<String> {
    let records = Records { repo, follow_ups: follow_up_leads(repo) };
    let [.., start, end] = records.ends();
    first_repeated(&records, &[title, question].map(PreparedSimilarity::new), p, start..end, |i| records.follow_ups.0[i - start].state == "proposed")
}

/// What `repeated_work` and `repeated_follow_up` find, by comparing every text.
#[cfg(test)]
pub fn by_comparing_all(repo: &RepoContent, title: &str, question: &str, p: &FollowUpPolicy) -> [Option<String>; 2] {
    let (pt, pq) = (PreparedSimilarity::new(title), PreparedSimilarity::new(question));
    let hit = |t: Option<&str>| t.is_some_and(|t| !t.is_empty() && (pt.matches(t, p) || pq.matches(t, p)));
    let follow_ups = follow_up_leads(repo);
    let work = || {
        let record = repo.tasks.iter().find(|r| hit(r.str("title")))
            .or_else(|| repo.findings.iter().map(|b| &b.finding).find(|r| hit(r.str("title")) || hit(r.str("claim"))))
            .or_else(|| repo.leads.iter().find(|r| hit(r.str("title")) || hit(r.str("hypothesis"))))
            .or_else(|| repo.graveyard.iter().find(|r| {
                let active = r.str("baseline").is_none_or(|b| b.is_empty() || b == repo.baseline_current);
                hit(r.str("title")) || (active && (hit(r.str("summary")) || hit(r.str("what_was_tried"))))
            }));
        record.map(|r| r.id().to_owned()).or_else(|| follow_ups.0.iter().find(|d| hit(Some(&d.title)) || hit(Some(&d.question))).map(|d| d.id.to_string()))
    };
    [work(), follow_ups.0.iter().find(|d| d.state == "proposed" && (hit(Some(&d.title)) || hit(Some(&d.question)))).map(|d| d.id.to_string())]
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::checker::{follow_ups::follow_up_policy, model::{FindingBundle, RecordFile}, policy::Policy};
    use serde_json::{Value, json};

    /// Over records of every kind, with texts near the limit, the index finds the record that comparing all of them finds first.
    #[test]
    fn the_index_finds_what_comparing_every_text_finds() {
        let mut seed = 11_u64;
        let mut next = |n: u64| {
            seed = seed.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1_442_695_040_888_963_407);
            (seed >> 33) % n
        };
        let mut texts: Vec<String> = vec![];
        let mut text = || {
            let mut words: Vec<String> = match next(3) {
                0 | 1 if !texts.is_empty() => texts[next(texts.len() as u64) as usize].split(' ').map(str::to_owned).collect(),
                _ => (0..next(12)).map(|_| format!("word{}", next(60))).collect(),
            };
            for _ in 0..next(3) {
                if !words.is_empty() {
                    let at = next(words.len() as u64) as usize;
                    words[at] = format!("Word{}", next(60));
                }
            }
            texts.push(words.join(" "));
            texts[texts.len() - 1].clone()
        };
        let file = |data: Value| Arc::new(RecordFile { path: String::new(), data: data.into(), body: "".into() });
        let mut repo = RepoContent { baseline_current: "R2".into(), ..Default::default() };
        for i in 0..60 {
            repo.tasks.push(file(json!({ "id": format!("TASK-{i}"), "title": text() })));
            repo.findings.push(FindingBundle { dir: String::new(), evidence: vec![], finding: file(json!({ "id": format!("FND-{i}"), "title": text(), "claim": text() })), reviews: vec![], decisions: vec![], withdrawal: None });
            repo.leads.push(file(json!({ "id": format!("LEAD-{i}"), "title": text(), "hypothesis": text(), "state": "closed", "from_follow_ups": [format!("LEAD-auto-GRV-{i}-1")] })));
        }
        for i in 0..120 {
            let baseline = ["R1", "R2", ""][i % 3];
            repo.graveyard.push(file(json!({
                "id": format!("GRV-{i}"), "title": text(), "summary": text(), "what_was_tried": text(), "baseline": baseline, "created": "2026-12-01",
                "follow_ups": [{ "title": text(), "question": text() }],
            })));
        }
        let mut found = [0, 0];
        for similarity in [0.5, 0.8, 1.0] {
            let p = FollowUpPolicy { similarity, min_tokens: 3.0, ..follow_up_policy(&Policy::default()) };
            for _ in 0..300 {
                let (title, question) = (text(), text());
                let expected = by_comparing_all(&repo, &title, &question, &p);
                assert_eq!([repeated_work(&repo, &title, &question, &p), repeated_follow_up(&repo, &title, &question, &p)], expected, "{similarity} {title:?} {question:?}");
                (0..2).for_each(|i| found[i] += usize::from(expected[i].is_some()));
            }
        }
        assert!(found.iter().all(|n| (100..900).contains(n)), "{found:?}");
    }
}
