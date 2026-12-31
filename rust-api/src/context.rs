//! The application and one request's view of it.
//!
//! - `App` lives as long as the process: configuration, the content in force, outbound dependencies and everything
//!   TypeScript keeps in module variables or closures.
//! - `Ctx` lives as long as one request (or one background job): the content as it was when the request began, and the
//!   database connection it holds. Handlers take `&Ctx` where TypeScript takes `ctx`.
use crate::{
    app::SnapshotCache, checker::{loader, minisign::MinisignKey, model::{GovernanceRoster, RepoContent}, policy::Policy}, db::Db, http_boundary::WAITS, js, latch::Latch, ratelimit::{RateLimiter, WorkBudgets}, snapshot_service::SnapshotService,
    util::{ApiError, Category, Error, Ms, Res, base64url, hex},
};
use parking_lot::{Condvar, Mutex, RwLock};
use serde::Deserialize;
use serde_json::Value;
use std::{any::{Any, TypeId}, cell::RefCell, collections::HashMap, rc::Rc, sync::{Arc, OnceLock, Weak}, thread::ThreadId, time::Instant};

#[derive(Clone, Debug, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct ApiConfig {
    pub site_origin: String,
    pub api_base: String,
    pub protocol_version: String,
    pub content_repo: String,
    /// File name of the eligibility exception issue form in .github/ISSUE_TEMPLATE/ (ADR 0019).
    pub exception_template: String,
    /// Isolated-runner jobs per identity per UTC day (ADR 4006).
    pub job_quota_per_day: i64,
    /// Maintainer browser sign-in freshness for admin mutations (01 §6.1).
    pub maintainer_fresh_minutes: i64,
    /// Lifetime of an orchestrator per-run credential.
    pub orchestrator_run_minutes: i64,
    pub minisign_pubkey: Option<String>,
    /// Protocol signing keys from protocol/signing-keys.json (ADR 0028); minisign_pubkey is added if missing.
    pub minisign_keys: Vec<MinisignKey>,
    /// Serve POST /api/v1/admin/control and GET /api/v1/admin/controls over HTTP (ADR 0030).
    pub admin_http_controls: bool,
    /// Runner fleet attestation mode: `"quarantine"` (default) records & displays attestations without auto-clearing
    /// `prover-verified` or `unverified_execution` provisional gates; `"live"` enables automatic closed-loop clearance.
    pub runner_fleet_mode: String,
}

impl Default for ApiConfig {
    fn default() -> ApiConfig {
        ApiConfig {
            site_origin: "https://shrincs.review".into(),
            api_base: "https://shrincs.review/api/v1".into(),
            protocol_version: "0.3.10".into(),
            content_repo: "shrincsnet/shrincs.review".into(),
            exception_template: "eligibility-exception.yml".into(),
            job_quota_per_day: 5,
            maintainer_fresh_minutes: 15,
            orchestrator_run_minutes: 60,
            minisign_pubkey: None,
            minisign_keys: vec![],
            admin_http_controls: false,
            runner_fleet_mode: "quarantine".into(),
        }
    }
}

#[derive(Clone, Debug, Default, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct ApiSecrets {
    /// Core-tier shared HMAC key for /internal/* (03 §2.3 A).
    pub internal_hmac_key: String,
    /// Optional LLM-tier HMAC key for auto-reviewer and orchestrator.
    pub internal_hmac_key_llm: Option<String>,
    /// Optional Mirror-tier HMAC key for mirror-feedback-translator and mirror-sync.
    pub internal_hmac_key_mirror: Option<String>,
    /// Key for keyed hashes of source addresses (REQ-1318).
    pub address_hash_key: String,
    /// Key signing requests queued for the bot (accept-answer, REQ-1005).
    pub bot_request_key: String,
}

/// Which optional parts are wired, and the settings of automatic review.
#[derive(Clone, Debug, Default, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct Flags {
    /// `{ functionName, model, limits, maxInFlight }`, or None when automatic review is off.
    pub auto_review: Option<Value>,
    pub auto_review_gate: bool,
    /// Why `issue_filer` is off: "disabled" | "unconfigured".
    pub issue_filer_absence: Option<String>,
    pub issue_filer: bool,
    /// Whether the issue filer has the optional `searchOpenIssues`. The real one has; a trace does not say.
    pub issue_filer_searches_labels: bool,
    pub content_sync: bool,
    pub pull_reader: bool,
    /// ISO time of the start of the process.
    pub started_at: String,
}

/// What a content sync replaces as one unit.
#[derive(Clone)]
pub struct Content {
    pub policy: Arc<Policy>,
    pub governance: Arc<GovernanceRoster>,
    /// Last imported checkout of main (work packets embed subject files from it).
    pub repo: Option<Arc<RepoContent>>,
    pub repo_root: Arc<str>,
}

/// Frees replaced content on a thread of its own. The last reference to a checkout's records takes a second or more to free
/// (4 GB of them in production), and whoever puts new content in force holds the writer meanwhile.
fn drop_later(old: Content) {
    if let Err(e) = std::thread::Builder::new().name("content-drop".into()).spawn(move || drop(old)) {
        // The closure, and the content in it, is freed here.
        drop(e);
    }
}

/// Guard for a heavy background job (`App::heavy_job`), recording memory watch metrics and MCP corpus rebuild state.
#[must_use = "the job ends when it is dropped"]
pub struct HeavyJob {
    _inner: crate::memory_watch::HeavyJob,
    mcp: Option<Arc<Mutex<McpHealthState>>>,
}

impl Drop for HeavyJob {
    fn drop(&mut self) {
        if let Some(mcp) = &self.mcp {
            let mut state = mcp.lock();
            state.active_rebuilds = state.active_rebuilds.saturating_sub(1);
            if state.active_rebuilds == 0 {
                state.rebuild_since = None;
            }
        }
    }
}

/// A heavy background job's turn (`App::heavy_turn`), until dropped.
#[must_use = "the turn ends when it is dropped"]
pub struct HeavyTurn {
    // Dropped first: the job's end is recorded before the next job can start.
    _job: HeavyJob,
    _permit: Option<tokio::sync::OwnedSemaphorePermit>,
}

/// The clock and the random sources. The replay answers all three from the trace.
pub trait Host: Send + Sync {
    fn now(&self) -> Ms;
    /// `Math.random()`: dispatch choice and jitter.
    fn random(&self) -> f64;
    /// `crypto.randomBytes(n)`.
    fn random_bytes(&self, n: usize) -> Vec<u8>;
    /// `process.memoryUsage()` for the live status.
    fn memory(&self) -> Memory {
        Memory::of_process()
    }
}

/// Bytes: resident memory, heap in use, and heap. Rust has no JavaScript heap: both heap values are the anonymous resident memory.
#[derive(Clone, Copy, Debug, Default)]
pub struct Memory {
    pub rss: f64,
    pub heap_used: f64,
    pub heap_total: f64,
}

impl Memory {
    fn of_process() -> Memory {
        let status = std::fs::read_to_string("/proc/self/status").unwrap_or_default();
        let field = |name: &str| status.lines().find_map(|l| l.strip_prefix(name)?.trim().strip_suffix(" kB")?.parse::<f64>().ok()).unwrap_or(0.0) * 1024.0;
        Memory { rss: field("VmRSS:"), heap_used: field("RssAnon:"), heap_total: field("RssAnon:") }
    }
}

/// A failed outbound call.
pub enum CallError {
    /// The dependency threw an `ApiError`.
    Api(ApiError),
    /// Any other error, with its own fields: `{ name, message, code, $metadata, ... }`.
    /// Leave out `message` when a field of the error could not be read: the caller must not guess what it means.
    Other(Value),
    /// No answer came while the caller was willing to wait.
    Pending,
    /// The server has no client for this dependency yet.
    NotPorted(&'static str),
}

/// Everything outside the process: `dep` and `function` are the names in the TypeScript interfaces (`github`
/// `fetchViewer`). Arguments and result are JSON as in the recording of tests/replay; dates are ISO strings. Typed wrappers live beside the
/// code that uses them (github.rs).
pub trait Outbound: Send + Sync {
    fn call(&self, dep: &str, function: &str, args: &[Value]) -> Result<Value, CallError>;
    /// The same with a time after which the caller has no use for an answer: the client then gives `CallError::Pending`.
    fn call_until(&self, dep: &str, function: &str, args: &[Value], _deadline: Instant) -> Result<Value, CallError> {
        self.call(dep, function, args)
    }
}

/// Reads a content checkout. The server reads the disk (`DiskLoader`); the replay serves what the recorded step loaded.
pub trait Loader: Send + Sync {
    fn repo(&self, root: &str) -> Res<Arc<RepoContent>>;
    fn governance(&self, root: &str) -> Res<Arc<GovernanceRoster>>;
    fn policy(&self, root: &str) -> Res<Arc<Policy>>;
}

pub struct DiskLoader;
impl Loader for DiskLoader {
    fn repo(&self, root: &str) -> Res<Arc<RepoContent>> {
        loader::load_repo(root.as_ref()).map(Arc::new).map_err(Error::Internal)
    }
    fn governance(&self, root: &str) -> Res<Arc<GovernanceRoster>> {
        loader::load_governance(root.as_ref()).map(Arc::new).map_err(Error::Internal)
    }
    fn policy(&self, root: &str) -> Res<Arc<Policy>> {
        loader::load_policy(root.as_ref()).map(Arc::new).map_err(Error::Internal)
    }
}

enum SlotState {
    Empty,
    Building(ThreadId),
    Ready(Arc<dyn Any + Send + Sync>),
}

struct Slot {
    state: Mutex<SlotState>,
    ready: Condvar,
}

impl Default for Slot {
    fn default() -> Self {
        Self { state: Mutex::new(SlotState::Empty), ready: Condvar::new() }
    }
}

/// Values kept per type: the counterpart of the `WeakMap` caches. Wrap `T` in a type of your module, so that two modules
/// never share an entry.
#[derive(Default)]
pub struct Memo {
    slots: Mutex<HashMap<TypeId, Arc<Slot>>>,
}

impl Memo {
    fn slot_for(&self, id: TypeId) -> Arc<Slot> {
        self.slots.lock().entry(id).or_default().clone()
    }

    /// The value of type `T`, made once on first use (single-flight across threads). `make` runs without any lock,
    /// so it may use other entries. Same-thread same-type recursion returns an uncached value instead of deadlocking.
    pub fn get<T: Send + Sync + 'static>(&self, make: impl FnOnce() -> T) -> Arc<T> {
        self.try_get(|| Ok(make())).expect("infallible Memo::get builder")
    }

    /// Fallible single-flight version of [`Memo::get`]. Errors and panics are never cached, and wake waiting threads.
    pub fn try_get<T: Send + Sync + 'static>(&self, make: impl FnOnce() -> Res<T>) -> Res<Arc<T>> {
        struct BuildGuard<'a> {
            slot: &'a Slot,
            me: ThreadId,
            armed: bool,
        }
        impl Drop for BuildGuard<'_> {
            fn drop(&mut self) {
                if !self.armed {
                    return;
                }
                let mut guard = self.slot.state.lock();
                if matches!(&*guard, SlotState::Building(owner) if *owner == self.me) {
                    *guard = SlotState::Empty;
                    self.slot.ready.notify_all();
                }
            }
        }

        let slot = self.slot_for(TypeId::of::<T>());
        let me = std::thread::current().id();
        {
            let mut guard = slot.state.lock();
            loop {
                match &*guard {
                    SlotState::Ready(v) => {
                        let v = v.clone();
                        drop(guard);
                        return Ok(v.downcast().unwrap());
                    }
                    SlotState::Building(owner) if *owner == me => {
                        // Same-thread same-type recursion: compute uncached outside the lock to prevent deadlock.
                        drop(guard);
                        return Ok(Arc::new(make()?));
                    }
                    SlotState::Building(_) => {
                        slot.ready.wait(&mut guard);
                    }
                    SlotState::Empty => {
                        *guard = SlotState::Building(me);
                        break;
                    }
                }
            }
        }
        let mut build_guard = BuildGuard { slot: &slot, me, armed: true };
        let built: Arc<dyn Any + Send + Sync> = Arc::new(make()?);
        let winner = {
            let mut guard = slot.state.lock();
            build_guard.armed = false;
            match &*guard {
                SlotState::Ready(existing) => existing.clone(),
                _ => {
                    *guard = SlotState::Ready(built.clone());
                    slot.ready.notify_all();
                    built.clone()
                }
            }
        };
        drop(built);
        Ok(winner.downcast().unwrap())
    }

    /// The value if it was made or set before. Never blocks while another thread is building.
    pub fn peek<T: Send + Sync + 'static>(&self) -> Option<Arc<T>> {
        let slot = self.slots.lock().get(&TypeId::of::<T>()).cloned()?;
        let guard = slot.state.lock();
        match &*guard {
            SlotState::Ready(v) => Some(v.clone().downcast().unwrap()),
            SlotState::Empty | SlotState::Building(_) => None,
        }
    }

    /// Lets go of a value that is needed no more. It is made again if somebody asks for it after all.
    pub fn forget<T: Send + Sync + 'static>(&self) {
        let slot = self.slots.lock().remove(&TypeId::of::<T>());
        drop(slot);
    }

    pub fn set<T: Send + Sync + 'static>(&self, v: T) {
        let slot = self.slot_for(TypeId::of::<T>());
        let next = SlotState::Ready(Arc::new(v));
        let old = {
            let mut guard = slot.state.lock();
            let prev = std::mem::replace(&mut *guard, next);
            slot.ready.notify_all();
            prev
        };
        drop(old);
    }
}

/// Values that contexts on several threads make once, when all of them see the same state at the same instant: whoever needs one first
/// reads it, and the others wait. A context has it in its `memo`.
#[derive(Clone, Default)]
pub struct Together(Arc<Memo>);
struct Once<T>(Mutex<Option<Arc<T>>>);

/// How new content and its rows come into force together for readers, although COMMIT takes the time of a disk write and nobody
/// waits for it: the new content is announced before COMMIT, with a row that only its transaction writes. A reader that begins
/// meanwhile looks for that row.
#[derive(Default)]
struct Publication {
    /// Counts the changes of `App::content` made here.
    generation: u64,
    /// The content whose COMMIT is under way, and the `seq` of its `content.sync` audit entry.
    next: Option<(Content, i64)>,
}

pub struct App {
    pub host: Box<dyn Host>,
    pub outbound: Box<dyn Outbound>,
    pub loader: Box<dyn Loader>,
    pub config: RwLock<Arc<ApiConfig>>,
    pub secrets: RwLock<Arc<ApiSecrets>>,
    pub flags: RwLock<Arc<Flags>>,
    pub content: RwLock<Content>,
    publication: Mutex<Publication>,
    /// Buckets of signed-in people and sign-in, shared by HTTP and MCP.
    pub limiter: Mutex<RateLimiter>,
    /// Buckets of addresses.
    pub ip_limiter: Mutex<RateLimiter>,
    /// Anonymous MCP working-time allowances, bounded and keyed by caller address.
    pub mcp_work: Mutex<WorkBudgets>,
    pub cache: Mutex<SnapshotCache>,
    write_overload: Mutex<WriteOverloadState>,
    write_errors: Mutex<WriteErrorState>,
    mcp_health: Arc<Mutex<McpHealthState>>,
    turns: OnceLock<Weak<crate::turns::Turns>>,
    /// How long each kind of work held the writer, and how long HTTP writes waited for it, over the last five minutes.
    writer_holds: Mutex<WriterHolds>,
    /// Memory around heavy jobs (`memory_watch`). Set by the server only.
    pub(crate) memory_watch: OnceLock<Arc<crate::memory_watch::MemoryWatch>>,
    /// One permit: heavy jobs take turns (`heavy_turn`).
    heavy: Arc<tokio::sync::Semaphore>,
    /// Set when snapshots are built beside the requests (`readWorkers`), as in production.
    pub snapshots: OnceLock<SnapshotService>,
    /// State of one module, by type: `ctx.app.state.get(|| Mutex::new(Replays::default()))`.
    pub state: Memo,
}

const OVERLOAD_RING_SECS: usize = 300;

#[derive(Clone, Copy, Debug)]
pub(crate) struct WriteOverloadStats {
    pub since: Option<Ms>,
    pub until: Option<Ms>,
    pub refusals: u64,
    pub refusals_1m: u64,
    pub refusals_5m: u64,
    pub retry_after: f64,
    pub waiting: usize,
    pub saturated: bool,
}

impl WriteOverloadStats {
    /// True when an active refusal burst meets the incident threshold so component state and `incidents` agree (#128844).
    pub(crate) fn is_degraded(&self) -> bool {
        self.since.is_some() && (self.refusals >= 2 || self.refusals_5m >= 3 || self.saturated)
    }
}

#[derive(Clone, Copy, Debug)]
pub(crate) struct WriteErrorStats {
    pub since: Option<Ms>,
    pub until: Option<Ms>,
    pub errors: u64,
    pub errors_1m: u64,
    pub errors_5m: u64,
}

impl WriteErrorStats {
    /// True when a sustained burst of write-path HTTP 503 `internal-error` responses is active (#130237).
    pub(crate) fn is_degraded(&self) -> bool {
        self.since.is_some() && (self.errors >= 2 || self.errors_5m >= 3)
    }
}

#[derive(Clone, Copy, Debug)]
pub(crate) struct McpHealthStats {
    pub rebuilding: bool,
    pub rebuild_since: Option<Ms>,
    pub rebuild_gen: u64,
    pub still_building_since: Option<Ms>,
    pub still_building_until: Option<Ms>,
    pub still_building: u64,
    pub still_building_1m: u64,
    pub still_building_5m: u64,
}

impl McpHealthStats {
    /// True while an MCP corpus rebuild is active or recent `still-building` refusals are ongoing (#169297).
    pub(crate) fn is_degraded(&self) -> bool {
        self.rebuilding || self.still_building_since.is_some()
    }
}

struct WriteBurst {
    since: Ms,
    until: Ms,
    refusals: u64,
    retry_after: f64,
}

struct TimedBurst {
    since: Ms,
    until: Ms,
    count: u64,
}

struct RingCounter {
    buckets: [u32; OVERLOAD_RING_SECS],
    last_sec: i64,
    initialized: bool,
}

impl Default for RingCounter {
    fn default() -> Self {
        Self { buckets: [0; OVERLOAD_RING_SECS], last_sec: 0, initialized: false }
    }
}

impl RingCounter {
    fn advance(&mut self, sec: i64) {
        if !self.initialized {
            self.last_sec = sec;
            self.initialized = true;
            return;
        }
        if sec < self.last_sec {
            self.buckets = [0; OVERLOAD_RING_SECS];
            self.last_sec = sec;
            return;
        }
        let delta = sec - self.last_sec;
        if delta >= OVERLOAD_RING_SECS as i64 {
            self.buckets = [0; OVERLOAD_RING_SECS];
        } else if delta > 0 {
            for step in 1..=delta {
                let idx = (self.last_sec + step).rem_euclid(OVERLOAD_RING_SECS as i64) as usize;
                self.buckets[idx] = 0;
            }
        }
        self.last_sec = sec;
    }

    fn record(&mut self, sec: i64) {
        self.advance(sec);
        let idx = sec.rem_euclid(OVERLOAD_RING_SECS as i64) as usize;
        self.buckets[idx] = self.buckets[idx].saturating_add(1);
    }

    fn sum_window(&self, sec: i64, window_secs: usize) -> u64 {
        if !self.initialized || sec < self.last_sec {
            return 0;
        }
        let delta = sec - self.last_sec;
        if delta >= window_secs as i64 {
            return 0;
        }
        let valid = window_secs - delta as usize;
        let mut total = 0u64;
        for offset in 0..valid {
            let idx = (self.last_sec - offset as i64).rem_euclid(OVERLOAD_RING_SECS as i64) as usize;
            total += u64::from(self.buckets[idx]);
        }
        total
    }
}

#[derive(Default)]
struct WriteOverloadState {
    active: Option<WriteBurst>,
    ring: RingCounter,
    /// The refusals of the last day by class and reason. `ring` and `active` forget them after five minutes and 30 s.
    day: Ring<ByKey<Refused>, DAY_MINUTES>,
}

#[derive(Default)]
struct WriteErrorState {
    active: Option<TimedBurst>,
    ring: RingCounter,
}

#[derive(Default)]
struct McpHealthState {
    active_rebuilds: usize,
    rebuild_since: Option<Ms>,
    rebuild_gen: u64,
    still_building: Option<TimedBurst>,
    ring: RingCounter,
}

const HOLD_RING_SECS: usize = 300;
/// Labels shown per window in `writer_hold_stats`, largest total first.
const WRITER_TOP: usize = 12;

/// Holds of one label: how many, how long in all, and the longest.
#[derive(Clone, Copy, Default, Debug, PartialEq, Eq)]
pub(crate) struct HoldAgg {
    pub count: u64,
    pub total_ms: u64,
    pub max_ms: u64,
}

impl HoldAgg {
    fn add(&mut self, ms: u64) {
        self.count += 1;
        self.total_ms = self.total_ms.saturating_add(ms);
        self.max_ms = self.max_ms.max(ms);
    }

    fn merge(&mut self, o: &HoldAgg) {
        self.count += o.count;
        self.total_ms = self.total_ms.saturating_add(o.total_ms);
        self.max_ms = self.max_ms.max(o.max_ms);
    }

    /// The `n` labels with the most time, as a JSON list (an object would lose the order).
    fn top(all: &[(String, HoldAgg)], n: usize) -> Value {
        all.iter().take(n).map(|(label, a)| serde_json::json!({ "label": label, "count": a.count, "total_ms": a.total_ms, "max_ms": a.max_ms })).collect()
    }
}

/// Per-second buckets of holds by label, oldest first, for the last `HOLD_RING_SECS` seconds.
#[derive(Default)]
pub(crate) struct HoldRing {
    buckets: std::collections::VecDeque<(i64, HashMap<String, HoldAgg>)>,
}

impl HoldRing {
    pub(crate) fn add(&mut self, sec: i64, label: String, ms: u64) {
        // A clock that moved back (tests) starts over.
        if self.buckets.back().is_some_and(|(s, _)| *s > sec) {
            self.buckets.clear();
        }
        if self.buckets.back().is_none_or(|(s, _)| *s != sec) {
            self.buckets.push_back((sec, HashMap::new()));
        }
        if let Some((_, b)) = self.buckets.back_mut() {
            b.entry(label).or_default().add(ms);
        }
        self.prune(sec);
    }

    pub(crate) fn prune(&mut self, sec: i64) {
        while self.buckets.front().is_some_and(|(s, _)| *s <= sec - HOLD_RING_SECS as i64) {
            self.buckets.pop_front();
        }
    }

    pub(crate) fn is_empty(&self) -> bool {
        self.buckets.is_empty()
    }

    /// Totals by label over the last `secs` seconds up to `sec`, most total time first, then by label.
    pub(crate) fn window(&self, sec: i64, secs: usize) -> Vec<(String, HoldAgg)> {
        let mut by: HashMap<&str, HoldAgg> = HashMap::new();
        for (_, b) in self.buckets.iter().filter(|(s, _)| *s > sec - secs as i64 && *s <= sec) {
            for (label, a) in b {
                by.entry(label.as_str()).or_default().merge(a);
            }
        }
        let mut out: Vec<(String, HoldAgg)> = by.into_iter().map(|(l, a)| (l.to_owned(), a)).collect();
        out.sort_by(|a, b| b.1.total_ms.cmp(&a.1.total_ms).then_with(|| a.0.cmp(&b.0)));
        out
    }
}

/// Buckets of one time unit each (a second, a minute), oldest first, for the last `KEEP` units. A unit in which nothing happened
/// has none.
pub(crate) struct Ring<B, const KEEP: usize> {
    buckets: std::collections::VecDeque<(i64, B)>,
}

impl<B, const KEEP: usize> Default for Ring<B, KEEP> {
    fn default() -> Self {
        Ring { buckets: Default::default() }
    }
}

impl<B: Default, const KEEP: usize> Ring<B, KEEP> {
    /// The bucket of unit `t`, for something that happened in it.
    pub(crate) fn at(&mut self, t: i64) -> &mut B {
        // A clock that moved back (tests) starts over.
        if self.buckets.back().is_some_and(|(u, _)| *u > t) {
            self.buckets.clear();
        }
        while self.buckets.front().is_some_and(|(u, _)| *u <= t - KEEP as i64) {
            self.buckets.pop_front();
        }
        if self.buckets.back().is_none_or(|(u, _)| *u != t) {
            self.buckets.push_back((t, B::default()));
        }
        &mut self.buckets.back_mut().expect("the bucket of this unit").1
    }

    /// The buckets of the last `units` up to `t`.
    pub(crate) fn last(&self, t: i64, units: usize) -> impl Iterator<Item = &B> {
        self.buckets.iter().filter(move |(u, _)| *u > t - units as i64 && *u <= t).map(|(_, b)| b)
    }
}

/// One time an Assign request took the writer.
#[derive(Clone, Copy, Debug)]
pub(crate) struct AssignRound {
    /// How long it waited for its turn and the writer in this round.
    pub turn_ms: u64,
    /// How long it waited before this round for `prepare` (the knowledge atlas), with the writer given back. None in its first round.
    pub prepare_ms: Option<u64>,
}

/// What Assign requests waited for: the writer, or the atlas. `waits` cannot tell: it has one entry for each round with the time
/// since admission, so its count is the rounds, and its total has the wait of a first round again in every later one.
#[derive(Clone, Copy, Default, Debug, PartialEq, Eq)]
pub(crate) struct AssignAgg {
    /// Requests that took the writer for the first time.
    pub requests: u64,
    /// The wait for the turn and the writer, of each round: its count is the rounds.
    pub turn: HoldAgg,
    /// The wait for `prepare`, of each round after a first.
    pub prepare: HoldAgg,
}

impl AssignAgg {
    fn add(&mut self, r: AssignRound) {
        self.turn.add(r.turn_ms);
        match r.prepare_ms {
            Some(ms) => self.prepare.add(ms),
            None => self.requests += 1,
        }
    }

    fn merge(&mut self, o: &AssignAgg) {
        self.requests += o.requests;
        self.turn.merge(&o.turn);
        self.prepare.merge(&o.prepare);
    }

    fn to_json(self) -> Value {
        serde_json::json!({
            "requests": self.requests,
            "rounds": self.turn.count,
            "turn_wait": { "total_ms": self.turn.total_ms, "max_ms": self.turn.max_ms },
            "prepare_wait": { "count": self.prepare.count, "total_ms": self.prepare.total_ms, "max_ms": self.prepare.max_ms },
        })
    }
}

/// How often, how long in all and the longest, by key. The keys are few (the causes of an atlas build, the reasons of a refusal).
pub(crate) struct ByKey<K>(Vec<(K, HoldAgg)>);

impl<K> Default for ByKey<K> {
    fn default() -> Self {
        ByKey(Vec::new())
    }
}

impl<K: Copy + PartialEq> ByKey<K> {
    /// One more of `key`, which took `ms`.
    pub(crate) fn note(&mut self, key: K, ms: u64) {
        self.add(key, &HoldAgg { count: 1, total_ms: ms, max_ms: ms });
    }

    fn add(&mut self, key: K, a: &HoldAgg) {
        match self.0.iter_mut().find(|(k, _)| *k == key) {
            Some((_, kept)) => kept.merge(a),
            None => self.0.push((key, *a)),
        }
    }

    /// The sum of `buckets`, the most frequent key first. `label` orders keys that are as frequent.
    pub(crate) fn sum<'a, L: Ord>(buckets: impl Iterator<Item = &'a ByKey<K>>, label: impl Fn(&K) -> L) -> Vec<(K, HoldAgg)>
    where
        K: 'a,
    {
        let mut all = ByKey::default();
        for b in buckets {
            for (key, a) in &b.0 {
                all.add(*key, a);
            }
        }
        all.0.sort_by(|a, b| b.1.count.cmp(&a.1.count).then_with(|| label(&a.0).cmp(&label(&b.0))));
        all.0
    }
}

/// A day of minutes: for what happens too seldom to read from five minutes.
const DAY_MINUTES: usize = 24 * 60;
/// The class of a refused write, if it had one, and the reason (`App::record_write_refusal_of`).
type Refused = (Option<crate::turns::Class>, &'static str);

/// `{ "1h": [...], "24h": [...] }` of what `ring` counted up to minute `min`, with each entry made by `entry`.
fn hour_and_day<K: Copy + PartialEq, L: Ord>(ring: &Ring<ByKey<K>, DAY_MINUTES>, min: i64, label: impl Fn(&K) -> L, entry: impl Fn(&K, &HoldAgg) -> Value) -> Value {
    let list = |minutes: usize| ByKey::sum(ring.last(min, minutes), &label).iter().map(|(k, a)| entry(k, a)).collect::<Value>();
    serde_json::json!({ "1h": list(60), "24h": list(DAY_MINUTES) })
}

#[derive(Default)]
struct WriterHolds {
    holds: HoldRing,
    waits: HoldRing,
    /// What the Assign requests among `waits` waited for.
    assign: Ring<AssignAgg, HOLD_RING_SECS>,
    /// Builds of the knowledge atlas for work packets, by cause.
    atlas: Ring<ByKey<&'static str>, DAY_MINUTES>,
}

impl App {
    pub fn new(host: Box<dyn Host>, outbound: Box<dyn Outbound>, loader: Box<dyn Loader>, config: ApiConfig, secrets: ApiSecrets, flags: Flags, content: Content) -> App {
        App {
            host, outbound, loader, config: RwLock::new(config.into()), secrets: RwLock::new(secrets.into()), flags: RwLock::new(flags.into()), content: RwLock::new(content), publication: Mutex::default(),
            limiter: Default::default(), ip_limiter: Default::default(), mcp_work: Default::default(), cache: Default::default(), snapshots: OnceLock::new(), state: Memo::default(),
            write_overload: Mutex::default(), write_errors: Mutex::default(), mcp_health: Arc::new(Mutex::default()), turns: OnceLock::new(), writer_holds: Mutex::default(), memory_watch: OnceLock::new(),
            heavy: Arc::new(tokio::sync::Semaphore::new(1)),
        }
    }

    pub(crate) fn attach_turns(&self, turns: &Arc<crate::turns::Turns>) {
        let _ = self.turns.set(Arc::downgrade(turns));
    }

    /// Runs an outbound call without holding any SQLite connection (used for pre-writer GitHub device-flow starts, #131707).
    pub fn call_outbound(&self, dep: &str, function: &str, args: &[Value]) -> Res<Value> {
        self.outbound.call(dep, function, args).map_err(|e| match e {
            CallError::Api(e) => e.into(),
            CallError::Other(_) | CallError::Pending => ApiError::new(Category::Unavailable, "internal-error").into(),
            CallError::NotPorted(what) => Error::NotPorted(what),
        })
    }

    /// Records `job` in the memory watch until the guard drops: when it ran, and how high the resident memory went meanwhile.
    /// Also tracks active MCP corpus rebuilds (`mcp-corpus` / `mcp-corpus-beside`) for `/api/v1/status` observability (#169297).
    pub fn heavy_job(&self, job: &'static str) -> HeavyJob {
        let inner = crate::memory_watch::HeavyJob::start(self.memory_watch.get(), job);
        let mcp = if matches!(job, "mcp-corpus" | "mcp-corpus-beside") {
            let now = self.host.now();
            let mut state = self.mcp_health.lock();
            state.active_rebuilds = state.active_rebuilds.saturating_add(1);
            state.rebuild_since.get_or_insert(now);
            state.rebuild_gen = state.rebuild_gen.saturating_add(1);
            Some(self.mcp_health.clone())
        } else {
            None
        };
        HeavyJob { _inner: inner, mcp }
    }

    /// Waits for the turn of a heavy background job: content sync, export and snapshot builds each add several GB of
    /// resident memory for a minute or two, and the memory cgroup kills the API (`MemoryMax=24G`) when some of them overlap.
    /// The job is recorded in the memory watch while it has the turn.
    pub async fn heavy_turn(&self, job: &'static str) -> HeavyTurn {
        // The semaphore is never closed, so the permit is always there.
        let permit = self.heavy.clone().acquire_owned().await.ok();
        HeavyTurn { _job: self.heavy_job(job), _permit: permit }
    }

    /// The turn, if no other heavy job has it.
    pub fn try_heavy_turn(&self, job: &'static str) -> Option<HeavyTurn> {
        let permit = self.heavy.clone().try_acquire_owned().ok()?;
        Some(HeavyTurn { _job: self.heavy_job(job), _permit: Some(permit) })
    }

    /// For a thread outside the runtime: asks again every 250 ms until it has the turn, or until `give_up`.
    pub fn heavy_turn_blocking(&self, job: &'static str, mut give_up: impl FnMut() -> bool) -> Option<HeavyTurn> {
        loop {
            if let Some(turn) = self.try_heavy_turn(job) {
                return Some(turn);
            }
            if give_up() {
                return None;
            }
            std::thread::sleep(std::time::Duration::from_millis(250));
        }
    }

    /// One hold of the writer by `job` (a background job, a content-sync step, or `http:<METHOD> <route>`), in milliseconds.
    pub(crate) fn note_writer_hold(&self, job: impl Into<String>, ms: u64) {
        let sec = self.host.now().div_euclid(1_000);
        self.writer_holds.lock().holds.add(sec, job.into(), ms);
    }

    /// How long an HTTP write of `class` waited for the writer before it held it (or gave up), in milliseconds, counted from its
    /// admission. `round`: for an Assign request that holds it now, what it waited for since its last round.
    pub(crate) fn note_writer_wait(&self, class: &'static str, ms: u64, round: Option<AssignRound>) {
        let sec = self.host.now().div_euclid(1_000);
        let mut w = self.writer_holds.lock();
        w.waits.add(sec, class.to_owned(), ms);
        if let Some(round) = round {
            w.assign.at(sec).add(round);
        }
    }

    /// One build of the knowledge atlas for work packets: why the one kept did not serve (`atlas_cache`), and how long it took.
    pub(crate) fn note_atlas_build(&self, cause: &'static str, ms: u64) {
        let min = self.host.now().div_euclid(60_000);
        self.writer_holds.lock().atlas.at(min).note(cause, ms);
    }

    /// The builds of the knowledge atlas for work packets over the last hour and day, by cause, the most frequent first. An Assign
    /// request that finds the atlas out of date waits for the build with the writer given back (`AssignAgg::prepare`). They are
    /// counted since the process started.
    pub fn atlas_build_stats(&self) -> Value {
        let min = self.host.now().div_euclid(60_000);
        let w = self.writer_holds.lock();
        hour_and_day(&w.atlas, min, |cause| *cause, |cause, a| serde_json::json!({ "cause": cause, "count": a.count, "total_ms": a.total_ms, "max_ms": a.max_ms }))
    }

    /// The writer's holds and waits over the last minute and five minutes, and what the Assign requests among the waits waited for
    /// (`AssignAgg`). None when nothing was recorded in five minutes (always so outside the server: replay and the in-process tests
    /// answer requests without it).
    pub(crate) fn writer_hold_stats(&self) -> Option<Value> {
        let sec = self.host.now().div_euclid(1_000);
        let mut w = self.writer_holds.lock();
        w.holds.prune(sec);
        w.waits.prune(sec);
        if w.holds.is_empty() && w.waits.is_empty() {
            return None;
        }
        let (h1, h5, w1, w5) = (w.holds.window(sec, 60), w.holds.window(sec, HOLD_RING_SECS), w.waits.window(sec, 60), w.waits.window(sec, HOLD_RING_SECS));
        let assign = |secs: usize| w.assign.last(sec, secs).fold(AssignAgg::default(), |mut all, a| { all.merge(a); all });
        let (a1, a5) = (assign(60), assign(HOLD_RING_SECS));
        drop(w);
        let busy = |t: &[(String, HoldAgg)], secs: u64| {
            let ms: u64 = t.iter().map(|(_, a)| a.total_ms).sum();
            js::num(js::round(ms as f64 / (secs as f64 * 10.0) * 10.0) / 10.0)
        };
        let busy_1m = busy(&h1, 60);
        let busy_5m = busy(&h5, HOLD_RING_SECS as u64);
        Some(serde_json::json!({
            "busy_pct_1m": busy_1m,
            "busy_pct_5m": busy_5m,
            "holds_1m": HoldAgg::top(&h1, WRITER_TOP),
            "holds_5m": HoldAgg::top(&h5, WRITER_TOP),
            "waits_1m": HoldAgg::top(&w1, WRITER_TOP),
            "waits_5m": HoldAgg::top(&w5, WRITER_TOP),
            "assign_1m": a1.to_json(),
            "assign_5m": a5.to_json(),
        }))
    }

    pub fn record_write_refusal(&self, saturated: bool, waiting: usize) -> (u64, f64) {
        self.record_write_refusal_of(None, "unspecified", saturated, waiting)
    }

    /// `record_write_refusal` by a caller that knows the class of the write, if it has one yet, and why it is refused. Both are
    /// kept for a day (`write_refusal_history`). The reasons are those of `Server::busy`, "regain" (a handler gave the writer back
    /// for a call to the outside and did not get it again in time) and "sqlite-busy" (SQLite itself was locked).
    pub(crate) fn record_write_refusal_of(&self, class: Option<crate::turns::Class>, reason: &'static str, saturated: bool, waiting: usize) -> (u64, f64) {
        let now = self.host.now();
        let sec = now.div_euclid(1_000);
        let mut overload = self.write_overload.lock();
        overload.ring.record(sec);
        overload.day.at(now.div_euclid(60_000)).note((class, reason), 0);
        let until = now + 2 * crate::app::CACHE_MS;
        let refusals = match overload.active.as_mut() {
            Some(active) if (active.since..active.until).contains(&now) => {
                active.until = until;
                active.refusals = active.refusals.saturating_add(1);
                active.refusals
            }
            _ => {
                overload.active = Some(WriteBurst { since: now, until, refusals: 1, retry_after: 5.0 });
                1
            }
        };
        let retry_after = crate::turns::adaptive_retry_after(saturated || waiting > 0, waiting, refusals);
        if let Some(active) = overload.active.as_mut() {
            active.retry_after = retry_after;
        }
        (refusals, retry_after)
    }

    /// Record a write refusal using live write-queue pressure from attached `Turns`, if present.
    pub(crate) fn record_write_refusal_now(&self, class: Option<crate::turns::Class>, reason: &'static str) -> (u64, f64) {
        let p = self.turns.get().and_then(Weak::upgrade).map(|t| t.pressure()).unwrap_or_default();
        self.record_write_refusal_of(class, reason, p.saturated, p.waiting)
    }

    /// The refused writes of the last hour and day, by class and reason, the most frequent first. None when the day has none: they
    /// are counted since the process started.
    pub(crate) fn write_refusal_history(&self) -> Option<Value> {
        let min = self.host.now().div_euclid(60_000);
        let overload = self.write_overload.lock();
        overload.day.last(min, DAY_MINUTES).next()?;
        let label = |(class, reason): &Refused| (class.map(crate::turns::Class::label), *reason);
        Some(hour_and_day(&overload.day, min, label, |(class, reason), a| {
            let mut entry = serde_json::Map::new();
            if let Some(class) = class {
                entry.insert("class".into(), class.label().into());
            }
            entry.insert("reason".into(), (*reason).into());
            entry.insert("count".into(), a.count.into());
            entry.into()
        }))
    }

    /// Cache-key tag for `/api/v1/status` covering both active write-overload telemetry and degraded transition (#128844).
    pub(crate) fn write_overload_cache_tag(&self) -> Option<String> {
        let stats = self.write_overload_stats();
        stats.since.map(|since| format!("{since}:{}", u8::from(stats.is_degraded())))
    }

    /// Snapshot active write-overload burst, rolling 1m/5m refusal counts, and live write-queue pressure.
    pub(crate) fn write_overload_stats(&self) -> WriteOverloadStats {
        // Strict lock-ordering invariant: read live Turns::pressure() BEFORE locking self.write_overload.
        let pressure = self.turns.get().and_then(Weak::upgrade).map(|t| t.pressure()).unwrap_or_default();
        let now = self.host.now();
        let sec = now.div_euclid(1_000);
        let overload = self.write_overload.lock();
        let refusals_1m = overload.ring.sum_window(sec, 60);
        let refusals_5m = overload.ring.sum_window(sec, OVERLOAD_RING_SECS);
        match overload.active.as_ref().filter(|active| (active.since..active.until).contains(&now)) {
            Some(active) => WriteOverloadStats {
                since: Some(active.since),
                until: Some(active.until),
                refusals: active.refusals,
                refusals_1m,
                refusals_5m,
                retry_after: active.retry_after,
                waiting: pressure.waiting,
                saturated: pressure.saturated,
            },
            None => WriteOverloadStats {
                since: None,
                until: None,
                refusals: 0,
                refusals_1m,
                refusals_5m,
                retry_after: 0.0,
                waiting: pressure.waiting,
                saturated: pressure.saturated,
            },
        }
    }

    /// Record a write-path HTTP 503 `internal-error` failure in the rolling 5-minute window (#130237).
    pub fn record_write_internal_error(&self) -> u64 {
        let now = self.host.now();
        let sec = now.div_euclid(1_000);
        let mut errors = self.write_errors.lock();
        errors.ring.record(sec);
        let until = now + 2 * crate::app::CACHE_MS;
        match errors.active.as_mut() {
            Some(active) if (active.since..active.until).contains(&now) => {
                active.until = until;
                active.count = active.count.saturating_add(1);
                active.count
            }
            _ => {
                errors.active = Some(TimedBurst { since: now, until, count: 1 });
                1
            }
        }
    }

    /// Cache-key tag for `/api/v1/status` covering both active write-error telemetry and degraded transition (#130237).
    pub(crate) fn write_error_cache_tag(&self) -> Option<String> {
        let stats = self.write_error_stats();
        stats.since.map(|since| format!("{since}:{}", u8::from(stats.is_degraded())))
    }

    /// Snapshot active write-path HTTP 503 `internal-error` burst and rolling 1m/5m counts (#130237).
    pub(crate) fn write_error_stats(&self) -> WriteErrorStats {
        let now = self.host.now();
        let sec = now.div_euclid(1_000);
        let errors = self.write_errors.lock();
        let errors_1m = errors.ring.sum_window(sec, 60);
        let errors_5m = errors.ring.sum_window(sec, OVERLOAD_RING_SECS);
        match errors.active.as_ref().filter(|active| (active.since..active.until).contains(&now)) {
            Some(active) => WriteErrorStats {
                since: Some(active.since),
                until: Some(active.until),
                errors: active.count,
                errors_1m,
                errors_5m,
            },
            None => WriteErrorStats {
                since: None,
                until: None,
                errors: 0,
                errors_1m,
                errors_5m,
            },
        }
    }

    /// Record an MCP `still-building` refusal in the rolling 5-minute window (#169297).
    pub fn record_mcp_still_building(&self) -> u64 {
        let now = self.host.now();
        let sec = now.div_euclid(1_000);
        let mut mcp = self.mcp_health.lock();
        mcp.ring.record(sec);
        let until = now + 2 * crate::app::CACHE_MS;
        match mcp.still_building.as_mut() {
            Some(active) if (active.since..active.until).contains(&now) => {
                active.until = until;
                active.count = active.count.saturating_add(1);
                active.count
            }
            _ => {
                mcp.still_building = Some(TimedBurst { since: now, until, count: 1 });
                1
            }
        }
    }

    /// Snapshot active MCP corpus rebuild state and recent `still-building` refusal burst (#169297).
    pub(crate) fn mcp_health_stats(&self) -> McpHealthStats {
        let now = self.host.now();
        let sec = now.div_euclid(1_000);
        let mcp = self.mcp_health.lock();
        let still_building_1m = mcp.ring.sum_window(sec, 60);
        let still_building_5m = mcp.ring.sum_window(sec, OVERLOAD_RING_SECS);
        let active = mcp.still_building.as_ref().filter(|active| (active.since..active.until).contains(&now));
        McpHealthStats {
            rebuilding: mcp.active_rebuilds > 0,
            rebuild_since: mcp.rebuild_since,
            rebuild_gen: mcp.rebuild_gen,
            still_building_since: active.map(|a| a.since),
            still_building_until: active.map(|a| a.until),
            still_building: active.map_or(0, |a| a.count),
            still_building_1m,
            still_building_5m,
        }
    }

    /// Cache-key tag for `/api/v1/status` when MCP corpus rebuild or `still-building` degradation is active (#169297).
    pub(crate) fn mcp_status_tag(&self) -> Option<String> {
        let stats = self.mcp_health_stats();
        stats.is_degraded().then(|| {
            format!(
                "r{}-{}-{}",
                u8::from(stats.rebuilding),
                stats.rebuild_gen,
                stats.still_building_since.unwrap_or(0),
            )
        })
    }

    pub fn ctx(self: &Arc<App>, db: Db) -> Ctx {
        let (c, reader_links_gen) = if db.is_reader() { self.begin_read(&db) } else { (self.content.read().clone(), None) };
        Ctx {
            db: Rc::new(db), config: self.config.read().clone(), secrets: self.secrets.read().clone(), flags: self.flags.read().clone(),
            policy: c.policy, governance: c.governance, repo: c.repo, repo_root: c.repo_root, app: self.clone(),
            waits_for: None, waited_out: false, memo: Rc::default(), fixed_now: None, staged: None, deferred: None, reader_links_gen,
        }
    }
}

/// What a context has besides its connection, for another thread that sees the same state.
#[derive(Clone)]
pub struct Seed {
    config: Arc<ApiConfig>,
    secrets: Arc<ApiSecrets>,
    flags: Arc<Flags>,
    content: Content,
    reader_links_gen: Option<u64>,
}
impl App {
    /// A context over `db`, whose snapshot has begun and is that of the context of `seed`.
    pub fn ctx_beside(self: &Arc<App>, seed: &Seed, db: Db) -> Ctx {
        let (s, c) = (seed.clone(), seed.content.clone());
        Ctx {
            db: Rc::new(db), config: s.config, secrets: s.secrets, flags: s.flags, policy: c.policy, governance: c.governance, repo: c.repo, repo_root: c.repo_root, app: self.clone(),
            waits_for: None, waited_out: false, memo: Rc::default(), fixed_now: None, staged: None, deferred: None, reader_links_gen: s.reader_links_gen,
        }
    }
}

impl App {
    /// Starts the snapshot of a reader and gives the content that belongs to its rows.
    fn begin_read(&self, db: &Db) -> (Content, Option<u64>) {
        loop {
            let before = self.publication.lock().generation;
            let links_before = crate::links::snapshot_gen(self);
            db.begin_snapshot();
            let links_after = crate::links::snapshot_gen(self);
            let (now, content, next) = { let p = self.publication.lock(); (p.generation, self.content.read().clone(), p.next.clone()) };
            if now != before {
                db.end_snapshot(); // The content changed around the begin of the snapshot: which side it is on, nobody can tell.
                continue;
            }
            let links_gen = if links_before == links_after { links_before } else { None };
            let resolved = match next {
                Some((next, seq)) if db.exists("SELECT 1 FROM audit WHERE seq = ?", [seq]).unwrap_or(false) => next,
                _ => content,
            };
            return (resolved, links_gen);
        }
    }

    /// Commits a transaction that replaces the content. `work` gives the new content and the `seq` of an audit entry of its own.
    /// The caller holds the writer until this returns.
    pub fn publish<T>(&self, db: &Db, work: impl FnOnce() -> Res<(T, Content, i64)>) -> Res<T> {
        /// Also when `work` or the COMMIT panics: else readers would take the content for the one in force once another entry has its `seq`.
        struct Announced<'a>(&'a Mutex<Publication>);
        impl Drop for Announced<'_> {
            fn drop(&mut self) {
                let _old = self.0.lock().next.take();
            }
        }
        let announced = Announced(&self.publication);
        let mut new = None;
        let out = db.tx(|| {
            let (out, content, seq) = work()?;
            let _old = self.publication.lock().next.replace((content.clone(), seq));
            new = Some(content);
            Ok(out)
        });
        let (mut old_content, mut old_next) = (None, None);
        if let (Ok(_), Some(new)) = (&out, new) {
            let mut p = self.publication.lock();
            old_next = p.next.take();
            p.generation += 1;
            old_content = Some(std::mem::replace(&mut *self.content.write(), new));
        }
        drop(announced);
        drop(old_next);
        if let Some(old) = old_content {
            drop_later(old);
        }
        out
    }

    /// The same for an import without an audit entry of its own. Readers that begin during the COMMIT wait for its end.
    fn publish_unmarked(&self, db: &Db, work: impl FnOnce() -> Content) -> Res {
        let mut held = None;
        db.tx(|| {
            let content = work();
            held = Some((self.publication.lock(), content));
            Ok(())
        })?;
        let old_content = if let Some((mut p, content)) = held {
            p.generation += 1;
            let old = std::mem::replace(&mut *self.content.write(), content);
            drop(p);
            Some(old)
        } else {
            None
        };
        if let Some(old) = old_content {
            drop_later(old);
        }
        Ok(())
    }
}

#[derive(Clone)]
pub struct Ctx {
    pub db: Rc<Db>,
    pub config: Arc<ApiConfig>,
    pub secrets: Arc<ApiSecrets>,
    pub flags: Arc<Flags>,
    pub policy: Arc<Policy>,
    pub governance: Arc<GovernanceRoster>,
    pub repo: Option<Arc<RepoContent>>,
    pub repo_root: Arc<str>,
    pub app: Arc<App>,
    /// Where a request of the server says what it waits for: the server waits, with the thread and the reader free, and asks again.
    /// Without it a handler waits itself.
    pub waits_for: Option<Rc<RefCell<Option<Arc<Latch>>>>>,
    /// It has waited as long as a request may.
    pub waited_out: bool,
    /// Values kept for this request only: the counterpart of `WeakMap<Ctx, T>`.
    pub memo: Rc<Memo>,
    fixed_now: Option<Ms>,
    /// Content that an import replaces and nobody else sees yet (`staged`).
    staged: Option<Rc<RefCell<Content>>>,
    /// `deferThroughputAudit`: on a read-only connection, people whose throughput audit entry is missing.
    deferred: Option<Rc<RefCell<Vec<i64>>>>,
    /// `links` published generation observed cleanly around `begin_snapshot()` on a reader.
    pub(crate) reader_links_gen: Option<u64>,
}

impl Ctx {
    /// The value of `make`, from another thread when this context is one of several (`Together`).
    pub fn once_for_all<T: Send + Sync + 'static>(&self, make: impl FnOnce() -> Res<T>) -> Res<Arc<T>> {
        let Some(all) = self.memo.peek::<Together>() else { return make().map(Arc::new) };
        let once = all.0.get(|| Once::<T>(Mutex::default()));
        let mut kept = once.0.lock();
        if let Some(v) = &*kept {
            return Ok(v.clone());
        }
        let v = Arc::new(make()?);
        *kept = Some(v.clone());
        Ok(v)
    }
    pub fn is_together(&self) -> bool {
        self.memo.peek::<Together>().is_some()
    }
    /// Something that several contexts fill together, when this is one of them.
    pub fn parts<T: Default + Send + Sync + 'static>(&self) -> Arc<T> {
        self.memo.peek::<Together>().map_or_else(Arc::default, |all| all.0.get(T::default))
    }
    pub fn seed(&self) -> Seed {
        Seed { config: self.config.clone(), secrets: self.secrets.clone(), flags: self.flags.clone(), content: self.content(), reader_links_gen: self.reader_links_gen }
    }
    /// The connection, for another context. None while a clone of this one lives.
    pub fn into_db(self) -> Option<Db> {
        let Ctx { db, .. } = self;
        Rc::into_inner(db)
    }
    /// `snapshotContext(ctx)`: one instant for status, lease cutoffs and time-dependent public profiles.
    pub fn at_one_instant(&self) -> Ctx {
        Ctx { fixed_now: Some(self.now()), memo: Rc::default(), ..self.clone() }
    }
    /// For a build on a read-only connection, at one instant: missing throughput audit entries are collected, not written.
    pub fn deferring_throughput_audit(&self, now: Ms) -> Ctx {
        Ctx { fixed_now: Some(now), memo: Rc::default(), deferred: Some(Rc::default()), ..self.clone() }
    }
    /// True when the entry of `person` is left to another connection.
    pub fn defer_throughput_audit(&self, person: i64) -> bool {
        if let Some(d) = &self.deferred && !d.borrow().contains(&person) {
            d.borrow_mut().push(person);
        }
        self.deferred.is_some()
    }
    pub fn deferred_throughput(&self) -> Vec<i64> {
        self.deferred.as_ref().map(|d| d.borrow().clone()).unwrap_or_default()
    }
    /// `ctx.now().getTime()`.
    pub fn now(&self) -> Ms {
        self.fixed_now.unwrap_or_else(|| self.app.host.now())
    }
    /// `iso(ctx.now())`.
    pub fn now_iso(&self) -> String {
        js::iso(self.now())
    }
    /// `ctx.random()`.
    pub fn random(&self) -> f64 {
        self.app.host.random()
    }
    /// `randomToken(n)`. The recorded steps count the draws and depend on their order (tests/replay).
    pub fn random_token(&self, bytes: usize) -> String {
        base64url(&self.app.host.random_bytes(bytes))
    }
    /// `randomBytes(n).toString("hex")`: 16 bytes make an envelope boundary (`newBoundary`).
    pub fn random_hex(&self, bytes: usize) -> String {
        hex(&self.app.host.random_bytes(bytes))
    }
    pub fn random_uuid(&self) -> String {
        let mut b = self.app.host.random_bytes(16);
        b[6] = b[6] & 0x0f | 0x40;
        b[8] = b[8] & 0x3f | 0x80;
        let h = hex(&b);
        format!("{}-{}-{}-{}-{}", &h[..8], &h[8..12], &h[12..16], &h[16..20], &h[20..])
    }
    /// `ctx.governance = ...; ctx.repo = ...` (and `ctx.policy`): puts new content in force for every later request, and returns
    /// this request's context with it. The old `ctx` keeps the old content, so shadow it: `let ctx = &ctx.replace_content(...)`.
    /// A caller further up that goes on after an import takes a fresh one with `ctx.current()`.
    pub fn replace_content(&self, change: impl FnOnce(&mut Content)) -> Ctx {
        match &self.staged {
            Some(s) => change(&mut s.borrow_mut()),
            None => change(&mut self.app.content.write()),
        }
        self.current()
    }
    /// This context with the content that is in force now.
    pub fn current(&self) -> Ctx {
        let c = match &self.staged { Some(s) => s.borrow().clone(), None => self.app.content.read().clone() };
        Ctx { policy: c.policy, governance: c.governance, repo: c.repo, repo_root: c.repo_root, ..self.clone() }
    }
    /// A context whose `replace_content` only it and its clones see. TypeScript has one thread: nobody sees new content before
    /// the import of it ends. Here reads go on meanwhile, so an import works on staged content and puts it in force at its end.
    pub fn staged(&self) -> Ctx {
        let content = self.app.content.read().clone();
        Ctx { staged: Some(Rc::new(RefCell::new(content))), ..self.clone() }
    }
    pub fn is_staged(&self) -> bool {
        self.staged.is_some()
    }
    /// The staged content, or the content in force.
    pub fn content(&self) -> Content {
        match &self.staged { Some(s) => s.borrow().clone(), None => self.app.content.read().clone() }
    }
    /// Runs an import on staged content and puts the result in force, also after a failure: TypeScript leaves what the import
    /// had assigned by then.
    pub fn replacing<T>(&self, import: impl FnOnce(&Ctx) -> Res<T>) -> Res<T> {
        let (ctx, mut out) = (self.staged(), None);
        // One transaction, so that no reader sees its rows with the old content. It commits after an error too: what failed was rolled
        // back by the transaction inside it.
        self.app.publish_unmarked(&self.db, || { out = Some(import(&ctx)); ctx.content() })?;
        out.expect("it ran")
    }
    /// Waits for `latch`, without the connection. An error ends this attempt: `waits_for` says that it is none.
    pub fn wait_for(&self, latch: Arc<Latch>) -> Res {
        if let Some(slot) = &self.waits_for {
            *slot.borrow_mut() = Some(latch);
            return Err(Error::Internal(WAITS.into()));
        }
        // A transaction cannot give the writer back. Whoever makes the answer does not need it.
        if self.db.in_transaction() {
            return Ok(latch.block());
        }
        self.db.released(|| { latch.block(); Ok(()) })
    }
    /// Tells a dependency something without waiting: `ctx.autoReview.log(line)`. Allowed inside a transaction.
    pub fn tell(&self, dep: &str, function: &str, args: &[Value]) {
        let _ = self.app.outbound.call(dep, function, args);
    }
    /// An outbound call, made without holding the database. An `ApiError` from the dependency passes through; any other
    /// failure is `unavailable: internal-error`, as `authError` makes it. Use `try_call` to look at the failure itself.
    pub fn call(&self, dep: &str, function: &str, args: &[Value]) -> Res<Value> {
        self.try_call(dep, function, args)?.map_err(|e| match e {
            CallError::Api(e) => e.into(),
            CallError::Other(_) | CallError::Pending => ApiError::new(Category::Unavailable, "internal-error").into(),
            CallError::NotPorted(what) => Error::NotPorted(what),
        })
    }
    /// The outer error is ours (a call inside a transaction, or a replay that does not match its trace).
    pub fn try_call(&self, dep: &str, function: &str, args: &[Value]) -> Res<Result<Value, CallError>> {
        self.db.released(|| Ok(self.app.outbound.call(dep, function, args)))
    }
    /// `try_call` for a caller that waits no longer than `deadline`.
    pub fn try_call_until(&self, dep: &str, function: &str, args: &[Value], deadline: Instant) -> Res<Result<Value, CallError>> {
        self.db.released(|| Ok(self.app.outbound.call_until(dep, function, args, deadline)))
    }
    /// A decoded outbound answer. One that does not fit its type is an internal error.
    pub fn decode<T: serde::de::DeserializeOwned>(v: Value) -> Res<T> {
        serde_json::from_value(v).map_err(|e| Error::Internal(format!("outbound answer: {e}")))
    }
}

#[cfg(test)]
mod hold_ring_tests {
    use super::{HOLD_RING_SECS, HoldAgg, HoldRing};

    #[test]
    fn windows_sum_by_label_and_old_seconds_fall_out() {
        let mut r = HoldRing::default();
        r.add(1_000, "content-sync:rows".into(), 9_000);
        r.add(1_000, "http:POST /api/v1/leases/next".into(), 40);
        r.add(1_100, "http:POST /api/v1/leases/next".into(), 60);
        r.add(1_250, "content-sync:rows".into(), 1_000);
        let five = r.window(1_250, HOLD_RING_SECS);
        assert_eq!(five[0], ("content-sync:rows".into(), HoldAgg { count: 2, total_ms: 10_000, max_ms: 9_000 }));
        assert_eq!(five[1], ("http:POST /api/v1/leases/next".into(), HoldAgg { count: 2, total_ms: 100, max_ms: 60 }));
        let one = r.window(1_250, 60);
        assert_eq!(one, vec![("content-sync:rows".into(), HoldAgg { count: 1, total_ms: 1_000, max_ms: 1_000 })]);
        // Five minutes after second 1000, it is gone; 1100 and 1250 stay.
        r.prune(1_300);
        let later = r.window(1_300, HOLD_RING_SECS);
        assert_eq!(later.iter().map(|(_, a)| a.total_ms).sum::<u64>(), 1_060);
        r.prune(1_600);
        assert!(r.is_empty());
    }

    #[test]
    fn a_clock_that_moves_back_starts_over() {
        let mut r = HoldRing::default();
        r.add(2_000, "a".into(), 5);
        r.add(1_000, "b".into(), 7);
        assert_eq!(r.window(1_000, HOLD_RING_SECS), vec![("b".into(), HoldAgg { count: 1, total_ms: 7, max_ms: 7 })]);
    }
}

#[cfg(test)]
mod ring_tests {
    use super::{AssignAgg, AssignRound, ByKey, DAY_MINUTES, HOLD_RING_SECS, HoldAgg, Ring, hour_and_day};
    use serde_json::json;

    #[test]
    fn assign_rounds_split_the_wait_into_turn_and_prepare() {
        let mut r: Ring<AssignAgg, HOLD_RING_SECS> = Ring::default();
        let sum = |r: &Ring<AssignAgg, HOLD_RING_SECS>, t, secs| r.last(t, secs).fold(AssignAgg::default(), |mut all, a| { all.merge(a); all });
        // Two requests went on at once. A third found the atlas out of date, waited 6 s for it and took the writer again.
        r.at(1_000).add(AssignRound { turn_ms: 40, prepare_ms: None });
        r.at(1_000).add(AssignRound { turn_ms: 15, prepare_ms: None });
        r.at(1_000).add(AssignRound { turn_ms: 5, prepare_ms: None });
        r.at(1_006).add(AssignRound { turn_ms: 25, prepare_ms: Some(6_000) });
        let five = sum(&r, 1_006, HOLD_RING_SECS);
        assert_eq!(five, AssignAgg { requests: 3, turn: HoldAgg { count: 4, total_ms: 85, max_ms: 40 }, prepare: HoldAgg { count: 1, total_ms: 6_000, max_ms: 6_000 } });
        assert_eq!(five.to_json(), json!({ "requests": 3, "rounds": 4, "turn_wait": { "total_ms": 85, "max_ms": 40 }, "prepare_wait": { "count": 1, "total_ms": 6_000, "max_ms": 6_000 } }));
        // A window that begins after the first round has the later round only.
        assert_eq!(sum(&r, 1_006, 5), AssignAgg { requests: 0, turn: HoldAgg { count: 1, total_ms: 25, max_ms: 25 }, prepare: HoldAgg { count: 1, total_ms: 6_000, max_ms: 6_000 } });
        // Five minutes after second 1000 it is gone, also from the ring; 1006 stays.
        r.at(1_300).add(AssignRound { turn_ms: 1, prepare_ms: None });
        assert_eq!((r.buckets.len(), sum(&r, 1_300, HOLD_RING_SECS).requests), (2, 1));
        // A clock that moved back starts over.
        r.at(900).add(AssignRound { turn_ms: 2, prepare_ms: None });
        assert_eq!((r.buckets.len(), sum(&r, 900, HOLD_RING_SECS).turn.total_ms), (1, 2));
    }

    #[test]
    fn an_hour_and_a_day_by_key_with_the_most_frequent_first() {
        let mut r: Ring<ByKey<&'static str>, DAY_MINUTES> = Ring::default();
        let (day, now) = (DAY_MINUTES as i64, 5_000);
        r.at(now - day).note("start", 9_000); // a day ago to the minute: out
        r.at(now - day + 1).note("import", 7_000);
        r.at(now - 60).note("designation", 6_500); // an hour ago to the minute: out of the hour
        for (minute, ms) in [(59, 6_000), (30, 7_400), (0, 6_200)] {
            r.at(now - minute).note("promotion", ms);
        }
        r.at(now).note("designation", 6_100);
        let entry = |cause: &&'static str, a: &HoldAgg| json!({ "cause": cause, "count": a.count, "total_ms": a.total_ms, "max_ms": a.max_ms });
        assert_eq!(hour_and_day(&r, now, |c| *c, entry), json!({
            "1h": [{ "cause": "promotion", "count": 3, "total_ms": 19_600, "max_ms": 7_400 }, { "cause": "designation", "count": 1, "total_ms": 6_100, "max_ms": 6_100 }],
            "24h": [
                { "cause": "promotion", "count": 3, "total_ms": 19_600, "max_ms": 7_400 }, { "cause": "designation", "count": 2, "total_ms": 12_600, "max_ms": 6_500 },
                { "cause": "import", "count": 1, "total_ms": 7_000, "max_ms": 7_000 },
            ],
        }));
        // The ring itself lets go of what is older than a day at the next event.
        assert_eq!(r.buckets.front().map(|b| b.0), Some(now - day + 1));
        assert_eq!(hour_and_day(&r, now + 2 * day, |c| *c, entry), json!({ "1h": [], "24h": [] }));
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::{
        Barrier,
        atomic::{AtomicBool, AtomicUsize, Ordering},
    };
    use std::time::Duration;

    #[test]
    fn memo_get_is_single_flight_across_20_threads() {
        let memo = Arc::new(Memo::default());
        let calls = Arc::new(AtomicUsize::new(0));
        let barrier = Arc::new(Barrier::new(20));
        let handles: Vec<_> = (0..20)
            .map(|_| {
                let (memo, calls, barrier) = (memo.clone(), calls.clone(), barrier.clone());
                std::thread::spawn(move || {
                    barrier.wait();
                    memo.get(|| {
                        calls.fetch_add(1, Ordering::SeqCst);
                        std::thread::sleep(Duration::from_millis(30));
                        42usize
                    })
                })
            })
            .collect();
        let results: Vec<Arc<usize>> = handles.into_iter().map(|h| h.join().unwrap()).collect();
        assert_eq!(calls.load(Ordering::SeqCst), 1);
        for r in &results {
            assert_eq!(**r, 42);
            assert!(Arc::ptr_eq(r, &results[0]));
        }
    }

    #[test]
    fn memo_nested_different_types_and_cross_memo_no_deadlock() {
        struct A(usize);
        struct B(usize);
        let m1 = Arc::new(Memo::default());
        let m2 = Arc::new(Memo::default());
        let a = m1.get(|| {
            let b = m1.get(|| B(7));
            let c = m2.get(|| 10usize);
            A(b.0 + *c)
        });
        assert_eq!(a.0, 17);
    }

    #[test]
    fn memo_same_thread_same_type_recursion_does_not_deadlock() {
        struct Rec(usize);
        let memo = Memo::default();
        let v = memo.get(|| {
            let inner = memo.get(|| Rec(1));
            Rec(inner.0 + 1)
        });
        assert_eq!(v.0, 2);
        assert_eq!(memo.peek::<Rec>().unwrap().0, 2);
    }

    #[test]
    fn memo_panic_and_try_get_error_wake_waiters_and_do_not_cache() {
        struct Fallible(usize);
        let memo = Arc::new(Memo::default());
        let started = Arc::new(Barrier::new(2));

        // 1. Panic in get() wakes waiter and leaves slot empty so retry succeeds.
        let (m1, s1) = (memo.clone(), started.clone());
        let t1 = std::thread::spawn(move || {
            let _ = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
                m1.get::<Fallible>(|| {
                    s1.wait();
                    std::thread::sleep(Duration::from_millis(20));
                    panic!("boom");
                });
            }));
        });
        started.wait();
        let recovered = memo.get(|| Fallible(99));
        t1.join().unwrap();
        assert_eq!(recovered.0, 99);
        assert_eq!(memo.peek::<Fallible>().unwrap().0, 99);

        // 2. Err in try_get() wakes waiter and does not cache the error.
        struct TryVal(usize);
        let memo2 = Arc::new(Memo::default());
        let started2 = Arc::new(Barrier::new(2));
        let (m2, s2) = (memo2.clone(), started2.clone());
        let t2 = std::thread::spawn(move || {
            m2.try_get::<TryVal>(|| {
                s2.wait();
                std::thread::sleep(Duration::from_millis(20));
                Err(Error::Internal("nope".into()))
            })
        });
        started2.wait();
        let ok = memo2.try_get(|| Ok(TryVal(7))).unwrap();
        assert!(t2.join().unwrap().is_err());
        assert_eq!(ok.0, 7);
        assert_eq!(memo2.peek::<TryVal>().unwrap().0, 7);
    }

    #[test]
    fn memo_concurrent_set_wins_peek_non_blocking_and_drops_outside_lock() {
        struct DropChecksLock {
            val: usize,
            memo: Arc<Memo>,
            checked: Arc<AtomicBool>,
        }
        impl Drop for DropChecksLock {
            fn drop(&mut self) {
                // Re-entering peek() from Drop would deadlock if Memo::set dropped the old value under slot.state lock.
                let _ = self.memo.peek::<DropChecksLock>();
                self.checked.store(true, Ordering::SeqCst);
            }
        }

        let memo = Arc::new(Memo::default());
        let entered = Arc::new(Barrier::new(2));
        let release = Arc::new(Barrier::new(2));
        let checked_drop = Arc::new(AtomicBool::new(false));

        let (m1, e1, r1, c1) = (memo.clone(), entered.clone(), release.clone(), checked_drop.clone());
        let builder = std::thread::spawn(move || {
            m1.get(|| {
                e1.wait();
                r1.wait();
                DropChecksLock { val: 1, memo: m1.clone(), checked: c1 }
            })
        });
        entered.wait();
        // peek() must return None immediately while builder is running (non-blocking).
        assert!(memo.peek::<DropChecksLock>().is_none());
        // Concurrent set() wins and wakes any waiters.
        memo.set(DropChecksLock { val: 2, memo: memo.clone(), checked: checked_drop.clone() });
        assert_eq!(memo.peek::<DropChecksLock>().unwrap().val, 2);
        release.wait();
        let returned = builder.join().unwrap();
        assert_eq!(returned.val, 2);
        // Replacing an existing Ready value drops the old value strictly outside the slot lock.
        checked_drop.store(false, Ordering::SeqCst);
        memo.set(DropChecksLock { val: 3, memo: memo.clone(), checked: checked_drop.clone() });
        drop(returned);
        assert!(checked_drop.load(Ordering::SeqCst));
        assert_eq!(memo.peek::<DropChecksLock>().unwrap().val, 3);
    }
}
