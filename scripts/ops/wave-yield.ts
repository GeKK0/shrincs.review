// Maintainer report: what each seeded wave of question tasks, and each origin of questions, has returned.
//
// Question tasks are seeded in waves of 1,000 to 20,000 files, and three quarters of a wave's answers come in its
// first three days. Nothing showed what a wave returned, so the next wave was chosen without that figure
// (swarm-efficiency audit of 2026-12-28, action T02-A2). This script prints it: tasks, answers, findings filed, accepted, low or above, medium
// or above, pending, the rate for authors outside the best finders, and the days of stock left.
//
// It only reads. Task, graveyard and finding front matter comes from the Git object store at one commit, so the
// report names the commit it describes and does not depend on what is checked out. (Measured on 2026-12-28 with
// 308,000 task and graveyard records and 10,000 findings: the whole report in 9 to 18 s and 16 to 25 s of CPU time
// on 16 cores, 33 to 71 s while other builds held every core. Reading the same files from a cold working tree took
// 354 s.)
// Finding outcomes and task states come from the site's static export (docs/adr/2003-site-content-export-format.md).
//
// Owner decision of 2026-12-17 (issue #63702, closed as not planned): no public or automatic steering by null-result
// counts, and no saturation figures per target. A null result needs no review, so anyone can make them in bulk, and
// a public list of exhausted targets tells a contributor where not to look. So this report is per wave and per
// origin only, reads no target field, prints to the terminal or a local file, and must not be wired into the site,
// the Task API or dispatch. scripts/test/wave-yield.test.ts pins those points. A wave label can itself name a
// repository, so a wave's row can say nearly as much as a figure per target: keep the rows out of public text.
//
// Usage:
//   bun scripts/ops/wave-yield.ts --export <dir> [--fetch] [--repo <dir>] [--rev <commit>] [--tranches]
//                                 [--min-tasks <n>] [--top-finders <n>] [--rate-days <n>] [--json <file>]
//   bun scripts/ops/wave-yield.ts --help
import { execFileSync, spawn } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { devNull } from "node:os";
import { join, resolve } from "node:path";
import { parseFrontMatter } from "../../checker/src/frontmatter.ts";
import { GENERATED_TASK_ID_FLOOR } from "../../checker/src/ids.ts";
import { SEVERITIES } from "../../checker/src/model.ts";

// ---------------------------------------------------------------- front matter

/**
 * The only front-matter keys this report reads. A task's `targets`, `links` and `pins` are not among them. A
 * graveyard record's `subject` is, because 10,172 early null results name their task only there; when it holds
 * anything but a task ID (it usually names a graph node) the value is dropped at once (`nullResultOf`).
 */
export const TASK_KEYS: ReadonlySet<string> = new Set(["kind", "source", "created_by_pr", "priority", "created", "paused", "retired"]);
export const GRAVEYARD_KEYS: ReadonlySet<string> = new Set(["kind", "task", "subject", "lease", "authors", "created"]);
export const FINDING_KEYS: ReadonlySet<string> = new Set(["task", "authors", "created", "claimed_severity"]);

export type FrontMatter = Map<string, string | string[]>;

const FENCE = /\n---[ \t]*(?:\n|$)/g;
const LIST_ITEM = /^[ \t]*-[ \t]+(.*)$/;
const AFTER_VALUE = "(?:[ \\t]+#.*|[ \\t]*)$";
const DOUBLE_QUOTED = new RegExp(`^"((?:[^"\\\\]|\\\\.)*)"${AFTER_VALUE}`);
const SINGLE_QUOTED = new RegExp(`^'((?:[^']|'')*)'${AFTER_VALUE}`);
const FLOW_LIST = new RegExp(`^\\[([^\\][{}"'#:]*)\\]${AFTER_VALUE}`);
const DAY = /^\d{4}-\d{2}-\d{2}/;
/** The line scanner cannot be sure of this value: the whole front matter goes to the checker's parser. */
const UNSURE = Symbol("unsure");

const one = (fm: FrontMatter, key: string): string => {
  const v = fm.get(key);
  return typeof v === "string" ? v : "";
};
const many = (fm: FrontMatter, key: string): string[] => {
  const v = fm.get(key);
  return Array.isArray(v) ? v : v ? [v] : [];
};

/** One value written on one line: its text, null for a YAML null, or UNSURE. */
function scalar(raw: string): string | null | typeof UNSURE {
  if (raw === "") return null;
  if (raw[0] === '"') {
    // JSON's escapes are a subset of YAML's and mean the same. Any other escape, or a raw tab, is left to the parser.
    const m = DOUBLE_QUOTED.exec(raw);
    if (!m) return UNSURE;
    try {
      return JSON.parse(`"${m[1]}"`) as string;
    } catch {
      return UNSURE;
    }
  }
  if (raw[0] === "'") {
    const m = SINGLE_QUOTED.exec(raw);
    return m ? m[1]!.replaceAll("''", "'") : UNSURE;
  }
  if ("[]{},#?|>&*!%@`".includes(raw[0]!)) return UNSURE;
  const comment = raw.search(/[ \t]#/);
  const v = comment < 0 ? raw : raw.slice(0, comment).trimEnd();
  if (/:(?:[ \t]|$)/.test(v)) return UNSURE; // a mapping, not a scalar
  if (/^[-+]?\d+$/.test(v)) return Number.isSafeInteger(Number(v)) ? String(Number(v)) : UNSURE;
  if (/^[-+.\d]/.test(v) && !DAY.test(v)) return UNSURE; // another way to write a number
  if (v === "null" || v === "Null" || v === "NULL" || v === "~") return null;
  if (v === "true" || v === "True" || v === "TRUE") return "true";
  if (v === "false" || v === "False" || v === "FALSE") return "false";
  return v;
}

/**
 * The wanted top-level keys, read line by line without a YAML parse. Null when the text uses a form this scanner
 * does not model (a value over several lines, a block scalar, a JSON-style document and so on).
 *
 * For records the gate accepted, a line that starts at column 0 with `key:` is always a real top-level key: the
 * checker's parser rejects a quoted or flow value that continues at column 0, and block scalars and plain
 * continuation lines are indented. So lines that belong to other keys can be skipped unread. That holds only once
 * the mapping has begun at column 0: a front matter indented as a whole (YAML allows it, and so does the parser),
 * or one that opens with a list, goes to the parser. So does a list whose items do not all start at one column.
 */
export function scanLines(yaml: string, want: ReadonlySet<string>): FrontMatter | null {
  const out: FrontMatter = new Map();
  // What the last wanted key left open: a list to collect (its key), or a plain value that an indented line would continue.
  let list: string | null = null;
  let plain = false;
  // Whether a top-level key has been read yet, and the column of the open list's dashes.
  let top = false;
  let dash = -1;
  for (let pos = 0; pos < yaml.length; ) {
    let eol = yaml.indexOf("\n", pos);
    if (eol < 0) eol = yaml.length;
    const c = yaml.charCodeAt(pos);
    const start = pos;
    pos = eol + 1;
    if (eol === start || c === 35) continue; // an empty line or a comment
    if (c === 32 || c === 9 || c === 45) {
      // An indented line or a `- item`: it belongs to the key above. Only a wanted key needs it read.
      if (top && !list && !plain) continue;
      const line = yaml.slice(start, eol);
      if (/^[ \t]*(?:#.*)?$/.test(line)) continue;
      // Content before the first top-level key: the whole mapping is indented, or the document is a list.
      if (!top) return null;
      // An item indented more or less than the list's first item continues it or nests a list: left to the parser.
      const item = list ? LIST_ITEM.exec(line) : null;
      const at = item ? line.indexOf("-") : -1;
      if (item && dash < 0) dash = at;
      const v = item && at === dash ? scalar(item[1]!.trimEnd()) : UNSURE;
      if (v === UNSURE) return null;
      if (v !== null) out.set(list!, [...many(out, list!), v]);
      continue;
    }
    list = null;
    plain = false;
    dash = -1;
    top = true;
    // A top-level line. It has to be `key:` with a plain key; a JSON-style document or a quoted key goes to the parser.
    const colon = yaml.indexOf(":", start);
    const before = yaml.charCodeAt(colon - 1);
    const after = colon + 1 < eol ? yaml.charCodeAt(colon + 1) : 32;
    const letter = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || c === 95;
    if (!letter || colon < 0 || colon >= eol || before === 32 || before === 9 || (after !== 32 && after !== 9)) return null;
    const key = yaml.slice(start, colon);
    if (!want.has(key)) continue;
    if (out.has(key)) return null;
    const raw = yaml.slice(colon + 1, eol).trim();
    if (raw === "" || raw[0] === "#") {
      list = key;
    } else if (raw[0] === "[") {
      const flow = FLOW_LIST.exec(raw);
      if (!flow) return null;
      const items = flow[1]!.trim() === "" ? [] : flow[1]!.split(",").map((s) => (s.trim() === "" ? UNSURE : scalar(s.trim())));
      if (items.includes(UNSURE)) return null;
      const kept = items.filter((v): v is string => typeof v === "string");
      if (kept.length > 0) out.set(key, kept);
    } else {
      const v = scalar(raw);
      if (v === UNSURE) return null;
      if (v !== null) out.set(key, v);
      plain = raw[0] !== '"' && raw[0] !== "'";
    }
  }
  return out;
}

const isScalar = (v: unknown): v is string | number | boolean => typeof v === "string" || typeof v === "number" || typeof v === "boolean";

/**
 * The wanted top-level keys of a record's front matter: a scalar as a string, a list as strings. Null when the text
 * has no front matter, or has one that is left to the checker's parser and the parser rejects.
 *
 * Nearly every record is read by `scanLines`. The few it is not sure about (21 of 318,207 records on 2026-12-28,
 * 16 of them JSON-style front matter; a front matter indented as a whole would be another) are parsed in full, so
 * the result is meant to be the parser's for every record. The test checks the scanner against the parser.
 */
export function scanFrontMatter(input: string, want: ReadonlySet<string>): FrontMatter | null {
  const text = input.includes("\r") ? input.replace(/\r\n?/g, "\n") : input;
  if (!text.startsWith("---\n")) return null;
  FENCE.lastIndex = 4;
  const fence = FENCE.exec(text);
  if (!fence) return null;
  const fast = scanLines(text.slice(4, fence.index), want);
  if (fast) return fast;
  let data: Record<string, unknown>;
  try {
    data = parseFrontMatter(text).data;
  } catch {
    return null;
  }
  const out: FrontMatter = new Map();
  for (const key of want) {
    const v = data[key];
    if (isScalar(v)) out.set(key, String(v));
    else if (Array.isArray(v) && v.some(isScalar)) out.set(key, v.filter(isScalar).map(String));
  }
  return out;
}

const TASK_ID = /^TASK-\d{6,}$/;
const day = (fm: FrontMatter): string => (DAY.test(one(fm, "created")) ? one(fm, "created").slice(0, 10) : "");

export interface TaskFile {
  id: string;
  kind: string;
  source: string;
  /** `created_by_pr`: free text written by whoever seeded the task. It is the only wave label a task has. */
  label: string;
  priority: number | null;
  created: string;
  held: "paused" | "retired" | null;
}

/** One answer to a task: a null result or a finding. */
export interface Answer {
  task: string | null;
  authors: string[];
  day: string;
  /** The finding's ID, or null for a null result. */
  finding: string | null;
  claimed: string;
  /** A null result that names a lease but no task. */
  leaseOnly: boolean;
}

export function taskOf(id: string, fm: FrontMatter): TaskFile {
  const priority = one(fm, "priority") === "" ? Number.NaN : Number(one(fm, "priority"));
  return {
    id, kind: one(fm, "kind"), source: one(fm, "source"), label: one(fm, "created_by_pr"),
    priority: Number.isFinite(priority) ? priority : null, created: day(fm),
    held: one(fm, "retired") === "true" ? "retired" : one(fm, "paused") === "true" ? "paused" : null,
  };
}

/** Null for a graveyard record of another kind (failed refutation, abandoned approach, withdrawal). */
export function nullResultOf(fm: FrontMatter): Answer | null {
  if (one(fm, "kind") !== "null-result") return null;
  const task = [one(fm, "task"), one(fm, "subject")].find((v) => TASK_ID.test(v)) ?? null;
  return { task, authors: many(fm, "authors"), day: day(fm), finding: null, claimed: "", leaseOnly: task === null && one(fm, "lease") !== "" };
}

export function findingOf(id: string, fm: FrontMatter): Answer {
  const task = TASK_ID.test(one(fm, "task")) ? one(fm, "task") : null;
  return { task, authors: many(fm, "authors"), day: day(fm), finding: id, claimed: one(fm, "claimed_severity"), leaseOnly: false };
}

const TRANCHE = /\b(?:wave|chunk|tranche|batch|round|part)\s+\d+(?:\s+of\s+\d+)?\b/gi;

/**
 * The wave a `created_by_pr` label belongs to: the label without its `pending (...)` wrapper, cut at the last
 * tranche counter ("wave 2 of 5", "chunk 3 of 10", "Tranche 4") so that the tranches of one wave share a row.
 * A label with nothing but counters before that point is kept whole.
 */
export function waveName(label: string): string {
  let s = label.trim();
  const pending = /^pending\s*\((.*)\)$/s.exec(s);
  if (pending) s = pending[1]!.trim();
  let cut = -1;
  for (const m of s.matchAll(TRANCHE)) cut = m.index;
  if (cut > 0 && s.slice(0, cut).replace(TRANCHE, "").trim() !== "") s = s.slice(0, cut);
  s = s.replace(/[\s:;,(-]+$/, "");
  return s === "" ? "(no label)" : s;
}

// ---------------------------------------------------------------- static export

/** A row of the export's `tasks` family, cut to the fields this report reads. The row's `targets` are not kept. */
export interface ExportTask {
  id: string;
  title: string;
  kind: string;
  state: string;
  priority: number;
  fulfilled: number;
}

/** A row of the export's `findings-index` family, cut the same way. */
export interface ExportFinding {
  id: string;
  state: string;
  claimed: string | null;
  verified: string | null;
  authors: string[];
  /** Promoted from a graveyard record by the cross-check mission, not filed as an answer to a question. */
  promoted: boolean;
}

export interface ExportData {
  /** `generated_from_snapshot` of the manifest, when the directory holds one. */
  snapshot: string | null;
  tasks: ExportTask[];
  findings: ExportFinding[];
}

interface Manifest {
  generated_from_snapshot?: string;
  files: { name: string; sha256: string; path: string }[];
}

/**
 * The files of the two families this report reads. A family's first file carries its name and later ones
 * `-part-N` (site/src/lib/export-shards.ts). `findings-index` was one file on 2026-12-28; if it is ever split, a
 * part left unread would show its findings as pending.
 */
const EXPORT_FILE = /^(findings-index|tasks)(?:-part-\d+)?$/;
/** For one request (the largest file was under 5 MB on 2026-12-28). Without it a dead connection holds the run for minutes. */
const FETCH_TIMEOUT_MS = 120_000;
const sha256 = (bytes: Uint8Array): string => createHash("sha256").update(bytes).digest("hex");

/**
 * Download the two export families this report needs (`findings-index` and `tasks`: 26 files and 86 MB on
 * 2026-12-28) into `dir`. A file already there with the manifest's hash is kept. Every file is checked against its
 * hash before it is written, and the manifest is written last.
 */
export async function fetchExport(origin: string, dir: string, get: typeof fetch = fetch): Promise<{ downloaded: number; reused: number }> {
  const read = async (url: string): Promise<Buffer> => {
    const res = await get(url, { headers: { "user-agent": "wave-yield-report" }, signal: AbortSignal.timeout(FETCH_TIMEOUT_MS) });
    if (!res.ok) throw new Error(`GET ${url}: HTTP ${res.status}`);
    return Buffer.from(await res.arrayBuffer());
  };
  mkdirSync(dir, { recursive: true });
  const manifestBytes = await read(`${origin}/data/content-manifest.json`);
  const manifest = JSON.parse(manifestBytes.toString("utf8")) as Manifest;
  let downloaded = 0;
  let reused = 0;
  for (const f of manifest.files.filter((x) => EXPORT_FILE.test(x.name))) {
    if (!/^[0-9a-f]{64}$/.test(f.sha256) || f.path !== `/data/content/${f.sha256}.json`) throw new Error(`${f.name}: unexpected manifest entry`);
    const local = join(dir, `${f.name}.json`);
    if (existsSync(local) && sha256(readFileSync(local)) === f.sha256) {
      reused++;
      continue;
    }
    const body = await read(`${origin}${f.path}`);
    if (sha256(body) !== f.sha256) throw new Error(`${f.name}: the downloaded bytes do not match the manifest hash`);
    writeFileSync(local, body);
    downloaded++;
  }
  writeFileSync(join(dir, "content-manifest.json"), manifestBytes);
  return { downloaded, reused };
}

/**
 * Read every part of `findings-index` and `tasks` from `dir`: the files its manifest lists, each checked against the
 * manifest's hash (a download that stopped half way leaves files of two snapshots), or all of them without one.
 */
export function loadExport(dir: string): ExportData {
  const manifestPath = join(dir, "content-manifest.json");
  const manifest = existsSync(manifestPath) ? (JSON.parse(readFileSync(manifestPath, "utf8")) as Manifest) : null;
  const listed = manifest ? manifest.files.map((f) => f.name) : existsSync(dir) ? readdirSync(dir).filter((n) => n.endsWith(".json")).map((n) => n.slice(0, -5)).sort() : [];
  const names = listed.filter((n) => EXPORT_FILE.test(n));
  if (!names.includes("findings-index") || !names.includes("tasks")) {
    throw new Error(`${dir} holds no findings-index.json and tasks.json: run with --fetch to download them`);
  }
  const hashes = new Map(manifest?.files.map((f) => [f.name, f.sha256]));
  const records = (name: string): Record<string, unknown>[] => {
    const path = join(dir, `${name}.json`);
    if (!existsSync(path)) throw new Error(`${path} is missing: run with --fetch to download it`);
    const bytes = readFileSync(path);
    if (hashes.has(name) && sha256(bytes) !== hashes.get(name)) throw new Error(`${path} is not the file the manifest beside it names: run with --fetch to download it`);
    return (JSON.parse(bytes.toString("utf8")) as { records: Record<string, unknown>[] }).records;
  };
  const family = (name: string): Record<string, unknown>[] => names.filter((n) => EXPORT_FILE.exec(n)?.[1] === name).flatMap(records);
  const text = (v: unknown): string => (typeof v === "string" ? v : "");
  const count = (v: unknown): number => (typeof v === "number" ? v : 0);
  return {
    snapshot: manifest?.generated_from_snapshot ?? null,
    tasks: family("tasks").map((t) => ({
      id: text(t.id), title: text(t.title), kind: text(t.kind), state: text(t.state), priority: count(t.priority), fulfilled: count(t.fulfilled),
    })),
    findings: family("findings-index").map((f) => ({
      id: text(f.id), state: text(f.state), claimed: text(f.claimed) || null, verified: text(f.verified) || null,
      authors: Array.isArray(f.authors) ? f.authors.filter(isScalar).map(String) : [], promoted: Boolean(f.misalignment_origin),
    })),
  };
}

// ---------------------------------------------------------------- report

export interface Row {
  label: string;
  /** First `created` date of the row's task files; empty for generated tasks. */
  seeded: string;
  tasks: number;
  priority_min: number | null;
  priority_max: number | null;
  open: number;
  paused: number;
  /** Records that name one of the row's tasks, plus fulfilled slots that have no such record. */
  answers: number;
  /** The second part of `answers`: fulfilled slots (static export) beyond the linked records, counted per task. */
  answers_without_record: number;
  null_results: number;
  findings: number;
  accepted: number;
  low: number;
  medium: number;
  pending: number;
  low_per_1000: number | null;
  /** Linked answers and accepted low-or-above findings by authors outside the best finders. */
  ordinary_records: number;
  ordinary_low: number;
  /** `ordinary_low` plus their pending findings that claim low or above: findings that may still count. */
  ordinary_candidates: number;
  ordinary_low_per_1000: number | null;
  ordinary_candidates_per_1000: number | null;
  /** Linked answers dated inside the rate window, the days they span, and the rate that gives. */
  recent_answers: number;
  recent_days: number;
  answers_per_day: number | null;
  stock_days: number | null;
}

export interface Report {
  schema: "shrincs-wave-yield/1";
  commit: string;
  committed_at: string;
  export_snapshot: string | null;
  options: { tranches: boolean; min_tasks: number; top_finders: number; rate_days: number };
  counts: {
    task_files: number;
    question_task_files: number;
    null_results: number;
    findings: number;
    /** Record files whose front matter could not be read. They are in no row. */
    records_not_read: number;
    /** Null results that name a lease but no task, with the date by which nine in ten of them were written. */
    lease_only_null_results: number;
    lease_only_p90_day: string;
    findings_not_in_export: number;
    task_files_not_in_export: number;
  };
  waves: Row[];
  origins: Row[];
  /** Every question task: the sum of the origins that hold questions. */
  questions: Row;
  notes: string[];
}

export interface Checkout {
  commit: string;
  /** Committer time of `commit`: the end of the rate window. */
  committedAt: Date;
  tasks: readonly TaskFile[];
  answers: readonly Answer[];
  /** Record files whose front matter could not be read. */
  notRead: number;
}

export interface ReportInput extends Checkout {
  export: ExportData;
}

export interface ReportOptions {
  /** One row per exact `created_by_pr` label instead of one per wave. */
  tranches: boolean;
  /** Waves with fewer task files are folded into one row. */
  minTasks: number;
  /** How many accounts with the most accepted low-or-above findings are left out of the ordinary-author rate. */
  topFinders: number;
  /** Full days before the commit's day that the answer rate covers, besides that day so far. */
  rateDays: number;
}

export const DEFAULT_OPTIONS: ReportOptions = { tranches: false, minTasks: 100, topFinders: 10, rateDays: 2 };

/** A rate is not printed under this many answers: 3 findings in 150 answers is 20 per 1,000 by chance. */
export const MIN_RATE_ANSWERS = 200;
const MIN_RATE_DAYS = 0.25;
const DAY_MS = 86_400_000;
const PENDING: ReadonlySet<string> = new Set(["intake", "in-review", "contested", "escalated-review", "maintainer-decision", "reopened"]);
const OTHER_TASKS = "other task kinds or unknown task";
const NO_TASK = "no task link";
/** Placeholder titles the Task API gives the tasks it generates (rust-api/src/tasks.rs, replenish.rs, graveyard_mission.rs). */
const GENERATED_ORIGINS: readonly (readonly [string, string])[] = [
  ["Question: ASK-", "asked questions"],
  ["Follow-up: ", "follow-ups to answers"],
  ["Implementer ", "implementer focus"],
  ["List new security questions about ", "question sourcing"],
  ["MISALIGNMENT cross-check", "graveyard cross-checks"],
];
/** Origins whose tasks are not questions to answer; they are listed but left out of the question totals. */
const NOT_QUESTIONS: ReadonlySet<string> = new Set(["question sourcing", "graveyard cross-checks", OTHER_TASKS, NO_TASK]);

const severity = (s: string | null | undefined): number => (SEVERITIES as readonly string[]).indexOf(s ?? "");
const LOW = severity("low");
const MEDIUM = severity("medium");
const per1000 = (n: number, answers: number): number | null => (answers >= MIN_RATE_ANSWERS ? Math.round((n * 10_000) / answers) / 10 : null);

interface Tally extends Row {
  first_answer: string;
}

function emptyRow(label: string): Tally {
  return {
    label, seeded: "", tasks: 0, priority_min: null, priority_max: null, open: 0, paused: 0, answers: 0, answers_without_record: 0,
    null_results: 0, findings: 0, accepted: 0, low: 0, medium: 0, pending: 0, low_per_1000: null, ordinary_records: 0, ordinary_low: 0,
    ordinary_candidates: 0, ordinary_low_per_1000: null, ordinary_candidates_per_1000: null, recent_answers: 0, recent_days: 0,
    answers_per_day: null, stock_days: null, first_answer: "",
  };
}

function addInto(sum: Tally, r: Tally): void {
  for (const k of ["tasks", "open", "paused", "answers_without_record", "null_results", "findings", "accepted", "low", "medium", "pending",
    "ordinary_records", "ordinary_low", "ordinary_candidates", "recent_answers"] as const) sum[k] += r[k];
  if (r.seeded && (!sum.seeded || r.seeded < sum.seeded)) sum.seeded = r.seeded;
  if (r.first_answer && (!sum.first_answer || r.first_answer < sum.first_answer)) sum.first_answer = r.first_answer;
  if (r.priority_min !== null && (sum.priority_min === null || r.priority_min < sum.priority_min)) sum.priority_min = r.priority_min;
  if (r.priority_max !== null && (sum.priority_max === null || r.priority_max > sum.priority_max)) sum.priority_max = r.priority_max;
}

export function buildReport(input: ReportInput, options: Partial<ReportOptions> = {}): Report {
  const opts = { ...DEFAULT_OPTIONS, ...options };
  const files = new Map(input.tasks.map((t) => [t.id, t]));
  const live = new Map(input.export.tasks.map((t) => [t.id, t]));
  const outcome = new Map(input.export.findings.map((f) => [f.id, f]));

  // The accounts with the most accepted low-or-above findings. A wave's rate depends on whether they worked it, so
  // waves are compared on everyone else. Findings promoted from the graveyard cross-check do not count here.
  const accepted = new Map<string, number>();
  for (const f of input.export.findings) {
    if (f.state !== "accepted" || severity(f.verified) < LOW || f.promoted) continue;
    for (const a of f.authors) accepted.set(a, (accepted.get(a) ?? 0) + 1);
  }
  const best = new Set([...accepted].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, opts.topFinders).map(([id]) => id));

  const waves = new Map<string, Tally>();
  const origins = new Map<string, Tally>();
  const rowIn = (table: Map<string, Tally>, label: string): Tally => {
    let r = table.get(label);
    if (!r) table.set(label, (r = emptyRow(label)));
    return r;
  };
  const originOf = (id: string): string => {
    const f = files.get(id);
    if (f) return f.kind === "lead-research" ? `task files (source ${f.source || "not stated"})` : OTHER_TASKS;
    const t = live.get(id);
    if (!t || t.kind !== "lead-research") return OTHER_TASKS;
    // By title first: the first follow-up tasks were generated before generated IDs had their own range.
    const generated = GENERATED_ORIGINS.find(([prefix]) => t.title.startsWith(prefix))?.[1];
    return generated ?? (Number(id.slice(5)) > GENERATED_TASK_ID_FLOOR ? "other generated questions" : "task files not in this commit");
  };
  const rowsOf = (id: string | null): Tally[] => {
    if (id === null) return [rowIn(origins, NO_TASK)];
    const f = files.get(id);
    const origin = rowIn(origins, originOf(id));
    return f?.kind === "lead-research" ? [rowIn(waves, opts.tranches ? f.label.trim() || "(no label)" : waveName(f.label)), origin] : [origin];
  };

  const asOfDay = input.committedAt.toISOString().slice(0, 10);
  const dayPart = (input.committedAt.getTime() - Date.parse(`${asOfDay}T00:00:00Z`)) / DAY_MS;
  const windowStart = new Date(Date.parse(`${asOfDay}T00:00:00Z`) - opts.rateDays * DAY_MS).toISOString().slice(0, 10);

  // Tasks: counts, priorities and states. A task file the export does not hold yet is open unless its file says otherwise.
  let questionFiles = 0;
  let filesNotInExport = 0;
  const countTask = (id: string, priority: number | null, created: string, state: string): void => {
    for (const r of rowsOf(id)) {
      r.tasks++;
      if (state === "open" || state === "full") r.open++;
      else if (state === "paused") r.paused++;
      if (created && (!r.seeded || created < r.seeded)) r.seeded = created;
      if (priority !== null && (r.priority_min === null || priority < r.priority_min)) r.priority_min = priority;
      if (priority !== null && (r.priority_max === null || priority > r.priority_max)) r.priority_max = priority;
    }
  };
  for (const f of input.tasks) {
    if (f.kind !== "lead-research") continue;
    questionFiles++;
    const t = live.get(f.id);
    if (!t) filesNotInExport++;
    countTask(f.id, f.priority, f.created, t?.state ?? f.held ?? "open");
  }
  for (const t of input.export.tasks) {
    if (!files.has(t.id) && t.kind === "lead-research" && TASK_ID.test(t.id)) countTask(t.id, t.priority, "", t.state);
  }

  // Answers: null results and findings, each counted in its wave row (if any) and its origin row.
  const linked = new Map<string, number>();
  const leaseOnlyDays: string[] = [];
  let nullResults = 0;
  let findings = 0;
  let findingsNotInExport = 0;
  for (const a of input.answers) {
    const ordinary = !a.authors.some((id) => best.has(id));
    const result = a.finding === null ? null : outcome.get(a.finding);
    if (a.finding === null) nullResults++;
    else findings++;
    if (a.finding !== null && !result) findingsNotInExport++;
    if (a.leaseOnly) leaseOnlyDays.push(a.day);
    if (a.task) linked.set(a.task, (linked.get(a.task) ?? 0) + 1);
    const rank = result?.state === "accepted" ? severity(result.verified) : -1;
    const pending = a.finding !== null && (!result || PENDING.has(result.state));
    const candidate = rank >= LOW || (pending && severity(result?.claimed ?? a.claimed) >= LOW);
    for (const r of rowsOf(a.task)) {
      if (a.finding === null) r.null_results++;
      else r.findings++;
      if (result?.state === "accepted") r.accepted++;
      if (rank >= LOW) r.low++;
      if (rank >= MEDIUM) r.medium++;
      if (pending) r.pending++;
      if (ordinary) {
        r.ordinary_records++;
        if (rank >= LOW) r.ordinary_low++;
        if (candidate) r.ordinary_candidates++;
      }
      if (a.day && (!r.first_answer || a.day < r.first_answer)) r.first_answer = a.day;
      if (a.day >= windowStart) r.recent_answers++;
    }
  }
  // Fulfilled slots with no linked record: early null results that name only a lease, and answers not merged yet.
  for (const t of input.export.tasks) {
    const missing = t.kind === "lead-research" ? t.fulfilled - (linked.get(t.id) ?? 0) : 0;
    if (missing > 0) for (const r of rowsOf(t.id)) r.answers_without_record += missing;
  }

  const finish = (r: Tally): Row => {
    const records = r.null_results + r.findings;
    r.answers = records + r.answers_without_record;
    r.low_per_1000 = per1000(r.low, r.answers);
    // Answers without a record have no author: assume the same share of them is ordinary as among the records.
    const ordinaryAnswers = records > 0 ? (r.answers * r.ordinary_records) / records : 0;
    r.ordinary_low_per_1000 = per1000(r.ordinary_low, ordinaryAnswers);
    r.ordinary_candidates_per_1000 = per1000(r.ordinary_candidates, ordinaryAnswers);
    // The rate window starts at the row's first answer when that is later, so a wave that began yesterday is not
    // averaged over days it did not exist.
    const from = r.first_answer > windowStart ? r.first_answer : windowStart;
    r.recent_days = Math.round((Math.max(0, (Date.parse(asOfDay) - Date.parse(from)) / DAY_MS) + dayPart) * 100) / 100;
    r.answers_per_day = r.recent_answers > 0 && r.recent_days >= MIN_RATE_DAYS ? Math.round(r.recent_answers / r.recent_days) : null;
    r.stock_days = r.open > 0 && r.answers_per_day ? Math.round((r.open * 10) / r.answers_per_day) / 10 : null;
    const { first_answer: _first, ...row } = r;
    return row;
  };

  const small = emptyRow("");
  let smallCount = 0;
  const waveRows: Tally[] = [];
  for (const r of waves.values()) {
    if (r.tasks >= opts.minTasks) waveRows.push(r);
    else {
      addInto(small, r);
      smallCount++;
    }
  }
  waveRows.sort((a, b) => a.seeded.localeCompare(b.seeded) || b.tasks - a.tasks || a.label.localeCompare(b.label));
  if (smallCount > 0) {
    small.label = `${smallCount} smaller ${opts.tranches ? "label" : "wave"}${smallCount === 1 ? "" : "s"} (under ${opts.minTasks} tasks each)`;
    waveRows.push(small);
  }
  const questions = emptyRow("all question tasks");
  const originRows = [...origins.values()].sort((a, b) => Number(NOT_QUESTIONS.has(a.label)) - Number(NOT_QUESTIONS.has(b.label)) || b.tasks - a.tasks || a.label.localeCompare(b.label));
  for (const r of originRows) if (!NOT_QUESTIONS.has(r.label)) addInto(questions, r);

  leaseOnlyDays.sort();
  const p90 = leaseOnlyDays[Math.max(0, Math.ceil(leaseOnlyDays.length * 0.9) - 1)] ?? "";
  const notes: string[] = [];
  if (leaseOnlyDays.length > 0) {
    notes.push(`${leaseOnlyDays.length} null results name a lease but no task (nine in ten are dated ${p90 || "without a date"} or earlier). As records they are under "${NO_TASK}"; in the rows of their tasks the fulfilled slots stand in for them under "no rec".`);
  }
  if (input.notRead > 0) notes.push(`${input.notRead} record files have no front matter that could be read. They are in no row.`);
  if (findingsNotInExport > 0) notes.push(`${findingsNotInExport} findings in the commit are not in the export yet and count as pending.`);
  if (filesNotInExport > 0) notes.push(`${filesNotInExport} question task files are not in the export yet and count as open unless the file says paused or retired.`);
  const lagHours = input.export.snapshot ? (input.committedAt.getTime() - Date.parse(input.export.snapshot)) / 3_600_000 : 0;
  if (Math.abs(lagHours) >= 3) {
    notes.push(`The export is ${Math.abs(lagHours).toFixed(1)} hours ${lagHours > 0 ? "older" : "newer"} than the commit: outcomes, open counts and fulfilled slots are from that other time.`);
  }

  return {
    schema: "shrincs-wave-yield/1",
    commit: input.commit,
    committed_at: input.committedAt.toISOString(),
    export_snapshot: input.export.snapshot,
    options: { tranches: opts.tranches, min_tasks: opts.minTasks, top_finders: opts.topFinders, rate_days: opts.rateDays },
    counts: {
      task_files: input.tasks.length, question_task_files: questionFiles, null_results: nullResults, findings,
      records_not_read: input.notRead, lease_only_null_results: leaseOnlyDays.length, lease_only_p90_day: p90,
      findings_not_in_export: findingsNotInExport, task_files_not_in_export: filesNotInExport,
    },
    waves: waveRows.map(finish),
    origins: originRows.map(finish),
    questions: finish(questions),
    notes,
  };
}

// ---------------------------------------------------------------- text output

const num = (n: number | null): string => (n === null ? "-" : n.toLocaleString("en-US"));
const rate = (n: number | null): string => (n === null ? "-" : n.toFixed(1));
const clip = (s: string, width: number): string => (s.length <= width ? s : `${s.slice(0, width - 3)}...`);

function table(head: readonly string[], rows: readonly (readonly string[])[]): string[] {
  const width = head.map((h, i) => Math.max(h.length, ...rows.map((r) => (r[i] ?? "").length)));
  const line = (cells: readonly string[]) => cells.map((c, i) => (i === 0 ? c.padEnd(width[i]!) : c.padStart(width[i]!))).join("  ").trimEnd();
  return [line(head), line(width.map((w) => "-".repeat(w))), ...rows.map(line)];
}

const YIELD_HEAD = ["seeded", "tasks", "prio", "answers", "no rec", "filed", "acc", "low+", "med+", "pend", "low+/1k", "ord low+/1k", "ord cand/1k"];
function yieldCells(r: Row): string[] {
  const prio = r.priority_min === null ? "-" : r.priority_min === r.priority_max ? String(r.priority_min) : `${r.priority_min}-${r.priority_max}`;
  return [clip(r.label, 52), r.seeded || "-", num(r.tasks), prio, num(r.answers), num(r.answers_without_record), num(r.findings), num(r.accepted), num(r.low),
    num(r.medium), num(r.pending), rate(r.low_per_1000), rate(r.ordinary_low_per_1000), rate(r.ordinary_candidates_per_1000)];
}
const stockCells = (r: Row): string[] => [clip(r.label, 52), num(r.open), num(r.paused), num(r.answers_per_day), r.answers_per_day === null ? "-" : r.recent_days.toFixed(2), rate(r.stock_days)];

export function formatReport(r: Report): string {
  const c = r.counts;
  const out = [
    "Wave yield report. For maintainers: keep wave rows out of public text, never per target, not for dispatch (issue #63702).",
    `commit ${r.commit.slice(0, 11)} of ${r.committed_at}; export snapshot ${r.export_snapshot ?? "not stated (no manifest in the export directory)"}`,
    `read ${num(c.task_files)} task files (${num(c.question_task_files)} questions), ${num(c.null_results)} null results, ${num(c.findings)} findings`,
    "",
    `Yield per ${r.options.tranches ? "created_by_pr label" : "wave (created_by_pr without its tranche counter)"}, question task files only`,
    ...table([r.options.tranches ? "label" : "wave", ...YIELD_HEAD], r.waves.map(yieldCells)),
    "",
    "Yield per origin",
    ...table(["origin", ...YIELD_HEAD], [...r.origins, r.questions].map(yieldCells)),
    "",
    "Stock (rows with open or paused tasks)",
    ...table(["row", "open", "paused", "answers/day", "over days", "days of stock"], [...r.waves, ...r.origins, r.questions].filter((x) => x.open + x.paused > 0).map(stockCells)),
    "",
    "How to read it",
    "- answers: null results and findings that name the task, plus fulfilled slots that have no such record (no rec).",
    "- filed, acc, low+, med+, pend: findings filed for the row's tasks; accepted; accepted at low or above; at medium or above; not yet decided.",
    `- low+/1k: accepted low-or-above findings per 1,000 answers. Printed from ${MIN_RATE_ANSWERS} answers up.`,
    `- ord: the same without the ${r.options.top_finders} accounts that have the most accepted low-or-above findings. A wave's rate depends on whether they worked it, so compare waves on this column. cand adds pending findings that claim low or above.`,
    `- answers/day: linked answers dated in the last ${r.options.rate_days} full days and the commit's day so far, or since the row's first answer if that is later. days of stock: open tasks divided by that rate. open counts the export's states open and full (every slot leased).`,
    "- all question tasks: the sum of the origins above it down to the first origin that is not a question (sourcing, cross-checks, other, no task link).",
    "- Accepted counts are lower bounds while findings are pending: read pend and ord cand/1k before calling a wave empty.",
    ...r.notes.map((n) => `- ${n}`),
  ];
  return `${out.join("\n")}\n`;
}

// ---------------------------------------------------------------- Git object store

// Read only local objects, as scripts/ops/proof-inventory.ts does: no lazy fetch, replacement refs or user config.
const GIT_ENV = { PATH: process.env.PATH, GIT_CONFIG_GLOBAL: devNull, GIT_CONFIG_NOSYSTEM: "1", GIT_NO_LAZY_FETCH: "1", GIT_ALLOW_PROTOCOL: "", GIT_OPTIONAL_LOCKS: "0" };
const GIT = ["--no-replace-objects", "--literal-pathspecs"];

function git(repo: string, args: readonly string[]): string {
  return execFileSync("git", [...GIT, "-C", repo, ...args], { env: GIT_ENV, encoding: "utf8", maxBuffer: 512 * 1024 * 1024, stdio: ["ignore", "pipe", "pipe"] });
}

interface Blob {
  oid: string;
  path: string;
}

function listBlobs(repo: string, commit: string, dir: string, recursive: boolean, keep: RegExp): Blob[] {
  const out: Blob[] = [];
  for (const entry of git(repo, ["ls-tree", "-z", ...(recursive ? ["-r"] : []), "--full-tree", commit, "--", `${dir}/`]).split("\0")) {
    const m = /^100(?:644|755) blob ([0-9a-f]+)\t(.+)$/s.exec(entry);
    if (m && keep.test(m[2]!)) out.push({ oid: m[1]!, path: m[2]! });
  }
  return out;
}

/** Stream the blobs through one `git cat-file --batch` and hand each to `visit` as it arrives. */
async function eachBlob(repo: string, blobs: readonly Blob[], visit: (path: string, content: Buffer) => void): Promise<void> {
  if (blobs.length === 0) return;
  const child = spawn("git", [...GIT, "-C", repo, "cat-file", "--batch", "--buffer"], { env: GIT_ENV, stdio: ["pipe", "pipe", "inherit"] });
  const closed = new Promise<number | null>((done, fail) => {
    child.on("error", fail);
    child.on("close", done);
  });
  child.stdin.on("error", () => {}); // git that exits early closes the pipe; its exit code is reported below
  child.stdin.end(`${blobs.map((b) => b.oid).join("\n")}\n`);
  let seen = 0;
  let buf: Buffer = Buffer.alloc(0);
  try {
    for await (const chunk of child.stdout as AsyncIterable<Buffer>) {
      buf = buf.length === 0 ? chunk : Buffer.concat([buf, chunk]);
      let at = 0;
      for (;;) {
        const nl = buf.indexOf(10, at);
        if (nl < 0) break;
        const blob = blobs[seen];
        const header = buf.toString("latin1", at, nl).split(" ");
        const size = Number(header[2]);
        if (!blob || header[0] !== blob.oid || header[1] !== "blob" || !Number.isSafeInteger(size)) {
          throw new Error(`git cat-file answered "${header.join(" ")}" for ${blob?.path ?? "an object not asked for"}; a partial clone without its record blobs cannot be read, use a full clone`);
        }
        if (buf.length < nl + 1 + size + 1) break;
        visit(blob.path, buf.subarray(nl + 1, nl + 1 + size));
        at = nl + 1 + size + 1;
        seen++;
      }
      buf = buf.subarray(at);
    }
  } finally {
    child.kill();
  }
  const code = await closed;
  if (seen !== blobs.length) throw new Error(`git cat-file returned ${seen} of ${blobs.length} objects (exit ${code})`);
}

/** Front matter needs no body: decode a blob through its closing fence only. */
function head(content: Buffer): string {
  const fence = content.indexOf("\n---\n", 4);
  return content.toString("utf8", 0, fence < 0 ? content.length : fence + 5);
}

/** Every task file, null result and finding at `rev`, read from the object store of the repository at `repo`. */
export async function readCheckout(repo: string, rev: string): Promise<Checkout> {
  const commit = git(repo, ["rev-parse", "--verify", `${rev}^{commit}`]).trim();
  const committedAt = new Date(git(repo, ["log", "-1", "--format=%cI", commit]).trim());
  const tasks: TaskFile[] = [];
  const answers: Answer[] = [];
  let notRead = 0;
  const id = (path: string): string => /((?:TASK|FND)-\d+)(?:\/finding)?\.md$/.exec(path)![1]!;
  const each = (dir: string, recursive: boolean, keep: RegExp, keys: ReadonlySet<string>, visit: (path: string, fm: FrontMatter) => void): Promise<void> =>
    eachBlob(repo, listBlobs(repo, commit, dir, recursive, keep), (path, content) => {
      const fm = scanFrontMatter(head(content), keys);
      if (fm) visit(path, fm);
      else notRead++;
    });
  await Promise.all([
    each("tasks", false, /^tasks\/TASK-\d+\.md$/, TASK_KEYS, (path, fm) => tasks.push(taskOf(id(path), fm))),
    each("graveyard", false, /^graveyard\/GRV-\d+\.md$/, GRAVEYARD_KEYS, (_path, fm) => {
      const a = nullResultOf(fm);
      if (a) answers.push(a);
    }),
    each("findings", true, /^findings\/FND-\d+\/finding\.md$/, FINDING_KEYS, (path, fm) => answers.push(findingOf(id(path), fm))),
  ]);
  return { commit, committedAt, tasks, answers, notRead };
}

// ---------------------------------------------------------------- command line

const USAGE = `Usage: bun scripts/ops/wave-yield.ts --export <dir> [options]

Prints, per seeded wave and per origin of question tasks: tasks, answers, findings filed, accepted, low or above,
medium or above, pending, the rate for authors outside the best finders, and days of stock. Read-only.
For maintainers. Never per target, not in public text, and not for the site, the Task API or dispatch (issue #63702).

  --export <dir>      Directory with the site's static export: findings-index.json, tasks.json and their -part-N.json files
  --fetch             First download those files into <dir> from SITE_ORIGIN (86 MB on 2026-12-28; unchanged files are kept)
  --repo <dir>        Repository to read (default: this one). It needs the record blobs locally: a full clone
  --rev <commit>      Commit to read (default: HEAD)
  --tranches          One row per exact created_by_pr label instead of one per wave
  --min-tasks <n>     Fold waves with fewer task files into one row (default ${DEFAULT_OPTIONS.minTasks})
  --top-finders <n>   Accounts left out of the ordinary-author rate (default ${DEFAULT_OPTIONS.topFinders})
  --rate-days <n>     Full days the answer rate covers, besides the commit's day (default ${DEFAULT_OPTIONS.rateDays})
  --json <file>       Also write the whole report as JSON to a local file
`;

export interface Args extends ReportOptions {
  exportDir: string;
  fetch: boolean;
  repo: string;
  rev: string;
  json: string | null;
  help: boolean;
}

export function parseArgs(argv: readonly string[]): Args {
  const out: Args = { ...DEFAULT_OPTIONS, exportDir: "", fetch: false, repo: resolve(import.meta.dirname, "../.."), rev: "HEAD", json: null, help: false };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i]!;
    const value = (): string => {
      const v = argv[++i];
      if (v === undefined) throw new Error(`${a} needs a value`);
      return v;
    };
    const count = (): number => {
      const n = Number(value());
      if (!Number.isInteger(n) || n < 0) throw new Error(`${a} needs a whole number of 0 or more`);
      return n;
    };
    if (a === "--help" || a === "-h") out.help = true;
    else if (a === "--fetch") out.fetch = true;
    else if (a === "--tranches") out.tranches = true;
    else if (a === "--export") out.exportDir = resolve(value());
    else if (a === "--repo") out.repo = resolve(value());
    else if (a === "--rev") out.rev = value();
    else if (a === "--json") out.json = resolve(value());
    else if (a === "--min-tasks") out.minTasks = count();
    else if (a === "--top-finders") out.topFinders = count();
    else if (a === "--rate-days") out.rateDays = count();
    else throw new Error(`unknown argument ${a}`);
  }
  if (!out.help && !out.exportDir) throw new Error("--export <dir> is required");
  if (out.rev.startsWith("-")) throw new Error("--rev needs a commit");
  return out;
}

/** The report for these arguments. Writes nothing but the export files of `--fetch`. */
export async function run(args: Args, get: typeof fetch = fetch): Promise<Report> {
  if (args.fetch) {
    const origin = (process.env.SITE_ORIGIN ?? "https://shrincs.review").replace(/\/+$/, "");
    const got = await fetchExport(origin, args.exportDir, get);
    process.stderr.write(`export: ${got.downloaded} files downloaded from ${origin}, ${got.reused} unchanged\n`);
  }
  const data = loadExport(args.exportDir);
  return buildReport({ ...(await readCheckout(args.repo, args.rev)), export: data }, args);
}

async function main(argv: readonly string[]): Promise<void> {
  const args = parseArgs(argv);
  if (args.help) {
    process.stdout.write(USAGE);
    return;
  }
  const report = await run(args);
  process.stdout.write(formatReport(report));
  if (args.json) writeFileSync(args.json, `${JSON.stringify(report, null, 1)}\n`);
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(import.meta.filename)) {
  main(process.argv.slice(2)).catch((err: unknown) => {
    process.stderr.write(`wave-yield: ${(err as Error).message}\n`);
    process.exitCode = 1;
  });
}
