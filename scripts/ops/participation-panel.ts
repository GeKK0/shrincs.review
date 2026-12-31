// Maintainer report: the participation panel (docs/runbooks/participation-panel.md).
//
// Reads the public activity export (the `activity` files and `findings-index` listed in
// /data/content-manifest.json) and prints, per UTC day, how many operators were active, new and returning, how
// each first-day cohort came back, and how much of the output a few operators carry. `--json` writes the same
// figures as one small file.
//
// Aggregates only. The output holds counts and shares and never a login or an account ID. Keep it that way:
// a named top-five list would single out operators.
//
// Read-only: GET requests for static files under /data/, or files on disk. It is not part of the site build
// and no workflow runs it.
//
// Usage:
//   bun scripts/ops/participation-panel.ts [--as-of 2027-01-10] [--since 2026-12-17] [--json panel.json]
//   bun scripts/ops/participation-panel.ts --dir site/dist/data
//   bun scripts/ops/participation-panel.ts --help
import { createHash } from "node:crypto";
import { existsSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

export const PANEL_SCHEMA = "shrincs-participation-panel/1";
export const DEFAULT_ORIGIN = "https://shrincs.review";
/** An operator with this many records or more is "heavy". On the export of 2026-12-28, whole days only, that was 51 operators with 64.3% of the records. */
export const DEFAULT_HEAVY_RECORDS = 1000;
const FETCH_TIMEOUT_MS = 120_000;
const FETCH_PARALLEL = 6;
const DAY_MS = 86_400_000;
const LOW_PLUS = new Set(["low", "medium", "high", "critical"]);
const CONTENT_PATH = /^\/data\/content\/[0-9a-f]{64}\.json$/;

// ---------------------------------------------------------------- rows of the export

export type RecordKind = "null-result" | "finding" | "review";

/** One record of an operator: what the panel counts. */
export interface RecordEvent {
  day: string;
  operator: number;
  kind: RecordKind;
  id: string;
}

export interface ExportData {
  /** Time of the API snapshot the export was built from (`generated_from_snapshot` of the content manifest); null when no manifest was read. */
  snapshotAt: string | null;
  activityRows: number;
  /** Record rows left out because they have no numeric `actorId` or no readable date. */
  unusableRows: number;
  events: RecordEvent[];
  /** IDs of accepted findings verified low or higher; null when `findings-index` was not read. */
  lowPlus: Set<string> | null;
}

export const emptyExport = (): ExportData => ({ snapshotAt: null, activityRows: 0, unusableRows: 0, events: [], lowPlus: null });

/**
 * The record kind of an activity row, from its `action` (site/src/lib/data.ts writes one row per merged record
 * and per finding intake). Task rows, graph nodes, decisions, notices and the API's own log rows (`lease.issue`,
 * `ledger.post`, ...) are not an operator's output and give null.
 */
export function recordKind(action: unknown): RecordKind | null {
  if (typeof action !== "string") return null;
  if (action === "graveyard added") return "null-result";
  if (action.startsWith("finding ")) return "finding";
  if (action.startsWith("review submitted")) return "review";
  return null;
}

export function isDay(s: unknown): s is string {
  if (typeof s !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(s)) return false;
  const ms = Date.parse(`${s}T00:00:00Z`);
  return Number.isFinite(ms) && new Date(ms).toISOString().slice(0, 10) === s;
}

export function addDays(day: string, n: number): string {
  return new Date(Date.parse(`${day}T00:00:00Z`) + n * DAY_MS).toISOString().slice(0, 10);
}

/**
 * The UTC day of a row's `at`: a date as it stands, a timestamp converted to UTC. The same rule as the gate's
 * `schema.date-future` check (checker/src/validate.ts), which keeps a record's date from running ahead of the day
 * it was submitted.
 */
export function utcDay(at: unknown): string | null {
  if (typeof at !== "string") return null;
  if (at.length === 10) return isDay(at) ? at : null;
  if (!/^\d{4}-\d{2}-\d{2}T/.test(at)) return null;
  const ms = Date.parse(at);
  const day = Number.isFinite(ms) ? new Date(ms).toISOString().slice(0, 10) : at.slice(0, 10);
  return isDay(day) ? day : null;
}

/** Keep the record rows of one activity file as events; count the rest. */
export function addActivityRows(data: ExportData, rows: readonly unknown[]): void {
  for (const raw of rows) {
    data.activityRows += 1;
    if (typeof raw !== "object" || raw === null) continue;
    const row = raw as { at?: unknown; actorId?: unknown; action?: unknown; object?: unknown };
    const kind = recordKind(row.action);
    if (!kind) continue;
    const day = utcDay(row.at);
    if (day === null || typeof row.actorId !== "number" || !Number.isSafeInteger(row.actorId)) {
      data.unusableRows += 1;
      continue;
    }
    data.events.push({ day, operator: row.actorId, kind, id: typeof row.object === "string" ? row.object : "" });
  }
}

/** Note which findings of `findings-index` are accepted with a verified severity of low or higher. */
export function addFindingsIndex(data: ExportData, rows: readonly unknown[]): void {
  data.lowPlus ??= new Set();
  for (const raw of rows) {
    if (typeof raw !== "object" || raw === null) continue;
    const row = raw as { id?: unknown; state?: unknown; verified?: unknown };
    if (typeof row.id === "string" && row.state === "accepted" && typeof row.verified === "string" && LOW_PLUS.has(row.verified)) {
      data.lowPlus.add(row.id);
    }
  }
}

// ---------------------------------------------------------------- the panel

export interface DayRow {
  day: string;
  /** Operators with at least one record dated this day. */
  active: number;
  /** Of those, operators whose first record is dated this day. */
  first_time: number;
  /** `active` less `first_time`. */
  returning: number;
  records: number;
  null_results: number;
  findings: number;
  reviews: number;
  /** Share of the day's records written by its five and ten busiest operators; null on a day with no record. */
  top5_share: number | null;
  top10_share: number | null;
}

export interface CohortRow {
  first_day: string;
  operators: number;
  /** Operators of the cohort with a record on the next day, and on the seventh day after; null until `as_of` reaches that day. */
  returned_day1: number | null;
  returned_day7: number | null;
  /** Operators of the cohort with any record seven days or more after their first; null until `as_of` reaches day 7. */
  returned_after_day7: number | null;
  /** Operators of the cohort with records on their first day and no other day so far. */
  one_day_only: number;
}

export interface FindingShare {
  count: number;
  authors: number;
  top5_share: number | null;
  top10_share: number | null;
}

export interface WindowRow {
  /** "all", "last-7-days", "last-3-days" or "since". */
  window: string;
  from: string;
  to: string;
  days: number;
  /** Distinct operators with a record in the window. */
  operators: number;
  /** Operators whose first record falls in the window. */
  first_time: number;
  /** Mean of the daily `active` figure over the window's days. */
  mean_active: number;
  records: number;
  top5_share: number | null;
  top10_share: number | null;
  /** The smallest number of operators that together wrote half of the window's records. */
  operators_for_half: number;
  /** Heavy operators (see `totals.heavy_threshold`) with a record in the window. */
  heavy_active: number;
  /** Accepted findings verified low or higher, by the date the finding carries; null without `findings-index`. */
  low_plus_findings: FindingShare | null;
}

export interface Panel {
  schema: typeof PANEL_SCHEMA;
  export_snapshot_at: string | null;
  /** The last day counted. Every figure but `in_progress` uses records dated on or before it. */
  as_of: string | null;
  source: { activity_rows: number; record_rows: number; unusable_rows: number; rows_after_as_of: number };
  totals: {
    operators: number;
    records: number;
    one_day_only: number;
    one_day_only_share: number | null;
    /** Operators whose first record is seven days or more before `as_of`, and how many of them wrote again from day 7 on. */
    week_old_operators: number;
    returned_after_day7: number;
    returned_after_day7_share: number | null;
    heavy_threshold: number;
    heavy_operators: number;
    heavy_share_of_records: number | null;
  };
  days: DayRow[];
  /** The day of the export's snapshot, which was not over yet. Left out of every other figure. Null when `asOf` is given. */
  in_progress: { day: string; active: number; first_time: number; records: number } | null;
  cohorts: CohortRow[];
  windows: WindowRow[];
}

export interface PanelOptions {
  /** Last day to count, YYYY-MM-DD. Default: the day before the export's snapshot. */
  asOf?: string;
  /** Adds a window from this day to `asOf`. */
  since?: string;
  heavyRecords?: number;
}

/** A share as a fraction with three decimals, so the text (one decimal of a percentage) and the JSON always agree. */
const share = (part: number, whole: number): number | null => (whole > 0 ? Math.round((part / whole) * 1000) / 1000 : null);
const sum = (xs: readonly number[]): number => xs.reduce((a, b) => a + b, 0);
function bump<K>(m: Map<K, number>, k: K, n = 1): void {
  m.set(k, (m.get(k) ?? 0) + n);
}

/** Share of the total held by the `n` largest counts. `desc` is sorted largest first. */
function topShare(desc: readonly number[], n: number): number | null {
  return share(sum(desc.slice(0, n)), sum(desc));
}

function operatorsForHalf(desc: readonly number[]): number {
  const total = sum(desc);
  let run = 0;
  for (let i = 0; i < desc.length; i++) {
    run += desc[i]!;
    if (run * 2 >= total) return i + 1;
  }
  return 0;
}

const sortedCounts = (m: ReadonlyMap<number, number>): number[] => [...m.values()].sort((a, b) => b - a);

export function participationPanel(data: ExportData, opts: PanelOptions = {}): Panel {
  const heavyThreshold = opts.heavyRecords ?? DEFAULT_HEAVY_RECORDS;
  let firstDay: string | null = null;
  let lastRecordDay: string | null = null;
  for (const e of data.events) {
    if (firstDay === null || e.day < firstDay) firstDay = e.day;
    if (lastRecordDay === null || e.day > lastRecordDay) lastRecordDay = e.day;
  }
  // Without a manifest the snapshot time is unknown: take the last day that has a record as the day still in progress.
  const snapshotDay = (data.snapshotAt ? utcDay(data.snapshotAt) : null) ?? lastRecordDay;
  const panel: Panel = {
    schema: PANEL_SCHEMA,
    export_snapshot_at: data.snapshotAt,
    as_of: null,
    source: { activity_rows: data.activityRows, record_rows: data.events.length, unusable_rows: data.unusableRows, rows_after_as_of: 0 },
    totals: {
      operators: 0, records: 0, one_day_only: 0, one_day_only_share: null,
      week_old_operators: 0, returned_after_day7: 0, returned_after_day7_share: null,
      heavy_threshold: heavyThreshold, heavy_operators: 0, heavy_share_of_records: null,
    },
    days: [],
    in_progress: null,
    cohorts: [],
    windows: [],
  };
  if (firstDay === null || lastRecordDay === null || snapshotDay === null) return panel;

  // A day after both the snapshot and the last record has nothing to count: cut `asOf` back to the later of the two.
  const lastDay = snapshotDay > lastRecordDay ? snapshotDay : lastRecordDay;
  const asOf = opts.asOf === undefined ? addDays(snapshotDay, -1) : opts.asOf > lastDay ? lastDay : opts.asOf;
  panel.as_of = asOf;

  // One pass: records per operator per day, kinds per day, low-or-higher findings per author per day.
  const byDay = new Map<string, Map<number, number>>();
  const kinds = new Map<string, { nulls: number; findings: number; reviews: number }>();
  const lowPlusByDay = new Map<string, Map<number, number>>();
  const operators = new Map<number, { first: string; days: Set<string>; records: number }>();
  const today = { active: new Set<number>(), records: 0 };
  for (const e of data.events) {
    if (e.day > asOf) {
      panel.source.rows_after_as_of += 1;
      if (e.day === snapshotDay) {
        today.active.add(e.operator);
        today.records += 1;
      }
      continue;
    }
    let ops = byDay.get(e.day);
    if (!ops) byDay.set(e.day, (ops = new Map()));
    bump(ops, e.operator);
    let k = kinds.get(e.day);
    if (!k) kinds.set(e.day, (k = { nulls: 0, findings: 0, reviews: 0 }));
    if (e.kind === "null-result") k.nulls += 1;
    else if (e.kind === "finding") k.findings += 1;
    else k.reviews += 1;
    const op = operators.get(e.operator);
    if (!op) operators.set(e.operator, { first: e.day, days: new Set([e.day]), records: 1 });
    else {
      if (e.day < op.first) op.first = e.day;
      op.days.add(e.day);
      op.records += 1;
    }
    if (e.kind === "finding" && data.lowPlus?.has(e.id)) {
      let authors = lowPlusByDay.get(e.day);
      if (!authors) lowPlusByDay.set(e.day, (authors = new Map()));
      bump(authors, e.operator);
    }
  }
  if (opts.asOf === undefined) {
    panel.in_progress = {
      day: snapshotDay,
      active: today.active.size,
      first_time: [...today.active].filter((id) => !operators.has(id)).length,
      records: today.records,
    };
  }
  if (operators.size === 0 || firstDay > asOf) return panel;

  // Daily rows, first record day to as_of, days without a record included.
  const firstTimeByDay = new Map<string, number>();
  for (const op of operators.values()) bump(firstTimeByDay, op.first);
  for (let day = firstDay; day <= asOf; day = addDays(day, 1)) {
    const desc = sortedCounts(byDay.get(day) ?? new Map());
    const k = kinds.get(day) ?? { nulls: 0, findings: 0, reviews: 0 };
    const firstTime = firstTimeByDay.get(day) ?? 0;
    panel.days.push({
      day, active: desc.length, first_time: firstTime, returning: desc.length - firstTime,
      records: sum(desc), null_results: k.nulls, findings: k.findings, reviews: k.reviews,
      top5_share: topShare(desc, 5), top10_share: topShare(desc, 10),
    });
  }

  // Cohorts by first day.
  const cohorts = new Map<string, CohortRow>();
  const heavy = new Set<number>();
  const t = panel.totals;
  for (const [id, op] of operators) {
    const day1 = addDays(op.first, 1);
    const day7 = addDays(op.first, 7);
    let c = cohorts.get(op.first);
    if (!c) {
      cohorts.set(op.first, (c = {
        first_day: op.first, operators: 0,
        returned_day1: day1 <= asOf ? 0 : null, returned_day7: day7 <= asOf ? 0 : null,
        returned_after_day7: day7 <= asOf ? 0 : null, one_day_only: 0,
      }));
    }
    c.operators += 1;
    if (c.returned_day1 !== null && op.days.has(day1)) c.returned_day1 += 1;
    if (c.returned_day7 !== null && op.days.has(day7)) c.returned_day7 += 1;
    if (c.returned_after_day7 !== null) {
      t.week_old_operators += 1;
      let later = false;
      for (const d of op.days) if (d >= day7) later = true;
      if (later) {
        c.returned_after_day7 += 1;
        t.returned_after_day7 += 1;
      }
    }
    if (op.days.size === 1) {
      c.one_day_only += 1;
      t.one_day_only += 1;
    }
    t.records += op.records;
    if (op.records >= heavyThreshold) {
      heavy.add(id);
      t.heavy_operators += 1;
    }
  }
  panel.cohorts = [...cohorts.values()].sort((a, b) => a.first_day.localeCompare(b.first_day));
  t.operators = operators.size;
  t.one_day_only_share = share(t.one_day_only, t.operators);
  t.returned_after_day7_share = share(t.returned_after_day7, t.week_old_operators);
  t.heavy_share_of_records = share(sum([...heavy].map((id) => operators.get(id)!.records)), t.records);

  // Windows that end on as_of.
  const window = (name: string, start: string): WindowRow => {
    const from = start < firstDay ? firstDay : start;
    const perOp = new Map<number, number>();
    const perAuthor = new Map<number, number>();
    let days = 0;
    let activeSum = 0;
    for (let day = from; day <= asOf; day = addDays(day, 1)) {
      days += 1;
      const ops = byDay.get(day);
      if (ops) {
        activeSum += ops.size;
        for (const [id, n] of ops) bump(perOp, id, n);
      }
      for (const [id, n] of lowPlusByDay.get(day) ?? []) bump(perAuthor, id, n);
    }
    const desc = sortedCounts(perOp);
    const authorsDesc = sortedCounts(perAuthor);
    let firstTime = 0;
    for (const op of operators.values()) if (op.first >= from) firstTime += 1;
    let heavyActive = 0;
    for (const id of perOp.keys()) if (heavy.has(id)) heavyActive += 1;
    return {
      window: name, from, to: asOf, days,
      operators: desc.length, first_time: firstTime, mean_active: days > 0 ? Math.round((activeSum / days) * 10) / 10 : 0,
      records: sum(desc), top5_share: topShare(desc, 5), top10_share: topShare(desc, 10),
      operators_for_half: operatorsForHalf(desc), heavy_active: heavyActive,
      low_plus_findings: data.lowPlus
        ? { count: sum(authorsDesc), authors: authorsDesc.length, top5_share: topShare(authorsDesc, 5), top10_share: topShare(authorsDesc, 10) }
        : null,
    };
  };
  panel.windows.push(window("all", firstDay), window("last-7-days", addDays(asOf, -6)), window("last-3-days", addDays(asOf, -2)));
  if (opts.since !== undefined && opts.since <= asOf) panel.windows.push(window("since", opts.since));
  return panel;
}

// ---------------------------------------------------------------- text

const num = (n: number): string => n.toLocaleString("en-US");
const pct = (x: number | null): string => (x === null ? "-" : `${(x * 100).toFixed(1)}%`);
const ofCohort = (n: number | null, whole: number): string => (n === null ? "-" : pct(share(n, whole)));

/** Left-align the first column, right-align the rest. */
function table(rows: readonly (readonly string[])[]): string[] {
  const widths = (rows[0] ?? []).map((_, i) => Math.max(...rows.map((r) => (r[i] ?? "").length)));
  return rows.map((r) => r.map((c, i) => (i === 0 ? c.padEnd(widths[i]!) : c.padStart(widths[i]!))).join("  ").trimEnd());
}

export function panelText(p: Panel): string[] {
  const out: string[] = [];
  const snapshot = p.export_snapshot_at ?? "an unknown time (no content manifest)";
  out.push(`Participation panel. Activity export from the snapshot of ${snapshot}; days through ${p.as_of ?? "-"} (UTC).`);
  out.push("A record is a null result, a finding or a review, counted for its first author on the date the record carries.");
  out.push("Counts and shares only. A day's figures can still rise for a day or two while its pull requests merge.");
  out.push(`Read ${num(p.source.activity_rows)} activity rows: ${num(p.source.record_rows)} record rows, `
    + `${num(p.source.rows_after_as_of)} dated after ${p.as_of ?? "-"}, ${num(p.source.unusable_rows)} without an operator or a date.`);
  if (p.days.length === 0) {
    out.push("", "No record on or before that day.");
    return out;
  }

  out.push("", "Daily");
  out.push(...table([
    ["day", "active", "first-time", "returning", "records", "nulls", "findings", "reviews", "top-5", "top-10"],
    ...p.days.map((d) => [
      d.day, num(d.active), num(d.first_time), num(d.returning), num(d.records),
      num(d.null_results), num(d.findings), num(d.reviews), pct(d.top5_share), pct(d.top10_share),
    ]),
  ]));
  if (p.in_progress) {
    const i = p.in_progress;
    out.push(`${i.day} so far: ${num(i.active)} active, ${num(i.first_time)} first-time, ${num(i.records)} records (in no other figure here).`);
  }

  out.push("", "Cohorts by first day: share with a record on the next day, on day 7, on day 7 or later, and on the first day only");
  out.push(...table([
    ["first day", "operators", "day+1", "day+7", "day+7 or later", "one day only"],
    ...p.cohorts.map((c) => [
      c.first_day, num(c.operators), ofCohort(c.returned_day1, c.operators), ofCohort(c.returned_day7, c.operators),
      ofCohort(c.returned_after_day7, c.operators), ofCohort(c.one_day_only, c.operators),
    ]),
  ]));

  const label = (w: WindowRow): string => (w.window === "all" ? "all" : w.window === "since" ? `since ${w.from}` : w.window.replaceAll("-", " "));
  const row = (name: string, cell: (w: WindowRow) => string): string[] => [name, ...p.windows.map(cell)];
  const findings = (cell: (f: FindingShare) => string) => (w: WindowRow): string => (w.low_plus_findings ? cell(w.low_plus_findings) : "-");
  out.push("", "Windows ending on the last day");
  out.push(...table([
    row("", label),
    row("from", (w) => w.from),
    row("days", (w) => num(w.days)),
    row("operators", (w) => num(w.operators)),
    row("first-time operators", (w) => num(w.first_time)),
    row("mean active a day", (w) => w.mean_active.toFixed(1)),
    row("records", (w) => num(w.records)),
    row("top-5 share of records", (w) => pct(w.top5_share)),
    row("top-10 share of records", (w) => pct(w.top10_share)),
    row("operators writing half the records", (w) => num(w.operators_for_half)),
    row(`heavy operators active (of ${num(p.totals.heavy_operators)})`, (w) => num(w.heavy_active)),
    row("accepted findings, low or higher", findings((f) => num(f.count))),
    row("their authors", findings((f) => num(f.authors))),
    row("top-5 share of those findings", findings((f) => pct(f.top5_share))),
    row("top-10 share of those findings", findings((f) => pct(f.top10_share))),
  ]));

  const t = p.totals;
  out.push("", "Totals");
  out.push(`${num(t.operators)} operators, ${num(t.records)} records.`);
  out.push(`One day only: ${num(t.one_day_only)} of ${num(t.operators)} (${pct(t.one_day_only_share)}).`);
  out.push(`A record 7 days or more after the first: ${num(t.returned_after_day7)} of ${num(t.week_old_operators)} operators who started at least 7 days ago (${pct(t.returned_after_day7_share)}).`);
  out.push(`Heavy operators (${num(t.heavy_threshold)} records or more): ${num(t.heavy_operators)}, with ${pct(t.heavy_share_of_records)} of all records.`);
  return out;
}

// ---------------------------------------------------------------- reading the export

interface ManifestFile {
  name: string;
  path: string;
}

const isActivityFile = (name: string): boolean => name === "activity" || /^activity-part-\d+$/.test(name);
const wanted = (name: string): boolean => isActivityFile(name) || name === "findings-index";

/** The activity and findings-index entries of a content manifest, and its snapshot time. Other files are never read. */
export function manifestFiles(manifest: unknown): { snapshotAt: string | null; files: ManifestFile[] } {
  const m = manifest as { generated_from_snapshot?: unknown; files?: unknown } | null;
  if (typeof m !== "object" || m === null || !Array.isArray(m.files)) throw new Error("content manifest has no files list");
  const files: ManifestFile[] = [];
  for (const f of m.files as { name?: unknown; path?: unknown }[]) {
    if (typeof f?.name !== "string" || !wanted(f.name)) continue;
    if (typeof f.path !== "string" || !CONTENT_PATH.test(f.path)) throw new Error(`content manifest: unexpected path for ${f.name}`);
    files.push({ name: f.name, path: f.path });
  }
  if (!files.some((f) => isActivityFile(f.name))) throw new Error("content manifest lists no activity file");
  return { snapshotAt: typeof m.generated_from_snapshot === "string" ? m.generated_from_snapshot : null, files };
}

/**
 * A content file's name is the SHA-256 of its body (site/src/lib/export-shards.ts). Check it, so that a file of another
 * snapshot (a site published during the run, or an old copy on disk) is refused instead of being counted.
 */
export function checkContentHash(f: ManifestFile, body: string): void {
  const expected = f.path.slice("/data/content/".length, -".json".length);
  if (createHash("sha256").update(body).digest("hex") !== expected) {
    throw new Error(`${f.name}: the file does not match its hash in the content manifest, so it belongs to another snapshot; read the export again`);
  }
}

function addFile(data: ExportData, name: string, body: unknown): void {
  const records = (body as { records?: unknown } | null)?.records;
  if (!Array.isArray(records)) throw new Error(`${name}: no records list`);
  if (name === "findings-index") addFindingsIndex(data, records);
  else addActivityRows(data, records);
}

/**
 * Read a copy of the export on disk: a site build's `data` directory (content-manifest.json and content/), or a
 * directory holding the files under their names (activity.json, activity-part-2.json, ..., findings-index.json).
 */
export function readExportDir(dir: string): ExportData {
  const data = emptyExport();
  const readJson = (path: string): unknown => JSON.parse(readFileSync(path, "utf8"));
  const manifestPath = join(dir, "content-manifest.json");
  if (existsSync(manifestPath)) {
    const { snapshotAt, files } = manifestFiles(readJson(manifestPath));
    data.snapshotAt = snapshotAt;
    for (const f of files) {
      const hashed = join(dir, f.path.slice("/data/".length));
      const body = readFileSync(existsSync(hashed) ? hashed : join(dir, `${f.name}.json`), "utf8");
      checkContentHash(f, body);
      addFile(data, f.name, JSON.parse(body));
    }
    return data;
  }
  const names = readdirSync(dir).filter((n) => n.endsWith(".json")).map((n) => n.slice(0, -".json".length)).filter(wanted);
  if (!names.some(isActivityFile)) throw new Error(`${dir}: no content-manifest.json and no activity*.json`);
  for (const name of names) addFile(data, name, readJson(join(dir, `${name}.json`)));
  return data;
}

export type Fetch = (url: string, init: { signal: AbortSignal }) => Promise<{ ok: boolean; status: number; text(): Promise<string> }>;

/** Read the export from a site: one GET for the manifest, then one per activity file and one for findings-index. */
export async function readExportUrl(origin: string, fetchFn: Fetch = fetch): Promise<ExportData> {
  if (!/^https:\/\/[A-Za-z0-9.-]+(:\d+)?$/.test(origin)) throw new Error(`--url must be an https origin such as ${DEFAULT_ORIGIN}`);
  const get = async (path: string): Promise<string> => {
    const res = await fetchFn(`${origin}${path}`, { signal: AbortSignal.timeout(FETCH_TIMEOUT_MS) });
    if (!res.ok) throw new Error(`GET ${origin}${path} returned ${res.status}; if the site was published during this run, run again`);
    return res.text();
  };
  const data = emptyExport();
  const { snapshotAt, files } = manifestFiles(JSON.parse(await get("/data/content-manifest.json")));
  data.snapshotAt = snapshotAt;
  const queue = [...files];
  const worker = async (): Promise<void> => {
    for (let f = queue.shift(); f; f = queue.shift()) {
      const body = await get(f.path);
      checkContentHash(f, body);
      addFile(data, f.name, JSON.parse(body));
    }
  };
  await Promise.all(Array.from({ length: FETCH_PARALLEL }, worker));
  return data;
}

// ---------------------------------------------------------------- command line

export interface PanelArgs extends PanelOptions {
  url: string;
  dir?: string;
  json?: string;
  help: boolean;
}

export function parseArgs(argv: readonly string[]): PanelArgs {
  const out: PanelArgs = { url: DEFAULT_ORIGIN, help: false };
  for (let i = 0; i < argv.length; i++) {
    const k = argv[i] as string;
    const val = (): string => {
      const v = argv[++i];
      if (v === undefined || v.startsWith("--")) throw new Error(`${k} requires a value`);
      return v;
    };
    const day = (): string => {
      const v = val();
      if (!isDay(v)) throw new Error(`${k} must be a day, YYYY-MM-DD`);
      return v;
    };
    switch (k) {
      case "--help": case "-h": out.help = true; break;
      case "--url": out.url = val().replace(/\/+$/, ""); break;
      case "--dir": out.dir = val(); break;
      case "--as-of": out.asOf = day(); break;
      case "--since": out.since = day(); break;
      case "--json": out.json = val(); break;
      case "--heavy": {
        const n = Number(val());
        if (!Number.isInteger(n) || n <= 0) throw new Error("--heavy must be a positive integer");
        out.heavyRecords = n;
        break;
      }
      default: throw new Error(`unknown option: ${k}`);
    }
  }
  return out;
}

export const USAGE = `Usage: bun scripts/ops/participation-panel.ts [options]

Print the participation panel from the public activity export: operators active, new and returning per UTC day,
how each first-day cohort came back, and how much of the output a few operators carry. Counts and shares only,
never a login or an account ID. Read-only.

Options:
  --url <origin>      Site to read the export from (default: ${DEFAULT_ORIGIN}); reads /data/content-manifest.json,
                      the activity files and findings-index, about 56 MB
  --dir <path>        Read a copy on disk instead: a site build's data directory, or a directory with
                      activity*.json and findings-index.json
  --as-of <day>       Last day to count, YYYY-MM-DD (default: the day before the export's snapshot)
  --since <day>       Add a window from this day to the last day
  --heavy <n>         Records that make an operator "heavy" (default: ${DEFAULT_HEAVY_RECORDS})
  --json <path>       Also write the panel as JSON (schema ${PANEL_SCHEMA})
  -h, --help          Show this help`;

export interface PanelIo {
  out: (line: string) => void;
  err: (line: string) => void;
  fetchFn: Fetch;
}

export async function main(argv: readonly string[], io: Partial<PanelIo> = {}): Promise<number> {
  const out = io.out ?? console.log;
  const err = io.err ?? console.error;
  let args: PanelArgs;
  try {
    args = parseArgs(argv);
  } catch (e) {
    err(`${(e as Error).message}\n\n${USAGE}`);
    return 2;
  }
  if (args.help) {
    out(USAGE);
    return 0;
  }
  const started = Date.now();
  try {
    const data = args.dir !== undefined ? readExportDir(args.dir) : await readExportUrl(args.url, io.fetchFn ?? fetch);
    const panel = participationPanel(data, args);
    if (args.since !== undefined && panel.as_of !== null && args.since > panel.as_of) {
      err(`participation-panel: --since ${args.since} is after the last day counted (${panel.as_of}); no "since" window`);
    }
    if (args.json !== undefined) writeFileSync(args.json, `${JSON.stringify(panel, null, 1)}\n`);
    for (const line of panelText(panel)) out(line);
  } catch (e) {
    err(`participation-panel: ${(e as Error).message}`);
    return 1;
  }
  err(`participation-panel: done in ${((Date.now() - started) / 1000).toFixed(1)} s`);
  return 0;
}

if (import.meta.main) process.exitCode = await main(process.argv.slice(2));
