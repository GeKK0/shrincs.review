#!/usr/bin/env bun
// Limits register report (swarm-efficiency audit of 2026-12-28, action T06-A3).
//
// scripts/ops/limits-register.json lists the fixed size, count and time limits that the corpus grows toward. Several
// were found by failing in production between 2026-12-13 and 2026-12-27; nothing listed them or said how far away the
// next one was. This script measures use against each limit from public data, takes growth a day from two
// measurements about three days apart, and prints one table: cap, use, percent used, growth a day, days to the cap,
// and the file and line where the cap is set.
//
// Where the numbers come from (GET requests only, nothing is written anywhere):
//   - GitHub's tarball of main, at its tip and at the tip it had three days earlier (the head of the newest push run
//     of ci.yml from then). The stream is counted, not stored: compressed bytes, tar headers, files, directories and
//     file bytes. Those are the quantities the Lambda extractor (infra/lambdas/lib/tar.ts) and content sync
//     (rust-api/src/contentsync.rs, validate_tar_gz) limit.
//   - The "site.tgz limits check:" line that scripts/ops/check-site-archive-limits.ts prints in the log of every site
//     build that reaches its limit check, from the newest such build and from the newest one three days older.
//   - /api/v1/status/live, for the Task API's memory.
//
// It runs once a day in .github/workflows/limits.yml and never on a pull request. Use follows the size of the corpus,
// so as a merge check it would turn main red after a productive day and block the very change that fixes it.
//
// Exit status: 0 when nothing is flagged. 1 when a limit is at or above `flag.percent_used`, or closer than
// `flag.days_to_cap` days to its cap, or when something that should have been measured could not be. A flagged limit
// whose register entry has an `acknowledged` that still holds is reported as a warning and does not count. 2 for a
// usage error or a register that no longer matches the code.
//
// Usage:
//   bun scripts/ops/limits-report.ts [--repo owner/name] [--site https://shrincs.review]
//   bun scripts/ops/limits-report.ts --list     # the register with the current file:line of each cap; no network
// Reading the site build logs needs a GitHub token with Actions read access in GITHUB_TOKEN or GH_TOKEN.
import { appendFileSync, existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { Readable } from "node:stream";
import { createGunzip } from "node:zlib";

export const ROOT = resolve(import.meta.dirname, "..", "..");
export const REGISTER_FILE = "scripts/ops/limits-register.json";
export const REGISTER_SCHEMA = "shrincs-limits-register/1";
export const DEFAULT_REPO = "shrincsnet/shrincs.review";
export const DEFAULT_SITE = "https://shrincs.review";
export const GITHUB_API = "https://api.github.com";
/** The workflow, job and step whose log carries the size of the site archive. */
export const SITE_WORKFLOW = "site.yml";
export const SITE_BUILD_JOB = "build";
export const SITE_CHECK_STEP = "verify site.tgz fits site-deployer limits";
/** How many site builds one search looks at, newest first: one page of the list of runs. */
export const SITE_RUNS_PAGE = 20;
/** How many build logs (about 8 MB each) one search downloads. Builds that skipped the limit check are not opened. */
export const SITE_LOG_TRIES = 4;
/** The newest site figure may be this much older than the newest build before the report calls it out of date. */
export const SITE_STALE_DAYS = 1;
/** The workflow that runs on every push to main. The head of each of its push runs was the tip of main. */
export const PUSH_WORKFLOW = "ci.yml";
/** Two measurements closer together than this give no growth figure. */
export const MIN_SPAN_DAYS = 1;
/** One tarball download may take this long and is tried this often. */
export const TARBALL_TIMEOUT_MS = 6 * 60_000;
export const TARBALL_TRIES = 2;
/**
 * All requests of one run end by this time, so the table is printed, with what could not be measured named, before
 * the workflow's own 30-minute limit stops the job without one.
 */
export const RUN_BUDGET_MS = 25 * 60_000;

const MIB = 1024 * 1024;
const DAY_MS = 86_400_000;

/** What this script can measure. A register entry names one of these, or null when nothing public shows its use. */
export const MEASURES = [
  "tarball.compressed_bytes",
  "tarball.headers",
  "tarball.entries",
  "tarball.file_bytes",
  "site.compressed_bytes",
  "site.unpacked_bytes",
  "site.files",
  "api.peak_rss_bytes",
] as const;
export type Measure = (typeof MEASURES)[number];
export const UNITS = ["bytes", "count", "seconds", "MiB", "GiB"] as const;
export type Unit = (typeof UNITS)[number];

export interface DefinedAt {
  file: string;
  /** Exact text of the constant on one line of `file`; runs of spaces and tabs count as one space. */
  text: string;
  /** The part of `text` that holds the number: whole numbers joined by `*`, each with an optional K, M or G (x1024). */
  value: string;
  /**
   * Optional, for a constant such as `default = 128`: text of the one line that opens the block it is in. The constant
   * is then looked for in that block only: the lines below `after` that are indented deeper than it.
   */
  after?: string;
}

/**
 * A flag someone has seen and is working on. It keeps the limit from failing the run while use is at or below
 * `up_to_percent` and through the end of the day `until` (UTC). It never covers a limit that is past its cap.
 */
export interface Acknowledged {
  up_to_percent: number;
  /** YYYY-MM-DD. */
  until: string;
  /** What is being done about it, in a sentence. */
  reason: string;
}

export interface Limit {
  id: string;
  name: string;
  cap: number;
  unit: Unit;
  defined: DefinedAt[];
  measure: Measure | null;
  /** Use is the measurement divided by this (bytes to seconds at an assumed speed). Needs `estimate`. */
  divide_by?: number;
  /** What the estimate rests on, in a sentence. */
  estimate?: string;
  /** Why nothing here measures it. Required when `measure` is null. */
  not_measured?: string;
  acknowledged?: Acknowledged;
  stops: string;
  raise: string;
}

export interface Register {
  schema: string;
  about: string;
  flag: { percent_used: number; days_to_cap: number; slope_days: number };
  limits: Limit[];
}

// ---- the register ---------------------------------------------------------------------------------------------------

/** `2 * 1024 * 1024 * 1024`, `800_000`, `48G`: a product of whole numbers, as the constants are written. */
export function evalValue(expr: string): number {
  let out = 1;
  for (const part of expr.split("*")) {
    const m = /^(\d[\d_]*)([KMG]?)$/.exec(part.trim());
    if (!m) throw new Error(`"${expr}" is not a product of whole numbers`);
    out *= Number(m[1]!.replaceAll("_", "")) * 1024 ** " KMG".indexOf(m[2] || " ");
  }
  return out;
}

const squash = (s: string) => s.replace(/\s+/g, " ").trim();
const WORD = /[A-Za-z0-9_]/;

/** Whether `line` holds `text` as a whole: `default = 128` is not found in `default = 1280`. */
export function holds(line: string, text: string): boolean {
  if (text === "") return false;
  for (let i = line.indexOf(text); i >= 0; i = line.indexOf(text, i + 1)) {
    const before = line[i - 1] ?? " ";
    const after = line[i + text.length] ?? " ";
    const joinedBefore = WORD.test(before) && WORD.test(text[0]!);
    const joinedAfter = WORD.test(after) && WORD.test(text[text.length - 1]!);
    if (!joinedBefore && !joinedAfter) return true;
  }
  return false;
}

const isText = (v: unknown): v is string => typeof v === "string" && v.trim() !== "";
const isCount = (v: unknown): v is number => typeof v === "number" && Number.isFinite(v) && v > 0;
/** A calendar day as YYYY-MM-DD: 2027-02-30 is not one. */
const isDay = (v: unknown): v is string =>
  typeof v === "string" && /^\d{4}-\d\d-\d\d$/.test(v) && !Number.isNaN(Date.parse(v)) && new Date(Date.parse(v)).toISOString().startsWith(v);

/** Problems in the register's own shape and arithmetic. Empty when it is sound. Reads no other file. */
export function registerProblems(raw: unknown): string[] {
  const problems: string[] = [];
  const reg = raw as Partial<Register> | null;
  if (!reg || typeof reg !== "object") return ["the register is not a JSON object"];
  if (reg.schema !== REGISTER_SCHEMA) problems.push(`schema must be "${REGISTER_SCHEMA}"`);
  if (!isText(reg.about)) problems.push("about must say what the file is");
  const flag = reg.flag;
  if (!flag || !isCount(flag.percent_used) || !isCount(flag.days_to_cap) || !isCount(flag.slope_days)) {
    problems.push("flag needs positive percent_used, days_to_cap and slope_days");
  }
  if (!Array.isArray(reg.limits) || reg.limits.length === 0) return [...problems, "limits must be a list with entries"];
  const seen = new Set<string>();
  for (const [i, limit] of reg.limits.entries()) {
    const at = isText(limit?.id) ? limit.id : `limits[${i}]`;
    const bad = (what: string) => problems.push(`${at}: ${what}`);
    if (!limit || typeof limit !== "object") {
      bad("not an object");
      continue;
    }
    if (!isText(limit.id) || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(limit.id)) bad("id must be lower-case words joined by hyphens");
    else if (seen.has(limit.id)) bad("id is used twice");
    else seen.add(limit.id);
    for (const key of ["name", "stops", "raise"] as const) if (!isText(limit[key])) bad(`${key} is missing`);
    if (!isCount(limit.cap)) bad("cap must be a positive number");
    if (!UNITS.includes(limit.unit)) bad(`unit must be one of ${UNITS.join(", ")}`);
    if (limit.measure === null) {
      if (!isText(limit.not_measured)) bad("measure is null, so not_measured must say why");
    } else if (!MEASURES.includes(limit.measure)) {
      bad(`measure must be null or one of ${MEASURES.join(", ")}`);
    } else if (limit.unit === "MiB" || limit.unit === "GiB") {
      bad("a measured limit is in bytes, count or seconds");
    }
    if (limit.divide_by !== undefined && (!isCount(limit.divide_by) || !isText(limit.estimate))) {
      bad("divide_by must be a positive number and needs estimate to say what it rests on");
    }
    const ack = limit.acknowledged;
    if (ack !== undefined) {
      if (limit.measure === null) bad("acknowledged needs a measured limit");
      if (!isCount(ack?.up_to_percent) || ack.up_to_percent >= 100) bad("acknowledged.up_to_percent must be above 0 and below 100");
      if (!isDay(ack?.until)) bad("acknowledged.until must be a day, YYYY-MM-DD");
      if (!isText(ack?.reason)) bad("acknowledged.reason must say what is being done");
    }
    if (!Array.isArray(limit.defined) || limit.defined.length === 0) {
      bad("defined must name at least one place in the code");
      continue;
    }
    let product = 1;
    for (const d of limit.defined) {
      if (!isText(d?.file) || !isText(d.text) || !isText(d.value) || (d.after !== undefined && !isText(d.after))) {
        bad("each defined entry needs file, text and value");
        product = Number.NaN;
        continue;
      }
      if (!holds(squash(d.text), squash(d.value))) bad(`value "${d.value}" is not part of text "${d.text}"`);
      try {
        product *= evalValue(d.value);
      } catch (e) {
        bad((e as Error).message);
        product = Number.NaN;
      }
    }
    if (!Number.isNaN(product) && product !== limit.cap) bad(`cap is ${limit.cap} but the values in defined multiply to ${product}`);
  }
  return problems;
}

export class RegisterError extends Error {}

export function loadRegister(root: string = ROOT): Register {
  let raw: unknown;
  try {
    raw = JSON.parse(readFileSync(join(root, REGISTER_FILE), "utf8"));
  } catch (e) {
    throw new RegisterError(`${REGISTER_FILE}: ${(e as Error).message}`);
  }
  const problems = registerProblems(raw);
  if (problems.length) throw new RegisterError(`${REGISTER_FILE}:\n${problems.map((p) => `  ${p}`).join("\n")}`);
  return raw as Register;
}

/** The 1-based line of `d.file` that holds the constant. Throws when it is missing, changed or on more than one line. */
export function locate(root: string, d: DefinedAt): number {
  const path = join(root, d.file);
  if (!existsSync(path)) throw new RegisterError(`${d.file}: no such file`);
  const raw = readFileSync(path, "utf8").split("\n");
  const lines = raw.map(squash);
  const find = (text: string, from: number, to: number) => {
    const wanted = squash(text);
    const hits: number[] = [];
    for (let i = from; i < to; i++) if (holds(lines[i]!, wanted)) hits.push(i);
    return hits;
  };
  let from = 0;
  let to = lines.length;
  if (d.after !== undefined) {
    const heads = find(d.after, 0, lines.length);
    if (heads.length !== 1) throw new RegisterError(`${d.file}: "${d.after}" is on ${heads.length} lines, expected exactly one`);
    const indent = (i: number) => raw[i]!.length - raw[i]!.trimStart().length;
    from = heads[0]! + 1;
    to = from;
    while (to < lines.length && (lines[to] === "" || indent(to) > indent(heads[0]!))) to++;
  }
  const hits = find(d.text, from, to);
  if (hits.length !== 1) {
    const where = d.after === undefined ? "" : ` in the block under "${d.after}"`;
    throw new RegisterError(
      `${d.file}: "${d.text}" is on ${hits.length} lines${where}, expected exactly one. The constant changed, moved to another file or was removed: update ${REGISTER_FILE}`,
    );
  }
  return hits[0]! + 1;
}

/** `file:line` of every place that sets the limit. */
export function definedAt(root: string, limit: Limit): string[] {
  return limit.defined.map((d) => `${d.file}:${locate(root, d)}`);
}

// ---- counting a tar.gz stream ----------------------------------------------------------------------------------------

export interface TarCounts {
  /** Bytes of the .tar.gz as downloaded. */
  compressedBytes: number;
  /** Bytes of the tar stream after gunzip, headers and padding included. */
  streamBytes: number;
  /** Every tar header, metadata headers included: what infra/lambdas/lib/tar.ts counts against `maxEntries`. */
  headers: number;
  files: number;
  dirs: number;
  /** Sum of the sizes of regular files. */
  fileBytes: number;
}

const PAX_MAX_BYTES = MIB;
const roundUp512 = (n: number) => n + ((512 - (n % 512)) % 512);

function headerSize(h: Buffer): number {
  if ((h[124]! & 0x80) !== 0) {
    // base-256, for sizes that do not fit eleven octal digits
    let n = h[124]! & 0x3f;
    for (let i = 125; i < 136; i++) n = n * 256 + h[i]!;
    if (!Number.isSafeInteger(n)) throw new Error("tar: entry size is not a safe integer");
    return n;
  }
  const text = h.toString("latin1", 124, 136).replace(/\0.*$/s, "").trim();
  if (text === "") return 0;
  if (!/^[0-7]+$/.test(text)) throw new Error("tar: malformed size field");
  return Number.parseInt(text, 8);
}

/** `size=` of a pax extended header, which overrides the size field of the entry that follows. */
function paxSize(data: Buffer): number | undefined {
  let size: number | undefined;
  for (let i = 0; i < data.length;) {
    const space = data.indexOf(0x20, i);
    if (space < 0) break;
    const length = Number(data.toString("latin1", i, space));
    if (!Number.isSafeInteger(length) || length <= space - i + 1 || i + length > data.length) break;
    const record = data.toString("utf8", space + 1, i + length - 1);
    if (record.startsWith("size=") && /^\d+$/.test(record.slice(5))) size = Number(record.slice(5));
    i += length;
  }
  return size;
}

/** Read a .tar.gz stream to its end and count it. Nothing is written or kept. */
export async function countTarGz(source: AsyncIterable<Uint8Array>): Promise<TarCounts> {
  const c: TarCounts = { compressedBytes: 0, streamBytes: 0, headers: 0, files: 0, dirs: 0, fileBytes: 0 };
  const input = Readable.from(
    (async function* () {
      for await (const chunk of source) {
        c.compressedBytes += chunk.length;
        yield chunk;
      }
    })(),
  );
  const gunzip = createGunzip();
  input.on("error", (e) => gunzip.destroy(e));
  input.pipe(gunzip);

  let carry: Buffer | undefined; // the start of a header that a chunk boundary cut
  let skip = 0; // data and padding of the current entry still to pass
  let pax: { left: number; parts: Buffer[] } | undefined; // data of a pax "x" entry being read
  let nextSize: number | undefined; // size= from the last pax "x" entry
  let ended = false;

  const header = (h: Buffer) => {
    if (h[0] === 0 && h.every((b) => b === 0)) {
      ended = true; // the end-of-archive marker
      return;
    }
    if (h.toString("latin1", 257, 262) !== "ustar") throw new Error("tar: not a tar header");
    c.headers++;
    const type = String.fromCharCode(h[156]!);
    const size = headerSize(h);
    if (type === "x" || type === "g" || type === "L" || type === "K") {
      if (type === "x" && size > 0 && size <= PAX_MAX_BYTES) pax = { left: size, parts: [] };
      skip = roundUp512(size);
      return;
    }
    const real = nextSize ?? size;
    nextSize = undefined;
    if (type === "0" || type === "\0" || type === "7") {
      c.files++;
      c.fileBytes += real;
    } else if (type === "5") {
      c.dirs++;
    }
    skip = roundUp512(real);
  };

  const take = (chunk: Buffer) => {
    c.streamBytes += chunk.length;
    let at = 0;
    while (at < chunk.length && !ended) {
      if (skip > 0) {
        const n = Math.min(skip, chunk.length - at);
        if (pax && pax.left > 0) {
          const k = Math.min(n, pax.left);
          pax.parts.push(Buffer.from(chunk.subarray(at, at + k)));
          pax.left -= k;
        }
        at += n;
        skip -= n;
        if (skip === 0 && pax) {
          nextSize = paxSize(Buffer.concat(pax.parts));
          pax = undefined;
        }
        continue;
      }
      const need = 512 - (carry?.length ?? 0);
      const part = chunk.subarray(at, at + need);
      at += part.length;
      const block = carry ? Buffer.concat([carry, part]) : part;
      if (block.length < 512) {
        carry = Buffer.from(block);
        break;
      }
      carry = undefined;
      header(block);
    }
  };

  try {
    for await (const chunk of gunzip as AsyncIterable<Buffer>) take(chunk);
  } finally {
    input.destroy();
  }
  if (skip > 0 || carry) throw new Error("tar: the stream ended inside an entry");
  return c;
}

// ---- measuring ------------------------------------------------------------------------------------------------------

export interface Point {
  /** ISO time the value belongs to. */
  at: string;
  value: number;
}
export interface Series {
  now?: Point;
  /** The same measurement about `flag.slope_days` days earlier. */
  earlier?: Point;
}
export interface SourceResult {
  name: "tarball" | "site" | "api";
  series: Partial<Record<Measure, Series>>;
  /** The cap the running system reports, where it reports one. */
  deployedCap: Partial<Record<Measure, number>>;
  notes: string[];
  /** Set when something this source should have measured is missing. */
  error?: string;
}

export type Fetch = (url: string, init?: { headers?: Record<string, string>; redirect?: "follow" | "manual"; signal?: AbortSignal }) => Promise<Response>;

export interface Net {
  fetch: Fetch;
  repo: string;
  site: string;
  token?: string;
  /** Aborts when the run's time budget is spent. */
  deadline: AbortSignal;
  pause: (ms: number) => Promise<void>;
  progress: (line: string) => void;
}

/** A signal for one request: its own time limit, or the end of the run's budget, whichever comes first. */
const limit = (net: Net, ms: number) => AbortSignal.any([net.deadline, AbortSignal.timeout(ms)]);

const message = (e: unknown) => (e instanceof Error ? e.message : String(e));
const isoSeconds = (ms: number) => new Date(ms).toISOString().replace(/\.\d{3}Z$/, "Z");

function githubHeaders(net: Net): Record<string, string> {
  const headers: Record<string, string> = {
    Accept: "application/vnd.github+json",
    "X-GitHub-Api-Version": "2022-11-28",
    "User-Agent": "shrincs-limits-report",
  };
  if (net.token) headers.Authorization = `Bearer ${net.token}`;
  return headers;
}

/** Up to `tries` attempts. A 4xx answer is final: asking again does not change it. */
async function attempt<T>(net: Net, what: string, work: () => Promise<T>, tries = 3): Promise<T> {
  let last: unknown;
  for (let i = 0; i < tries; i++) {
    if (i > 0) await net.pause(2_000 * i);
    try {
      return await work();
    } catch (e) {
      last = e;
      if (e instanceof Refused || net.deadline.aborted) break;
    }
  }
  throw new Error(`${what}: ${net.deadline.aborted ? "the run's time budget was spent" : message(last)}`, { cause: last });
}

class Refused extends Error {
  constructor(
    readonly status: number,
    readonly rateLimited = false,
  ) {
    super(rateLimited ? `HTTP ${status} (GitHub's rate limit)` : `HTTP ${status}`);
  }
}

/** The 4xx status that ended an `attempt`, if one did. */
const refusedWith = (e: unknown): number | undefined => (e instanceof Error && e.cause instanceof Refused ? e.cause.status : undefined);

function check(res: Response): Response {
  if (res.ok) return res;
  void res.body?.cancel().catch(() => {});
  // GitHub answers 403 when its rate limit is spent, with no requests remaining or a retry-after header.
  const rateLimited = res.status === 403 && (res.headers.get("x-ratelimit-remaining") === "0" || res.headers.has("retry-after"));
  throw res.status >= 400 && res.status < 500 && res.status !== 429 ? new Refused(res.status, rateLimited) : new Error(`HTTP ${res.status}`);
}

// Text from a reply goes to the job log and the job summary, where a line break could start a workflow command and
// markup could draw a link. So nothing from a reply is printed as it came: a time is parsed and written again, a
// name must be one plain word, a number must be a number.
const TIMESTAMP = /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?(Z|[+-]\d\d:\d\d)$/;
const stamp = (v: unknown): string | undefined => (typeof v === "string" && TIMESTAMP.test(v) && !Number.isNaN(Date.parse(v)) ? isoSeconds(Date.parse(v)) : undefined);
const word = (v: unknown): string | undefined => (typeof v === "string" && /^[A-Za-z0-9_.-]{1,40}$/.test(v) ? v : undefined);
const finite = (v: unknown): number | undefined => (typeof v === "number" && Number.isFinite(v) ? v : undefined);

async function githubJson<T>(net: Net, path: string): Promise<T> {
  return attempt(net, `GET ${path}`, async () => {
    const res = check(await net.fetch(`${GITHUB_API}${path}`, { headers: githubHeaders(net), signal: limit(net, 30_000) }));
    return (await res.json()) as T;
  });
}

/**
 * A GitHub download that answers with a redirect to another host (the tarball, a job log). The redirect is followed
 * by hand so the token goes to api.github.com only.
 */
async function githubDownload(net: Net, path: string, timeoutMs: number): Promise<Response> {
  const signal = limit(net, timeoutMs);
  const first = await net.fetch(`${GITHUB_API}${path}`, { headers: githubHeaders(net), redirect: "manual", signal });
  const to = first.status >= 300 && first.status < 400 ? first.headers.get("location") : null;
  if (!to) return check(first);
  void first.body?.cancel().catch(() => {});
  if (!to.startsWith("https://")) throw new Error("redirect to a location that is not https");
  return check(await net.fetch(to, { headers: { "User-Agent": "shrincs-limits-report" }, signal }));
}

const SHA = /^[0-9a-f]{40}$/;
interface CommitRef {
  sha: string;
  date: string;
}

function commitRef(sha: unknown, date: unknown): CommitRef {
  const at = stamp(date);
  if (typeof sha !== "string" || !SHA.test(sha) || at === undefined) throw new Error("GitHub returned a commit without a sha or date");
  return { sha, date: at };
}

/** The tip of main: the first commit GitHub lists for the branch. */
async function tipOfMain(net: Net): Promise<CommitRef | undefined> {
  const list = await githubJson<{ sha?: unknown; commit?: { committer?: { date?: unknown } | null } | null }[]>(net, `/repos/${net.repo}/commits?sha=main&per_page=1`);
  const first = Array.isArray(list) ? list[0] : undefined;
  return first ? commitRef(first.sha, first.commit?.committer?.date) : undefined;
}

/**
 * The tip main had at `untilMs`: the head of the newest push run of ci.yml on main created at or before that time,
 * with the date of that commit.
 *
 * Not `GET /commits?sha=main&until=`: that answers with the newest commit by date among all that main contains now,
 * and that is normally a contributor's pull request commit, written before `untilMs` and merged after it. Its tree is
 * an older main (the one it was branched from, minutes to a day older than its date) plus one record. Three runs on
 * 2026-12-28 picked such commits, 32 minutes, 3 h 11 min and 25 h 23 min stale, and read 14.3, 13.1 and 10.6 days
 * to the same cap within 45 minutes.
 */
async function pastTipOfMain(net: Net, untilMs: number): Promise<CommitRef | undefined> {
  const created = encodeURIComponent(`<=${isoSeconds(untilMs)}`);
  const page = await githubJson<{ workflow_runs?: { head_sha?: unknown; head_commit?: { timestamp?: unknown } | null }[] }>(
    net,
    `/repos/${net.repo}/actions/workflows/${PUSH_WORKFLOW}/runs?branch=main&event=push&per_page=1&created=${created}`,
  );
  const run = Array.isArray(page?.workflow_runs) ? page.workflow_runs[0] : undefined;
  return run ? commitRef(run.head_sha, run.head_commit?.timestamp) : undefined;
}

async function countTarball(net: Net, sha: string): Promise<TarCounts> {
  return attempt(net, `tarball of ${sha.slice(0, 10)}`, async () => {
    net.progress(`reading the tarball of main at ${sha.slice(0, 10)}`);
    const res = await githubDownload(net, `/repos/${net.repo}/tarball/${sha}`, TARBALL_TIMEOUT_MS);
    if (!res.body) throw new Error("empty answer");
    return countTarGz(res.body as unknown as AsyncIterable<Uint8Array>);
  }, TARBALL_TRIES);
}

function put(out: SourceResult, measure: Measure, which: "now" | "earlier", at: string, value: number): void {
  (out.series[measure] ??= {})[which] = { at, value };
}

function putTarball(out: SourceResult, which: "now" | "earlier", commit: CommitRef, c: TarCounts): void {
  put(out, "tarball.compressed_bytes", which, commit.date, c.compressedBytes);
  put(out, "tarball.headers", which, commit.date, c.headers);
  // Content sync counts regular files and directories (validate_tar_gz in rust-api/src/contentsync.rs).
  put(out, "tarball.entries", which, commit.date, c.files + c.dirs);
  // An upper bound for the Lambdas: they skip files above their per-file limit, and two of them keep a part only.
  put(out, "tarball.file_bytes", which, commit.date, c.fileBytes);
  out.notes.push(
    `Tarball of main at ${commit.sha.slice(0, 10)} (${commit.date}): ${show(c.compressedBytes, "bytes")} compressed, ${show(c.files, "count")} files, ${show(c.dirs, "count")} directories, ${show(c.headers, "count")} tar headers, ${show(c.fileBytes, "bytes")} of file bytes.`,
  );
}

export async function measureTarball(net: Net, slopeDays: number): Promise<SourceResult> {
  const out: SourceResult = { name: "tarball", series: {}, deployedCap: {}, notes: [] };
  let head: CommitRef | undefined;
  try {
    head = await tipOfMain(net);
    if (!head) throw new Error("main has no commit");
    putTarball(out, "now", head, await countTarball(net, head.sha));
  } catch (e) {
    out.error = message(e);
    return out;
  }
  try {
    const before = await pastTipOfMain(net, Date.parse(head.date) - slopeDays * DAY_MS);
    if (before && before.sha !== head.sha) putTarball(out, "earlier", before, await countTarball(net, before.sha));
    else out.notes.push(`No push to main is ${slopeDays} days older than its tip, so the tarball has no growth figure.`);
  } catch (e) {
    out.error = `the earlier measurement failed, so there is no growth figure: ${message(e)}`;
  }
  return out;
}

export interface SiteCheck {
  at?: string;
  compressedBytes: number;
  unpackedBytes: number;
  files: number;
}

/** The last "site.tgz limits check:" line of a site build log (see formatCheckLines in check-site-archive-limits.ts). */
export function parseSiteCheckLine(log: string): SiteCheck | undefined {
  const line = /^(?:\uFEFF?(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)[.\d]*Z )?site\.tgz limits check: compressed=(\d+(?:\.\d+)?)\/\d+ MiB, uncompressed=(\d+(?:\.\d+)?)\/\d+ MiB, files=(\d+)\/\d+/gm;
  let last: RegExpExecArray | undefined;
  for (const m of log.matchAll(line)) last = m;
  if (!last) return undefined;
  return {
    ...(last[1] ? { at: `${last[1]}Z` } : {}),
    compressedBytes: Math.round(Number(last[2]) * MIB),
    unpackedBytes: Math.round(Number(last[3]) * MIB),
    files: Number(last[4]),
  };
}

interface SiteRun {
  id: number;
  conclusion: string | null;
  created_at: string;
  updated_at: string;
}
interface SiteJob {
  id: number;
  name: string;
  steps?: { name?: string; conclusion?: string | null }[] | null;
}
interface SitePoint {
  run: SiteRun;
  check: SiteCheck;
  at: string;
}
interface SiteSearch {
  point?: SitePoint;
  /** Builds passed over before `point`: cancelled, ended before the limit check, or their log has no line. */
  passed: number;
  /** When the newest of those was created. */
  newestPassed?: string;
  /** The search read SITE_LOG_TRIES logs without finding the line and stopped before the end of `runs`. */
  capped?: boolean;
}

/** One page of completed site runs on main, newest first; with `beforeMs`, only those created at or before it. */
async function siteRuns(net: Net, beforeMs?: number): Promise<SiteRun[]> {
  const created = beforeMs === undefined ? "" : `&created=${encodeURIComponent(`<=${isoSeconds(beforeMs)}`)}`;
  const page = await githubJson<{ workflow_runs?: SiteRun[] }>(
    net,
    `/repos/${net.repo}/actions/workflows/${SITE_WORKFLOW}/runs?branch=main&status=completed&per_page=${SITE_RUNS_PAGE}${created}`,
  );
  return (Array.isArray(page?.workflow_runs) ? page.workflow_runs : []).filter((r) => Number.isSafeInteger(r?.id));
}

/**
 * The newest of `runs` whose build log has the limits line.
 *
 * The line is printed by the limit check, the last step but one of the build. A build that failed earlier skipped
 * that step, and GitHub's list of the run's jobs says so, so its log is not downloaded. Eight builds in a row did
 * that from 2026-12-25 17:47Z to 2026-12-26 17:10Z: a search that opened the four newest logs and stopped found
 * nothing there, and the report lost its growth figure without saying so.
 */
async function sitePoint(net: Net, runs: SiteRun[]): Promise<SiteSearch> {
  const search: SiteSearch = { passed: 0 };
  let opened = 0;
  for (const run of runs) {
    // A skipped run built nothing: it is not a build, and the figures are no older for it.
    if (run.conclusion === "skipped") continue;
    // A cancelled run is passed over without a request. A newer push cancels a push build, and a build cut by
    // timeout-minutes ends as cancelled too (site.yml: the 2026-12-24 20:26Z and 2026-12-25 00:41Z builds). It still
    // counts, so figures older than a day of cancelled builds are called stale. A failed run may have printed the
    // line: the limit check fails at the cap.
    if (run.conclusion !== "success" && run.conclusion !== "failure") {
      search.passed++;
      search.newestPassed ??= stamp(run.created_at);
      continue;
    }
    const jobs = await githubJson<{ jobs?: SiteJob[] }>(net, `/repos/${net.repo}/actions/runs/${run.id}/jobs?per_page=30`);
    const job = (Array.isArray(jobs?.jobs) ? jobs.jobs : []).find((j) => j?.name === SITE_BUILD_JOB && Number.isSafeInteger(j.id));
    const step = (Array.isArray(job?.steps) ? job.steps : []).find((st) => st?.name === SITE_CHECK_STEP);
    let found: SiteCheck | undefined;
    if (job && (step?.conclusion === "success" || step?.conclusion === "failure")) {
      if (opened === SITE_LOG_TRIES) {
        search.capped = true;
        break;
      }
      opened++;
      net.progress(`reading the build log of site run ${run.id}`);
      try {
        found = parseSiteCheckLine(await attempt(net, `log of site run ${run.id}`, async () => (await githubDownload(net, `/repos/${net.repo}/actions/jobs/${job.id}/logs`, 120_000)).text()));
      } catch (e) {
        // GitHub answers 404 or 410 for a log it has deleted: a build without the line, not the end of the search.
        if (refusedWith(e) !== 404 && refusedWith(e) !== 410) throw e;
      }
    }
    const at = stamp(found?.at) ?? stamp(run.updated_at);
    if (found && at !== undefined) return { ...search, point: { run, check: found, at } };
    search.passed++;
    search.newestPassed ??= stamp(run.created_at);
  }
  return search;
}

const runsText = (n: number) => (n === 1 ? "1 completed site run" : `${n} completed site runs`);
const LIMITS_LINE = 'a "site.tgz limits check:" line in its log';
/** What a search that found no line looked through: the runs, or only the logs it read when it stopped at the cap. */
const searched = (s: SiteSearch, runs: string) =>
  s.capped ? `none of the ${SITE_LOG_TRIES} build logs read (the most one search reads), among ${runs},` : `none of ${runs}`;

export async function measureSite(net: Net, slopeDays: number): Promise<SourceResult> {
  const out: SourceResult = { name: "site", series: {}, deployedCap: {}, notes: [] };
  const fail = (text: string) => {
    out.error = out.error === undefined ? text : `${out.error}; ${text}`;
  };
  const record = (which: "now" | "earlier", p: SitePoint) => {
    put(out, "site.compressed_bytes", which, p.at, p.check.compressedBytes);
    put(out, "site.unpacked_bytes", which, p.at, p.check.unpackedBytes);
    put(out, "site.files", which, p.at, p.check.files);
    out.notes.push(
      `Build log of site run ${p.run.id} (${p.at}; the run ended in ${p.run.conclusion}): ${show(p.check.compressedBytes, "bytes")} compressed, ${show(p.check.unpackedBytes, "bytes")} unpacked, ${show(p.check.files, "count")} files.`,
    );
  };
  let now: SitePoint | undefined;
  try {
    const runs = await siteRuns(net);
    const search = await sitePoint(net, runs);
    now = search.point;
    if (!now) throw new Error(runs.length === 0 ? "GitHub lists no completed site run on main" : `${searched(search, `the newest ${runsText(runs.length)}`)} has ${LIMITS_LINE}`);
    record("now", now);
    if (search.passed > 0) {
      // The figures in the table are older than the newest build. Say so, and call it unmeasured when it is by much.
      const days = search.newestPassed === undefined ? 0 : (Date.parse(search.newestPassed) - Date.parse(now.at)) / DAY_MS;
      const text = `${search.passed === 1 ? "the newest site build" : `the newest ${search.passed} site builds`} left no limits figure (cancelled, or ended before the limit check), so the site archive figures are from ${now.at}`;
      if (days > SITE_STALE_DAYS) fail(`${text}, ${days.toFixed(1)} days before the newest build`);
      else out.notes.push(`${text[0]!.toUpperCase()}${text.slice(1)}.`);
    }
  } catch (e) {
    // The Actions endpoints answer 401, 403 or 404 to a token without Actions read access, and to no token at all.
    // A 403 for GitHub's rate limit says so in its message instead.
    const status = refusedWith(e);
    const rateLimited = e instanceof Error && e.cause instanceof Refused && e.cause.rateLimited;
    out.error = !rateLimited && (status === 401 || status === 403 || status === 404) ? `${message(e)} (reading build logs needs a GitHub token with Actions read access)` : message(e);
    return out;
  }
  try {
    const runs = await siteRuns(net, Date.parse(now.at) - slopeDays * DAY_MS);
    const search = await sitePoint(net, runs);
    const earlier = search.point;
    if (earlier) record("earlier", earlier);
    else if (runs.length === 0) out.notes.push(`No site run is ${slopeDays} days older than the newest figure, so the site archive has no growth figure.`);
    // Older runs exist, so a growth figure was due. Without one, a limit flagged only for its days to the cap goes unflagged.
    else fail(`${searched(search, `the ${runsText(runs.length)} from ${slopeDays} days before the newest figure or earlier`)} has ${LIMITS_LINE}, so there is no growth figure`);
  } catch (e) {
    fail(`the earlier measurement failed, so there is no growth figure: ${message(e)}`);
  }
  return out;
}

interface LiveStatus {
  generated_at?: unknown;
  service?: {
    started_at?: unknown;
    content_sync?: { age_seconds?: unknown; last_outcome?: unknown } | null;
    memory_detail?: {
      at?: unknown;
      peak_rss_mb?: unknown;
      cgroup?: { peak_mb?: unknown; max_mb?: unknown; events?: { oom_kill?: unknown } | null } | null;
    } | null;
  } | null;
}

export async function measureApi(net: Net): Promise<SourceResult> {
  const out: SourceResult = { name: "api", series: {}, deployedCap: {}, notes: [] };
  try {
    const url = `${net.site}/api/v1/status/live`;
    const live = await attempt(net, `GET ${url}`, async () => {
      const res = check(await net.fetch(url, { headers: { Accept: "application/json", "User-Agent": "shrincs-limits-report" }, signal: limit(net, 30_000) }));
      return (await res.json()) as LiveStatus | null;
    });
    const detail = live?.service?.memory_detail;
    const at = stamp(detail?.at) ?? stamp(live?.generated_at);
    const peak = finite(detail?.peak_rss_mb);
    if (peak === undefined || at === undefined) throw new Error("the live status has no service.memory_detail.peak_rss_mb");
    put(out, "api.peak_rss_bytes", "now", at, peak * MIB);
    const cgroup = detail?.cgroup;
    const max = finite(cgroup?.max_mb);
    const cgroupPeak = finite(cgroup?.peak_mb);
    if (max !== undefined) out.deployedCap["api.peak_rss_bytes"] = max * MIB;
    out.notes.push(
      `Task API at ${at}: the process peaked at ${show(peak * MIB, "bytes")} since it started (${stamp(live?.service?.started_at) ?? "start time not reported"}). `
      + `Its cgroup, page cache included, peaked at ${cgroupPeak === undefined ? "an unreported figure" : show(cgroupPeak * MIB, "bytes")}; `
      + `kernel kills counted by the cgroup: ${finite(cgroup?.events?.oom_kill) ?? "not reported"}. One sample: no growth figure.`,
    );
    const sync = live?.service?.content_sync;
    // The newest content.sync entry of the audit log: an attempt, imported or failed. Shown for context; it is not a limit.
    if (sync) out.notes.push(`Content sync, for context: its last attempt was ${finite(sync.age_seconds) ?? "?"} s before that sample and ended in "${word(sync.last_outcome) ?? "not reported"}".`);
  } catch (e) {
    out.error = message(e);
  }
  return out;
}

// ---- the table ------------------------------------------------------------------------------------------------------

function grouped(n: number, digits: number): string {
  const [whole, fraction] = Math.abs(n).toFixed(digits).split(".");
  return `${n < 0 ? "-" : ""}${whole!.replace(/\B(?=(\d{3})+(?!\d))/g, ",")}${fraction ? `.${fraction}` : ""}`;
}

/** A value for people: bytes as MiB, counts with separators. */
export function show(value: number, unit: Unit): string {
  if (unit === "bytes") return `${grouped(value / MIB, 1)} MiB`;
  if (unit === "seconds") return `${grouped(value, 1)} s`;
  if (unit === "count") return grouped(value, 0);
  return `${grouped(value, 0)} ${unit}`;
}

export interface Row {
  limit: Limit;
  /** `file:line` of each place that sets the cap. */
  where: string[];
  use?: number;
  at?: string;
  percent?: number;
  perDay?: number;
  daysLeft?: number;
  capDate?: string;
  flags: string[];
  /** Flagged, and the register's acknowledgement still holds: a warning that does not fail the run. */
  acknowledged: boolean;
  notes: string[];
}

/** Why an acknowledgement does not cover a row that is flagged, or undefined when it does. */
function ackLapsed(ack: Acknowledged, percent: number, nowMs: number): string | undefined {
  if (percent >= 100) return "does not cover a limit that is past its cap";
  if (percent > ack.up_to_percent) return `covered use up to ${ack.up_to_percent}%`;
  if (nowMs >= Date.parse(ack.until) + DAY_MS) return `ended on ${ack.until}`;
  return undefined;
}

/** One limit against its measurements at `nowMs`. Pure: the same input gives the same row. */
export function buildRow(limit: Limit, where: string[], flag: Register["flag"], nowMs: number, series?: Series, deployedCap?: number): Row {
  const row: Row = { limit, where, flags: [], acknowledged: false, notes: [] };
  const scale = (v: number) => v / (limit.divide_by ?? 1);
  if (limit.estimate) row.notes.push(limit.estimate);
  if (deployedCap !== undefined && deployedCap !== limit.cap) {
    row.notes.push(`The running system reports a limit of ${show(deployedCap, limit.unit)}; the register and the repository say ${show(limit.cap, limit.unit)}.`);
  }
  const now = series?.now;
  if (!now) return row;
  row.use = scale(now.value);
  row.at = now.at;
  row.percent = (row.use / limit.cap) * 100;
  const earlier = series?.earlier;
  const span = earlier ? (Date.parse(now.at) - Date.parse(earlier.at)) / DAY_MS : 0;
  if (earlier && span >= MIN_SPAN_DAYS) {
    row.perDay = (row.use - scale(earlier.value)) / span;
    if (row.perDay > 0) {
      row.daysLeft = Math.max(0, (limit.cap - row.use) / row.perDay);
      row.capDate = new Date(Date.parse(now.at) + row.daysLeft * DAY_MS).toISOString().slice(0, 10);
    }
  }
  if (row.percent >= 100) row.flags.push("past the cap");
  else if (row.percent >= flag.percent_used) row.flags.push(`${row.percent.toFixed(1)}% used`);
  if (row.percent < 100 && row.daysLeft !== undefined && row.daysLeft < flag.days_to_cap) row.flags.push(`${row.daysLeft.toFixed(1)} days to the cap`);
  const ack = limit.acknowledged;
  if (ack && row.flags.length === 0) row.notes.push("No longer flagged, so its acknowledgement can be removed from the register.");
  else if (ack) {
    const lapsed = ackLapsed(ack, row.percent, nowMs);
    row.acknowledged = lapsed === undefined;
    if (lapsed !== undefined) row.flags.push(`the acknowledgement ${lapsed}`);
  }
  return row;
}

export interface Report {
  markdown: string;
  /** GitHub Actions annotation lines. */
  annotations: string[];
  /** Flagged and not covered by an acknowledgement: these fail the run. */
  flagged: Row[];
  /** Flagged and covered by an acknowledgement that still holds. */
  acknowledged: Row[];
  /** Sources that could not measure something they should have. */
  unmeasured: SourceResult[];
  failed: boolean;
}

const escapeData = (s: string) => s.replace(/%/g, "%25").replace(/\r/g, "%0D").replace(/\n/g, "%0A");
const escapeProperty = (s: string) => escapeData(s).replace(/:/g, "%3A").replace(/,/g, "%2C");
const annotation = (title: string, text: string, level: "error" | "warning" = "error") => `::${level} title=${escapeProperty(title)}::${escapeData(text)}`;
const cell = (s: string) => s.replace(/\|/g, "\\|");

export function buildRows(register: Register, where: Record<string, string[]>, sources: SourceResult[], nowMs: number): Row[] {
  return register.limits.map((limit) => {
    const source = limit.measure === null ? undefined : sources.find((s) => s.name === limit.measure!.split(".")[0]);
    const series = limit.measure === null ? undefined : source?.series[limit.measure];
    const deployed = limit.measure === null ? undefined : source?.deployedCap[limit.measure];
    return buildRow(limit, where[limit.id] ?? [], register.flag, nowMs, series, deployed);
  });
}

export function render(register: Register, rows: Row[], sources: SourceResult[], generatedAt: string): Report {
  const measured = rows.filter((r) => r.limit.measure !== null);
  const flagged = rows.filter((r) => r.flags.length > 0 && !r.acknowledged);
  const acknowledged = rows.filter((r) => r.acknowledged);
  const unmeasured = sources.filter((s) => s.error !== undefined);
  const { percent_used, days_to_cap, slope_days } = register.flag;
  const growth = (r: Row) => (r.perDay === undefined ? "n/a" : `${r.perDay >= 0 ? "+" : ""}${show(r.perDay, r.limit.unit)}`);
  const days = (r: Row) => {
    if (r.percent !== undefined && r.percent >= 100) return "past the cap";
    if (r.perDay === undefined) return "n/a";
    return r.daysLeft === undefined ? "not growing" : `${r.daysLeft.toFixed(1)} (${r.capDate})`;
  };
  const use = (r: Row) => `${show(r.use!, r.limit.unit)}${r.limit.estimate ? " (estimate)" : ""}`;
  const set = (r: Row) => r.where.map((w) => `\`${w}\``).join(", ");

  const lines = [
    `# Limits register, ${generatedAt}`,
    "",
    `Flagged: ${flagged.length + acknowledged.length} of ${measured.length} measured limits. A limit is flagged at ${percent_used}% used or more, or under ${days_to_cap} days from its cap. `
    + `Growth a day comes from two measurements about ${slope_days} days apart.`
    + (acknowledged.length ? ` Acknowledged, so not failing this run: ${acknowledged.length}.` : ""),
    "",
    "| Limit | Cap | Use | Used | Growth a day | Days to the cap | Set at | Flag |",
    "|---|---:|---:|---:|---:|---:|---|---|",
    ...measured.map((r) =>
      `| ${[
        r.limit.name,
        show(r.limit.cap, r.limit.unit),
        r.use === undefined ? "not measured" : use(r),
        r.percent === undefined ? "n/a" : `${r.percent.toFixed(1)}%`,
        r.use === undefined ? "n/a" : growth(r),
        r.use === undefined ? "n/a" : days(r),
        set(r),
        `${r.flags.join("; ")}${r.acknowledged ? " (acknowledged)" : ""}`,
      ].map(cell).join(" | ")} |`),
  ];
  if (flagged.length) {
    lines.push("", "## Flagged", "");
    for (const r of flagged) lines.push(`- **${r.limit.name}**: ${r.flags.join("; ")}. What stops: ${r.limit.stops} Can it be raised? ${r.limit.raise}`);
  }
  const covered = ({ up_to_percent, until, reason }: Acknowledged) => `Acknowledged up to ${up_to_percent}% used and through ${until}: ${reason}`;
  if (acknowledged.length) {
    lines.push("", "## Flagged and acknowledged", "");
    for (const r of acknowledged) lines.push(`- **${r.limit.name}**: ${r.flags.join("; ")}. ${covered(r.limit.acknowledged!)} What stops: ${r.limit.stops} Can it be raised? ${r.limit.raise}`);
  }
  if (unmeasured.length) {
    lines.push("", "## Could not be measured today", "");
    for (const s of unmeasured) lines.push(`- ${s.name}: ${s.error}`);
  }
  const silent = rows.filter((r) => r.limit.measure === null);
  if (silent.length) {
    lines.push("", "## Registered, not measured by this job", "");
    for (const r of silent) {
      lines.push(`- ${r.limit.name}: cap ${show(r.limit.cap, r.limit.unit)}, set at ${set(r)}. ${r.limit.not_measured} What stops: ${r.limit.stops} Can it be raised? ${r.limit.raise}`);
    }
  }
  const notes = [...sources.flatMap((s) => s.notes), ...rows.flatMap((r) => r.notes.map((n) => `${r.limit.name}: ${n}`))];
  if (notes.length) lines.push("", "## How it was measured", "", ...notes.map((n) => `- ${n}`));

  const annotations = [
    ...flagged.map((r) =>
      annotation(`Limit: ${r.limit.name}`, `${r.flags.join("; ")} (${use(r)} of ${show(r.limit.cap, r.limit.unit)}, set at ${r.where.join(", ")}). What stops: ${r.limit.stops} Can it be raised? ${r.limit.raise}`)),
    ...acknowledged.map((r) =>
      annotation(`Limit (acknowledged): ${r.limit.name}`, `${r.flags.join("; ")} (${use(r)} of ${show(r.limit.cap, r.limit.unit)}, set at ${r.where.join(", ")}). ${covered(r.limit.acknowledged!)}`, "warning")),
    ...unmeasured.map((s) => annotation("Limits register: not measured", `${s.name}: ${s.error}`)),
  ];
  return { markdown: `${lines.join("\n")}\n`, annotations, flagged, acknowledged, unmeasured, failed: flagged.length > 0 || unmeasured.length > 0 };
}

// ---- command line ---------------------------------------------------------------------------------------------------

export interface Deps {
  root?: string;
  fetch?: Fetch;
  now?: () => number;
  /** Time budget of the run in milliseconds; RUN_BUDGET_MS when left out. */
  budgetMs?: number;
  pause?: (ms: number) => Promise<void>;
  out?: (text: string) => void;
  err?: (text: string) => void;
}

const USAGE = `Usage:
  bun scripts/ops/limits-report.ts [--repo owner/name] [--site https://host]
  bun scripts/ops/limits-report.ts --list
`;

export async function main(argv: readonly string[], env: Record<string, string | undefined> = process.env, deps: Deps = {}): Promise<number> {
  const out = deps.out ?? ((text: string) => void process.stdout.write(text));
  const err = deps.err ?? ((text: string) => void process.stderr.write(text));
  const root = deps.root ?? ROOT;
  let repo = DEFAULT_REPO;
  let site = DEFAULT_SITE;
  let list = false;
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i]!;
    if (a === "--help" || a === "-h") {
      out(USAGE);
      return 0;
    } else if (a === "--list") list = true;
    else if (a === "--repo" && argv[i + 1] !== undefined) repo = argv[++i]!;
    else if (a === "--site" && argv[i + 1] !== undefined) site = argv[++i]!;
    else {
      err(`unknown or incomplete argument: ${a}\n${USAGE}`);
      return 2;
    }
  }
  if (!/^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(repo) || !/^https:\/\/[A-Za-z0-9.-]+$/.test(site)) {
    err(`--repo must be owner/name and --site an https origin without a path\n${USAGE}`);
    return 2;
  }

  let register: Register;
  const where: Record<string, string[]> = {};
  try {
    register = loadRegister(root);
    for (const limit of register.limits) where[limit.id] = definedAt(root, limit);
  } catch (e) {
    if (!(e instanceof RegisterError)) throw e;
    err(`${e.message}\n`);
    out(`${annotation("Limits register does not match the code", e.message)}\n`);
    return 2;
  }
  if (list) {
    for (const limit of register.limits) out(`${limit.id}\t${show(limit.cap, limit.unit)}\t${where[limit.id]!.join(", ")}\n`);
    return 0;
  }

  const now = deps.now ?? Date.now;
  const net: Net = {
    fetch: deps.fetch ?? ((url, init) => fetch(url, init)),
    repo,
    site,
    token: env.GITHUB_TOKEN || env.GH_TOKEN || undefined,
    deadline: AbortSignal.timeout(deps.budgetMs ?? RUN_BUDGET_MS),
    pause: deps.pause ?? ((ms) => new Promise((done) => setTimeout(done, ms))),
    progress: (line) => err(`${line}\n`),
  };
  const sources = await Promise.all([measureSite(net, register.flag.slope_days), measureTarball(net, register.flag.slope_days), measureApi(net)]);
  const at = now();
  const report = render(register, buildRows(register, where, sources, at), sources, isoSeconds(at));
  out(report.markdown);
  if (env.GITHUB_STEP_SUMMARY) appendFileSync(env.GITHUB_STEP_SUMMARY, report.markdown);
  for (const line of report.annotations) out(`${line}\n`);
  return report.failed ? 1 : 0;
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(import.meta.filename)) process.exitCode = await main(process.argv.slice(2));
