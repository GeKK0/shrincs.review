// Two flow metrics for alarms that do not need the API host's log shipping (swarm-efficiency audit of 2026-12-28,
// action T08-A5). Each reconciler run, before its own work:
//   ContentSyncImportAgeSeconds: seconds since the newest `content.sync` audit row with state `imported`. The reconciler
//     reads the public audit log forward from a cursor kept in S3 and remembers the newest import. When the Task API
//     cannot be read, the age is counted from the remembered import, so it keeps growing while the API is down. It is
//     left out only when no import has been seen yet, or while the first walk of the audit log is still catching up.
//   AutoReviewWaiting: 1 when `/api/v1/status/live` says automatic review is on, no day or month cap is active and at
//     least one job is queued; 0 otherwise; left out when the status cannot be read. The auto-reviewer alarm combines it
//     with the Lambda's Invocations, so an empty queue, a cap and a switched-off panel are not alarms.
// Both go out as one CloudWatch Embedded Metric Format line (namespace Shrincs/Flow), as `reaper` does: no SDK client
// and no new IAM statement. The probe never throws; a failure is one warning and fewer metrics.

export const FLOW_NAMESPACE = "Shrincs/Flow";
export const IMPORT_AGE_METRIC = "ContentSyncImportAgeSeconds";
export const REVIEW_WAITING_METRIC = "AutoReviewWaiting";
/** S3 key (in the reconciler's checkpoint bucket, under its `reconciler/` prefix) of the audit cursor. */
export const FLOW_STATE_KEY = "reconciler/flow.json";
/** Audit rows per page (the API's own cap is 500). */
export const AUDIT_PAGE_LIMIT = 500;
/** Pages per run. About 200 `content.sync` rows a day, so a walk from 0 fits in one run for about the first 50 days (20 pages of 500 rows); after that a cold walk takes more than one run. */
export const MAX_AUDIT_PAGES = 20;
/** Time the probe may spend walking audit pages before it saves its cursor and leaves the rest to the next run. */
export const AUDIT_WALK_BUDGET_MS = 30_000;

export interface FlowState {
  version: 1;
  /** Highest audit `seq` read with `op=content.sync`; the next page starts after it. */
  after: number;
  /** `at` of the newest `imported` row seen. */
  last_import_at?: string;
}

export interface FlowProbeDeps {
  /** GET of a public `/api/v1/*` path; rejects on any HTTP or network failure. */
  getJson(path: string): Promise<unknown>;
  loadState(): Promise<string | undefined>;
  saveState(body: string): Promise<void>;
  now(): Date;
  /** Writes one log line (stdout in Lambda). */
  emit(line: string): void;
  warn(msg: string, data?: Record<string, unknown>): void;
  info(msg: string, data?: Record<string, unknown>): void;
  /** Monotonic milliseconds, for the walk budget (tests pin it). */
  elapsedMs?: () => number;
  maxPages?: number;
}

export interface FlowProbeResult {
  import_age_seconds?: number;
  review_waiting?: 0 | 1;
  /** True when the audit walk reached the end of the log this run. */
  caught_up: boolean;
  audit_pages: number;
  audit_error?: string;
  status_error?: string;
}

interface AuditEntry {
  seq: number;
  at: string;
  new_state: string | null;
}

const short = (e: unknown): string => (e instanceof Error ? e.message : String(e)).slice(0, 200);

function parseState(raw: string | undefined): FlowState {
  if (!raw) return { version: 1, after: 0 };
  const s = JSON.parse(raw) as Partial<FlowState>;
  const after = Number.isSafeInteger(s.after) && (s.after as number) >= 0 ? (s.after as number) : 0;
  const at = typeof s.last_import_at === "string" && Number.isFinite(Date.parse(s.last_import_at)) ? s.last_import_at : undefined;
  return { version: 1, after, ...(at ? { last_import_at: at } : {}) };
}

function parsePage(body: unknown, after: number): { entries: AuditEntry[]; next?: number } {
  const page = body as { entries?: unknown; next_after?: unknown } | undefined;
  if (!page || !Array.isArray(page.entries)) throw new Error("audit page without entries");
  const entries: AuditEntry[] = [];
  for (const e of page.entries as Record<string, unknown>[]) {
    if (!Number.isSafeInteger(e?.seq) || (e.seq as number) <= after || typeof e.at !== "string") throw new Error("malformed audit entry");
    entries.push({ seq: e.seq as number, at: e.at, new_state: typeof e.new_state === "string" ? e.new_state : null });
  }
  const next = Number.isSafeInteger(page.next_after) ? (page.next_after as number) : undefined;
  return { entries, ...(next !== undefined ? { next } : {}) };
}

/** 1 when automatic review has queued work it is allowed to dispatch; undefined when the document does not say. */
export function reviewWaiting(status: unknown): 0 | 1 | undefined {
  const s = status as { throughput?: { budgets?: { auto_review?: { enabled?: unknown; capped?: unknown } } }; queues?: { auto_review?: { queued?: unknown } } } | undefined;
  const budget = s?.throughput?.budgets?.auto_review;
  const queued = s?.queues?.auto_review?.queued;
  if (typeof budget?.enabled !== "boolean" || typeof queued !== "number" || !Number.isFinite(queued)) return undefined;
  return budget.enabled && (budget.capped === undefined || budget.capped === null) && queued > 0 ? 1 : 0;
}

/** CloudWatch Embedded Metric Format record for the metrics present. */
export function flowEmfLine(metrics: { name: string; value: number; unit: "Seconds" | "Count" }[], now: Date): string {
  const rec: Record<string, unknown> = {
    _aws: { Timestamp: now.getTime(), CloudWatchMetrics: [{ Namespace: FLOW_NAMESPACE, Dimensions: [[]], Metrics: metrics.map((m) => ({ Name: m.name, Unit: m.unit })) }] },
  };
  for (const m of metrics) rec[m.name] = m.value;
  return JSON.stringify(rec);
}

export async function probeFlow(deps: FlowProbeDeps): Promise<FlowProbeResult> {
  const started = deps.elapsedMs?.() ?? Date.now();
  const elapsed = () => (deps.elapsedMs?.() ?? Date.now()) - started;
  const maxPages = deps.maxPages ?? MAX_AUDIT_PAGES;
  const out: FlowProbeResult = { caught_up: false, audit_pages: 0 };

  // An unreadable or corrupt cursor starts the walk again from the beginning: slower, never wrong.
  let state: FlowState;
  try {
    state = parseState(await deps.loadState());
  } catch (e) {
    deps.warn("reconciler.flow-state-unreadable", { error: short(e) });
    state = { version: 1, after: 0 };
  }
  const before = JSON.stringify(state);

  let status: unknown;
  try {
    status = await deps.getJson("/api/v1/status/live");
    out.review_waiting = reviewWaiting(status);
    if (out.review_waiting === undefined) throw new Error("status without auto-review queue and budget");
  } catch (e) {
    out.status_error = short(e);
    deps.warn("reconciler.flow-status-unreadable", { error: out.status_error });
  }
  // A database restored from backup has fewer audit rows than the cursor has read: walk it again from the start.
  const total = (status as { service?: { audit?: { total_entries?: unknown } } } | undefined)?.service?.audit?.total_entries;
  if (Number.isSafeInteger(total) && (total as number) < state.after) state = { version: 1, after: 0 };

  try {
    while (out.audit_pages < maxPages && elapsed() < AUDIT_WALK_BUDGET_MS) {
      const body = await deps.getJson(`/api/v1/audit?op=content.sync&after=${state.after}&limit=${AUDIT_PAGE_LIMIT}`);
      out.audit_pages++;
      const page = parsePage(body, state.after);
      for (const e of page.entries) {
        if (e.new_state === "imported" && Number.isFinite(Date.parse(e.at))) state.last_import_at = e.at;
        state.after = e.seq;
      }
      if (page.next === undefined || page.entries.length === 0) {
        out.caught_up = true;
        break;
      }
    }
  } catch (e) {
    out.audit_error = short(e);
    deps.warn("reconciler.flow-audit-unreadable", { error: out.audit_error });
  }

  // Caught up: the age is exact. API unreachable: counted from the last import seen, which is when content last moved
  // as far as anyone outside the host can tell. Still walking the log for the first time: unknown, left out.
  const now = deps.now();
  if (state.last_import_at && (out.caught_up || out.audit_error !== undefined)) {
    out.import_age_seconds = Math.max(0, Math.floor((now.getTime() - Date.parse(state.last_import_at)) / 1000));
  }

  const metrics: { name: string; value: number; unit: "Seconds" | "Count" }[] = [];
  if (out.import_age_seconds !== undefined) metrics.push({ name: IMPORT_AGE_METRIC, value: out.import_age_seconds, unit: "Seconds" });
  if (out.review_waiting !== undefined) metrics.push({ name: REVIEW_WAITING_METRIC, value: out.review_waiting, unit: "Count" });
  if (metrics.length) deps.emit(flowEmfLine(metrics, now));

  if (JSON.stringify(state) !== before) {
    try {
      await deps.saveState(JSON.stringify(state));
    } catch (e) {
      deps.warn("reconciler.flow-state-unsaved", { error: short(e) });
    }
  }
  deps.info("reconciler.flow", { ...out, after: state.after, last_import_at: state.last_import_at ?? null });
  return out;
}
