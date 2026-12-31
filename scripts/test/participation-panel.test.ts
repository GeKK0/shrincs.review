import { createHash } from "node:crypto";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import {
  addActivityRows,
  addFindingsIndex,
  emptyExport,
  main,
  manifestFiles,
  PANEL_SCHEMA,
  panelText,
  parseArgs,
  participationPanel,
  readExportDir,
  readExportUrl,
  recordKind,
  utcDay,
  type ExportData,
  type Fetch,
} from "../ops/participation-panel.ts";

// Seven operators over 2026-12-01..10. IDs and logins are unlike anything else in the output, so a test can show
// that neither reaches it.
const [A, B, C, D, E, F, G] = [9000001, 9000002, 9000003, 9000004, 9000005, 9000006, 9000007] as const;
const LOGIN: Record<number, string> = { [A]: "op-alpha", [B]: "op-bravo", [C]: "op-charlie", [D]: "op-delta", [E]: "op-echo", [F]: "op-foxtrot", [G]: "op-golf" };
let seq = 0;
const row = (at: string, actorId: number | null, action: string, object?: string) => ({
  at, actor: actorId === null ? "unknown" : LOGIN[actorId], actorId, action, object: object ?? `X-${++seq}`, objectType: "x", negative: false,
});
const nul = (at: string, who: number) => row(at, who, "graveyard added");
const rev = (at: string, who: number) => row(at, who, "review submitted (confirmed)");
const fnd = (at: string, who: number, id: string, state = "accepted") => row(at, who, `finding recorded, now ${state}`, id);

const ACTIVITY = [
  // 12-01: A 3, B 1, C 1
  nul("2026-12-01", A), nul("2026-12-01", A), nul("2026-12-01T09:00:00Z", A), fnd("2026-12-01", B, "FND-000002"), nul("2026-12-01", C),
  // 12-02: A 1, B 1 (late evening at -03:00 is the next UTC day), D 2
  rev("2026-12-02", A), nul("2026-12-01T22:30:00-03:00", B), rev("2026-12-02", D), rev("2026-12-02T23:59:59.000Z", D),
  // 12-03: E 1
  nul("2026-12-03", E),
  // 12-08: A 2
  fnd("2026-12-08", A, "FND-000001"), nul("2026-12-08", A),
  // 12-09: D 1, F 1
  fnd("2026-12-09", D, "FND-000003"), fnd("2026-12-09", F, "FND-000004"),
  // 12-10, the day of the export's snapshot: A 1, F 2, G 1
  nul("2026-12-10", A), nul("2026-12-10", F), row("2026-12-10T07:00:00.000Z", F, "finding intake", "FND-000009"), nul("2026-12-10", G),
  // Not an operator's record: a task, a decision, a graph node, a notice, the API's own log rows.
  row("2026-12-05", A, "task added"), row("2026-12-05", A, "decision appeal: upheld"), row("2026-12-05", B, "concept added"),
  row("2026-12-05", null, "notice: rules changed"), row("2026-12-05T10:00:00.000Z", C, "lease.issue"), row("2026-12-05T10:00:01.000Z", null, "ledger.post"),
  // Record rows that cannot be counted: no operator, no readable date.
  row("2026-12-05", null, "graveyard added"), row("not a date", A, "graveyard added"), row("2026-02-30", A, "graveyard added"),
];
const FINDINGS_INDEX = [
  { id: "FND-000001", state: "accepted", verified: "low", authors: [A] },
  { id: "FND-000002", state: "accepted", verified: "medium", authors: [B] },
  { id: "FND-000003", state: "accepted", verified: "informational", authors: [D] },
  { id: "FND-000004", state: "accepted", verified: "low", authors: [F] },
  { id: "FND-000009", state: "intake", verified: null, authors: [F] },
  { id: "FND-000010", state: "refuted", verified: "high", authors: [C] },
];
const SNAPSHOT_AT = "2026-12-10T08:00:00.000Z";

function fixture(snapshotAt: string | null = SNAPSHOT_AT): ExportData {
  const data = emptyExport();
  data.snapshotAt = snapshotAt;
  addActivityRows(data, ACTIVITY);
  addFindingsIndex(data, FINDINGS_INDEX);
  return data;
}

const tmp = (): string => mkdtempSync(join(tmpdir(), "participation-panel-"));
const fileBody = (name: string, records: unknown[]): string => `${JSON.stringify({ name, records })}\n`;

/** A site build's data directory: content-manifest.json and content/<sha256>.json, as site/src/lib/export-shards.ts writes them. */
function manifestDir(dir: string): { paths: Record<string, string> } {
  mkdirSync(join(dir, "content"), { recursive: true });
  const paths: Record<string, string> = {};
  const files = [
    { name: "findings-index", records: FINDINGS_INDEX },
    { name: "activity", records: ACTIVITY.slice(0, 10) },
    { name: "activity-part-2", records: ACTIVITY.slice(10) },
  ].map(({ name, records }) => {
    const body = fileBody(name, records);
    const sha256 = createHash("sha256").update(body).digest("hex");
    writeFileSync(join(dir, "content", `${sha256}.json`), body);
    paths[name] = `/data/content/${sha256}.json`;
    return { name, sha256, path: paths[name], records: records.length };
  });
  // Listed and never read: nothing is on disk for it.
  const nodes = { name: "nodes", sha256: "0".repeat(64), path: `/data/content/${"0".repeat(64)}.json`, records: 1 };
  writeFileSync(join(dir, "content-manifest.json"), JSON.stringify({ schema: "shrincs-content-manifest/1", generated_from_snapshot: SNAPSHOT_AT, files: [nodes, ...files] }));
  return { paths };
}

describe("participation panel: which rows count", () => {
  it("counts null results, findings and reviews and nothing else", () => {
    expect(recordKind("graveyard added")).toBe("null-result");
    expect(recordKind("finding recorded, now in-review")).toBe("finding");
    expect(recordKind("finding intake")).toBe("finding");
    expect(recordKind("review submitted (refuted)")).toBe("review");
    for (const other of ["task added", "coverage added", "decision appeal: upheld", "notice: x", "lease.issue", "finding.intake", "ledger.post", undefined, 7]) {
      expect(recordKind(other), String(other)).toBeNull();
    }
  });

  it("takes the UTC day of a date or a timestamp", () => {
    expect(utcDay("2026-12-27")).toBe("2026-12-27");
    expect(utcDay("2026-12-27T23:59:59Z")).toBe("2026-12-27");
    expect(utcDay("2026-12-25T23:14:00-03:00")).toBe("2026-12-26");
    expect(utcDay("2026-12-26T00:30:00+02:00")).toBe("2026-12-25");
    for (const bad of ["2026-02-30", "2026-13-01", "yesterday", "", null, 20261227]) expect(utcDay(bad), String(bad)).toBeNull();
  });

  it("keeps record rows as events and counts the rows it cannot use", () => {
    const data = fixture();
    expect(data.activityRows).toBe(ACTIVITY.length);
    expect(data.events).toHaveLength(18);
    expect(data.unusableRows).toBe(3);
    expect([...data.lowPlus!].sort()).toEqual(["FND-000001", "FND-000002", "FND-000004"]);
  });
});

describe("participation panel: figures", () => {
  const panel = participationPanel(fixture(), { since: "2026-12-02", heavyRecords: 3 });

  it("counts through the day before the export's snapshot and shows the day in progress apart", () => {
    expect(panel.schema).toBe(PANEL_SCHEMA);
    expect(panel.export_snapshot_at).toBe(SNAPSHOT_AT);
    expect(panel.as_of).toBe("2026-12-09");
    expect(panel.source).toEqual({ activity_rows: ACTIVITY.length, record_rows: 18, unusable_rows: 3, rows_after_as_of: 4 });
    expect(panel.in_progress).toEqual({ day: "2026-12-10", active: 3, first_time: 1, records: 4 });
  });

  it("gives active, first-time and returning operators and the record mix for every day", () => {
    const zero = { active: 0, first_time: 0, returning: 0, records: 0, null_results: 0, findings: 0, reviews: 0, top5_share: null, top10_share: null };
    expect(panel.days).toEqual([
      { day: "2026-12-01", active: 3, first_time: 3, returning: 0, records: 5, null_results: 4, findings: 1, reviews: 0, top5_share: 1, top10_share: 1 },
      { day: "2026-12-02", active: 3, first_time: 1, returning: 2, records: 4, null_results: 1, findings: 0, reviews: 3, top5_share: 1, top10_share: 1 },
      { day: "2026-12-03", active: 1, first_time: 1, returning: 0, records: 1, null_results: 1, findings: 0, reviews: 0, top5_share: 1, top10_share: 1 },
      { day: "2026-12-04", ...zero },
      { day: "2026-12-05", ...zero },
      { day: "2026-12-06", ...zero },
      { day: "2026-12-07", ...zero },
      { day: "2026-12-08", active: 1, first_time: 0, returning: 1, records: 2, null_results: 1, findings: 1, reviews: 0, top5_share: 1, top10_share: 1 },
      { day: "2026-12-09", active: 2, first_time: 1, returning: 1, records: 2, null_results: 0, findings: 2, reviews: 0, top5_share: 1, top10_share: 1 },
    ]);
  });

  it("follows each first-day cohort and leaves a return blank until its day is reached", () => {
    expect(panel.cohorts).toEqual([
      { first_day: "2026-12-01", operators: 3, returned_day1: 2, returned_day7: 1, returned_after_day7: 1, one_day_only: 1 },
      { first_day: "2026-12-02", operators: 1, returned_day1: 0, returned_day7: 1, returned_after_day7: 1, one_day_only: 0 },
      { first_day: "2026-12-03", operators: 1, returned_day1: 0, returned_day7: null, returned_after_day7: null, one_day_only: 1 },
      { first_day: "2026-12-09", operators: 1, returned_day1: null, returned_day7: null, returned_after_day7: null, one_day_only: 1 },
    ]);
    expect(panel.totals).toEqual({
      operators: 6, records: 14, one_day_only: 3, one_day_only_share: 0.5,
      week_old_operators: 4, returned_after_day7: 2, returned_after_day7_share: 0.5,
      heavy_threshold: 3, heavy_operators: 2, heavy_share_of_records: 0.643,
    });
  });

  it("gives concentration, heavy operators and low-or-higher findings for each window", () => {
    expect(panel.windows).toEqual([
      {
        window: "all", from: "2026-12-01", to: "2026-12-09", days: 9, operators: 6, first_time: 6, mean_active: 1.1, records: 14,
        top5_share: 0.929, top10_share: 1, operators_for_half: 2, heavy_active: 2,
        low_plus_findings: { count: 3, authors: 3, top5_share: 1, top10_share: 1 },
      },
      {
        window: "last-7-days", from: "2026-12-03", to: "2026-12-09", days: 7, operators: 4, first_time: 2, mean_active: 0.6, records: 5,
        top5_share: 1, top10_share: 1, operators_for_half: 2, heavy_active: 2,
        low_plus_findings: { count: 2, authors: 2, top5_share: 1, top10_share: 1 },
      },
      {
        window: "last-3-days", from: "2026-12-07", to: "2026-12-09", days: 3, operators: 3, first_time: 1, mean_active: 1, records: 4,
        top5_share: 1, top10_share: 1, operators_for_half: 1, heavy_active: 2,
        low_plus_findings: { count: 2, authors: 2, top5_share: 1, top10_share: 1 },
      },
      {
        window: "since", from: "2026-12-02", to: "2026-12-09", days: 8, operators: 5, first_time: 3, mean_active: 0.9, records: 9,
        top5_share: 1, top10_share: 1, operators_for_half: 2, heavy_active: 2,
        low_plus_findings: { count: 2, authors: 2, top5_share: 1, top10_share: 1 },
      },
    ]);
  });

  it("splits the top five and top ten from the rest", () => {
    // Twelve operators on one day with 12, 11, ..., 1 records: 78 in all.
    const data = emptyExport();
    for (let i = 1; i <= 12; i++) addActivityRows(data, Array.from({ length: i }, () => nul("2026-12-01", 100 + i)));
    const p = participationPanel(data, { asOf: "2026-12-01" });
    expect(p.days[0]).toMatchObject({ active: 12, records: 78, top5_share: 0.641, top10_share: 0.962 });
    expect(p.windows[0]).toMatchObject({ operators: 12, operators_for_half: 4, low_plus_findings: null });
    expect(panelText(p).join("\n")).toContain("64.1%");
  });

  it("with --as-of counts that day in full and shows no day in progress", () => {
    const p = participationPanel(fixture(), { asOf: "2026-12-10" });
    expect(p.as_of).toBe("2026-12-10");
    expect(p.in_progress).toBeNull();
    expect(p.source.rows_after_as_of).toBe(0);
    expect(p.totals).toMatchObject({ operators: 7, records: 18, week_old_operators: 5 });
    expect(p.days.at(-1)).toMatchObject({ day: "2026-12-10", active: 3, first_time: 1, returning: 2, records: 4 });
    // An earlier day gives the panel as it stood then, and a day with nothing to count is cut back.
    expect(participationPanel(fixture(), { asOf: "2026-12-03" }).totals).toMatchObject({ operators: 5, records: 10 });
    expect(participationPanel(fixture(), { asOf: "2027-01-01" }).as_of).toBe("2026-12-10");
  });

  it("built from an older snapshot, stops the day before it by default and still takes a later --as-of", () => {
    // The site can be built from the last good API snapshot while newer records are already merged (ADR 5097).
    const stale = participationPanel(fixture("2026-12-08T12:00:00Z"));
    expect(stale.as_of).toBe("2026-12-07");
    expect(stale.in_progress).toEqual({ day: "2026-12-08", active: 1, first_time: 0, records: 2 });
    expect(stale.source.rows_after_as_of).toBe(8);
    expect(participationPanel(fixture("2026-12-08T12:00:00Z"), { asOf: "2026-12-10" }).totals).toMatchObject({ operators: 7, records: 18 });
  });

  it("without a snapshot time takes the last day that has a record as the day in progress", () => {
    const p = participationPanel(fixture(null));
    expect(p.export_snapshot_at).toBeNull();
    expect(p.as_of).toBe("2026-12-09");
    expect(p.in_progress).toEqual({ day: "2026-12-10", active: 3, first_time: 1, records: 4 });
  });

  it("gives an empty panel for an export with no record", () => {
    const p = participationPanel(emptyExport());
    expect(p).toMatchObject({ as_of: null, days: [], cohorts: [], windows: [], in_progress: null });
    expect(panelText(p).join("\n")).toContain("No record");
  });

  it("names no operator: neither the JSON nor the text carries a login or an account ID", () => {
    const text = [JSON.stringify(panel), ...panelText(panel)].join("\n");
    for (const id of [A, B, C, D, E, F, G]) {
      expect(text).not.toContain(String(id));
      expect(text).not.toContain(LOGIN[id]!);
    }
    expect(text).not.toMatch(/FND-\d/);
    expect(text).not.toMatch(/actor|login/i);
  });

  it("prints the daily table, the cohorts, the windows and the totals", () => {
    const text = panelText(panel).join("\n");
    expect(text).toContain("Activity export from the snapshot of 2026-12-10T08:00:00.000Z; days through 2026-12-09 (UTC).");
    expect(text).toMatch(/^2026-12-01 +3 +3 +0 +5 +4 +1 +0 +100\.0% +100\.0%$/m);
    expect(text).toMatch(/^2026-12-04 +0 +0 +0 +0 +0 +0 +0 +- +-$/m);
    expect(text).toContain("2026-12-10 so far: 3 active, 1 first-time, 4 records");
    expect(text).toMatch(/^2026-12-01 +3 +66\.7% +33\.3% +33\.3% +33\.3%$/m);
    expect(text).toMatch(/^2026-12-09 +1 +- +- +- +100\.0%$/m);
    expect(text).toMatch(/^ +all +last 7 days +last 3 days +since 2026-12-02$/m);
    expect(text).toMatch(/^heavy operators active \(of 2\) +2 +2 +2 +2$/m);
    expect(text).toContain("One day only: 3 of 6 (50.0%).");
    expect(text).toContain("A record 7 days or more after the first: 2 of 4 operators who started at least 7 days ago (50.0%).");
    expect(text).toContain("Heavy operators (3 records or more): 2, with 64.3% of all records.");
  });

  it("handles an export the size of the live one", () => {
    // 360,000 rows, 700 operators, 30 days, from a fixed generator. A pass over the rows per operator or per day
    // would not finish inside the timeout.
    const rows: unknown[] = [];
    let x = 12345;
    const next = (n: number): number => {
      x = (x * 48271) % 2147483647;
      return x % n;
    };
    for (let i = 0; i < 360_000; i++) {
      const day = `2026-11-${String(1 + next(30)).padStart(2, "0")}`;
      rows.push({ at: day, actorId: 1 + next(700), action: i % 9 === 0 ? "task added" : "graveyard added", object: `GRV-${i}` });
    }
    const data = emptyExport();
    addActivityRows(data, rows);
    const p = participationPanel(data, { asOf: "2026-11-30" });
    expect(data.events).toHaveLength(320_000);
    expect(p.totals).toMatchObject({ operators: 700, records: 320_000 });
    expect(p.days).toHaveLength(30);
    expect(p.days.reduce((n, d) => n + d.records, 0)).toBe(320_000);
    expect(p.cohorts.reduce((n, c) => n + c.operators, 0)).toBe(700);
  }, 30_000);
});

describe("participation panel: reading the export", () => {
  const expected = participationPanel(fixture());

  it("reads a site build's data directory through its manifest and opens no other file", () => {
    const dir = tmp();
    try {
      const { paths } = manifestDir(dir);
      const data = readExportDir(dir);
      expect(data.snapshotAt).toBe(SNAPSHOT_AT);
      expect(participationPanel(data)).toEqual(expected);
      // A content file that does not match its hash is from another snapshot and is refused, not counted.
      writeFileSync(join(dir, paths["findings-index"]!.slice("/data/".length)), fileBody("findings-index", []));
      expect(() => readExportDir(dir)).toThrow(/findings-index: the file does not match its hash/);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });

  it("reads a directory of files saved under their names", () => {
    const dir = tmp();
    try {
      writeFileSync(join(dir, "activity.json"), fileBody("activity", ACTIVITY.slice(0, 7)));
      writeFileSync(join(dir, "activity-part-2.json"), fileBody("activity-part-2", ACTIVITY.slice(7)));
      writeFileSync(join(dir, "findings-index.json"), fileBody("findings-index", FINDINGS_INDEX));
      writeFileSync(join(dir, "tasks.json"), "not read, so it may be anything");
      expect(participationPanel(readExportDir(dir))).toEqual({ ...expected, export_snapshot_at: null });
      rmSync(join(dir, "findings-index.json"));
      expect(participationPanel(readExportDir(dir)).windows[0]!.low_plus_findings).toBeNull();
      rmSync(join(dir, "activity.json"));
      rmSync(join(dir, "activity-part-2.json"));
      expect(() => readExportDir(dir)).toThrow(/no activity/);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });

  it("refuses a manifest whose activity path is not a content file", () => {
    const sha = "a".repeat(64);
    expect(manifestFiles({ generated_from_snapshot: SNAPSHOT_AT, files: [{ name: "activity", path: `/data/content/${sha}.json` }, { name: "tasks", path: "/anything" }] }))
      .toEqual({ snapshotAt: SNAPSHOT_AT, files: [{ name: "activity", path: `/data/content/${sha}.json` }] });
    for (const path of ["/data/content/../../etc/passwd", `https://example.org/data/content/${sha}.json`, `/data/content/${sha}.json?x=1`, undefined]) {
      expect(() => manifestFiles({ files: [{ name: "activity", path }] }), String(path)).toThrow(/unexpected path/);
    }
    expect(() => manifestFiles({ files: [{ name: "tasks", path: `/data/content/${sha}.json` }] })).toThrow(/no activity file/);
    expect(() => manifestFiles({})).toThrow(/no files list/);
  });

  it("over HTTPS asks for the manifest, the activity files and findings-index only", async () => {
    const dir = tmp();
    try {
      const { paths } = manifestDir(dir);
      const asked: string[] = [];
      const fetchFn: Fetch = async (url) => {
        asked.push(url);
        const path = url.slice("https://shrincs.example".length);
        const file = path === "/data/content-manifest.json" ? join(dir, "content-manifest.json") : join(dir, path.slice("/data/".length));
        return { ok: true, status: 200, text: async () => readFileSync(file, "utf8") };
      };
      const data = await readExportUrl("https://shrincs.example", fetchFn);
      expect(participationPanel(data)).toEqual(expected);
      expect(asked[0]).toBe("https://shrincs.example/data/content-manifest.json");
      expect(asked.slice(1).sort()).toEqual([paths.activity, paths["activity-part-2"], paths["findings-index"]].map((p) => `https://shrincs.example${p}`).sort());

      const gone: Fetch = async () => ({ ok: false, status: 404, text: async () => "" });
      await expect(readExportUrl("https://shrincs.example", gone)).rejects.toThrow(/returned 404/);
      // A file of another snapshot under the same path (the site was published during the run) is refused.
      const swapped: Fetch = async (url) =>
        url.endsWith(paths["activity-part-2"]!) ? { ok: true, status: 200, text: async () => fileBody("activity-part-2", []) } : fetchFn(url, { signal: AbortSignal.timeout(1000) });
      await expect(readExportUrl("https://shrincs.example", swapped)).rejects.toThrow(/activity-part-2: the file does not match its hash/);
      for (const origin of ["http://shrincs.example", "https://shrincs.example/data", "file:///tmp", "https://user@shrincs.example"]) {
        await expect(readExportUrl(origin, fetchFn), origin).rejects.toThrow(/https origin/);
      }
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });
});

describe("participation panel: command line", () => {
  it("parses its options and rejects what it does not know", () => {
    expect(parseArgs([])).toEqual({ url: "https://shrincs.review", help: false });
    expect(parseArgs(["--url", "https://staging.shrincs.review/", "--as-of", "2027-01-10", "--since", "2027-01-04", "--heavy", "500", "--json", "p.json"]))
      .toEqual({ url: "https://staging.shrincs.review", help: false, asOf: "2027-01-10", since: "2027-01-04", heavyRecords: 500, json: "p.json" });
    expect(parseArgs(["-h"]).help).toBe(true);
    for (const bad of [["--as-of", "2026-12-32"], ["--since", "12-17"], ["--heavy", "0"], ["--heavy", "1.5"], ["--json"], ["--dir", "--json"], ["--names"]]) {
      expect(() => parseArgs(bad), bad.join(" ")).toThrow();
    }
  });

  it("prints the panel, writes the JSON and returns 0; a bad option returns 2 and an unreadable export 1", async () => {
    const dir = tmp();
    try {
      manifestDir(dir);
      const out: string[] = [];
      const err: string[] = [];
      const io = { out: (l: string) => void out.push(l), err: (l: string) => void err.push(l) };
      const json = join(dir, "panel.json");
      expect(await main(["--dir", dir, "--json", json], io)).toBe(0);
      expect(out[0]).toContain("Participation panel.");
      expect(JSON.parse(readFileSync(json, "utf8"))).toEqual(participationPanel(fixture()));
      expect(readFileSync(json, "utf8").length).toBeLessThan(8_000);

      expect(await main(["--help"], io)).toBe(0);
      expect(out.at(-1)).toContain("Usage: bun scripts/ops/participation-panel.ts");
      expect(await main(["--names"], io)).toBe(2);
      expect(err.at(-1)).toContain("unknown option: --names");
      expect(await main(["--dir", dir, "--since", "2026-12-20"], io)).toBe(0);
      expect(err.at(-2)).toContain("--since 2026-12-20 is after the last day counted (2026-12-09)");
      expect(await main(["--dir", join(dir, "missing")], io)).toBe(1);
      expect(err.at(-1)).toContain("participation-panel:");
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });
});
