import { execFileSync, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { devNull, tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { parseFrontMatter } from "../../checker/src/frontmatter.ts";
import {
  FINDING_KEYS, GRAVEYARD_KEYS, MIN_RATE_ANSWERS, TASK_KEYS, buildReport, fetchExport, findingOf, formatReport, loadExport, nullResultOf,
  parseArgs, readCheckout, run, scanFrontMatter, scanLines, taskOf, waveName,
  type Answer, type ExportFinding, type ExportTask, type FrontMatter, type ReportInput, type TaskFile,
} from "../ops/wave-yield.ts";

const ROOT = resolve(import.meta.dirname, "..", "..");
const ALL_KEYS: ReadonlySet<string> = new Set([...TASK_KEYS, ...GRAVEYARD_KEYS, ...FINDING_KEYS]);
const doc = (yaml: string, body = "Body text.\n"): string => `---\n${yaml}\n---\n${body}`;

// What the checker's parser gives for the same keys, in the scanner's shape: scalars as strings, lists as strings.
const isScalar = (v: unknown): boolean => typeof v === "string" || typeof v === "number" || typeof v === "boolean";
function parsed(text: string, want: ReadonlySet<string>): FrontMatter {
  const data = parseFrontMatter(text).data;
  const out: FrontMatter = new Map();
  for (const key of want) {
    const v = data[key];
    if (isScalar(v)) out.set(key, String(v));
    else if (Array.isArray(v) && v.some(isScalar)) out.set(key, v.filter(isScalar).map(String));
  }
  return out;
}
const sorted = (fm: FrontMatter | null): [string, string | string[]][] => [...(fm ?? [])].sort((a, b) => a[0].localeCompare(b[0]));

// Forms the line scanner reads by itself. Lines that look like wanted keys sit inside the values of other keys.
const FAST: Record<string, string> = {
  "a quoted task file": [
    'id: "TASK-000101"', "authors: [1001]", "agent:", '  tool: "example"', '  kind: "decoy"', 'created: "2026-12-20"',
    'title: "Question: kind: \\"null-result\\" task: TASK-999999"', 'summary: "A value over two lines', '  task: TASK-999998', '  created_by_pr: decoy"',
    'targets: ["COD-alpha", "SPC-beta"]', "links:", '  - type: "about"', '    target: "COD-alpha"', 'kind: "lead-research"', "slots: 1", "priority: 97",
    'source: "maintainer"', 'created_by_pr: "pending (Example review wave 2 of 5)"', "scope_author_maintainer: true", "paused: true",
  ].join("\n"),
  "a plain graveyard record": [
    "id: GRV-000201", "type: graveyard", "kind: null-result   # the kind", "authors:", "  - 1001", "  # between the items", "  - 1002", "",
    "created: 2026-12-21T08:00:00Z", "subject: COD-alpha", "task: TASK-000101", "lease: 'LSE-000301'", "what_was_tried: |", "  kind: decoy", "  task: TASK-999999",
    "follow_ups:", "- title: \"One\"", "  task: TASK-999998", "  targets:", "    - COD-alpha",
  ].join("\n"),
  "a list at column 0, escapes and odd spellings": [
    "authors:", "- 0042", "- '7'", '- "8"', 'created_by_pr: "pending (caf\\u00e9 \\"quoted\\" \\\\ wave 1)"   # why', "claimed_severity: 'it''s low'",
    "priority: 007", "paused: True", "retired: FALSE", "task: ~", "lease: null", "subject:", "kind: # nothing yet", "source: a#not-a-comment  # a comment",
  ].join("\n"),
  "an empty flow list and a flow list with spaces": ["authors: [ ]", "kind: null-result", "created: 2026-12-22"].join("\n"),
  "a flow list of numbers": ["authors: [ 12, 0034 , 56 ]  # three", "task: TASK-000102"].join("\n"),
  "Windows line endings": ['kind: "null-result"', "authors: [5]", "task: TASK-000103"].join("\r\n"),
};

// Forms it leaves to the checker's parser.
const SLOW: Record<string, string> = {
  "JSON-style front matter": '{\n  "id": "GRV-000202",\n  "kind": "null-result",\n  "authors": [\n    1003\n  ],\n  "subject": "TASK-000104",\n  "created": "2026-12-13"\n}',
  "a wanted value over two quoted lines": 'created_by_pr: "pending (Example review\n  wave 3 of 5)"\nkind: lead-research',
  "a wanted block scalar": "created_by_pr: >-\n  pending (Example review\n  wave 4 of 5)\nkind: lead-research",
  "a wanted plain value that continues": "created_by_pr: pending (Example review\n  wave 5 of 5)\nkind: lead-research",
  "a wanted value on the next line": "created_by_pr:\n  pending (Example review)\nkind: lead-research",
  "a quoted key": '"kind": "null-result"\ntask: TASK-000105',
  "a space before the colon": "kind : null-result\ntask: TASK-000106",
  "an escape JSON does not have": 'created_by_pr: "pending (\\x41 wave)"',
  "a flow list of quoted items": 'authors: ["1004", "1005"]',
  "a flow list over several lines": "authors: [\n  1006,\n  1007\n]",
  "a flow list with a trailing comma": "authors: [1008, 1009,]",
  "a list of mappings": "authors:\n  - id: 1010\nkind: null-result",
  "a hexadecimal number": "priority: 0x1F",
  "a number with an exponent": "priority: 1e2",
  "a decimal number": "priority: 7.5",
  "front matter indented as a whole": "  kind: null-result\n  task: TASK-000107\n  authors: [1011]",
  "an indented mapping after a comment": "# first\n  kind: null-result\n  task: TASK-000108",
  "a list item that continues the one above": "authors:\n- 1012\n  - 1013\nkind: null-result",
};

describe("front matter scanner", () => {
  it("reads the common forms line by line and gives what the checker's parser gives", () => {
    for (const [name, yaml] of Object.entries(FAST)) {
      const text = doc(yaml);
      expect(scanLines(yaml.replace(/\r\n/g, "\n"), ALL_KEYS), name).not.toBeNull();
      expect(sorted(scanFrontMatter(text, ALL_KEYS)), name).toEqual(sorted(parsed(text, ALL_KEYS)));
    }
    const task = scanFrontMatter(doc(FAST["a quoted task file"]!), TASK_KEYS)!;
    expect(Object.fromEntries(task)).toEqual({
      created: "2026-12-20", kind: "lead-research", priority: "97", source: "maintainer", created_by_pr: "pending (Example review wave 2 of 5)", paused: "true",
    });
    const odd = scanFrontMatter(doc(FAST["a list at column 0, escapes and odd spellings"]!), ALL_KEYS)!;
    expect(Object.fromEntries(odd)).toEqual({
      authors: ["42", "7", "8"], created_by_pr: 'pending (café "quoted" \\ wave 1)', claimed_severity: "it's low", priority: "7", paused: "true", retired: "false",
      source: "a#not-a-comment",
    });
  });

  it("leaves every other form to the checker's parser, with the same result", () => {
    for (const [name, yaml] of Object.entries(SLOW)) {
      const text = doc(yaml);
      expect(scanLines(yaml, ALL_KEYS), name).toBeNull();
      expect(sorted(scanFrontMatter(text, ALL_KEYS)), name).toEqual(sorted(parsed(text, ALL_KEYS)));
    }
    expect(Object.fromEntries(scanFrontMatter(doc(SLOW["JSON-style front matter"]!), GRAVEYARD_KEYS)!)).toEqual({
      kind: "null-result", authors: ["1003"], subject: "TASK-000104", created: "2026-12-13",
    });
    expect(scanFrontMatter(doc(SLOW["a wanted block scalar"]!), TASK_KEYS)!.get("created_by_pr")).toBe("pending (Example review wave 4 of 5)");
  });

  it("returns nothing for text without front matter or with front matter the parser rejects", () => {
    expect(scanFrontMatter("No front matter.\n", ALL_KEYS)).toBeNull();
    expect(scanFrontMatter("---\nkind: null-result\n", ALL_KEYS)).toBeNull();
    expect(scanFrontMatter(doc("kind: null-result\nkind: withdrawn"), ALL_KEYS)).toBeNull();
    expect(scanFrontMatter(doc("{ not yaml"), ALL_KEYS)).toBeNull();
  });

  // The scanner skips the lines of keys it does not read. That is sound only while a value cannot continue at
  // column 0 with text that looks like a key. If the parser ever accepts these, the scanner has to change.
  it("relies on the checker's parser rejecting a value that continues at column 0", () => {
    for (const yaml of ['summary: "first line\ntask: TASK-000001"\nkind: null-result', "summary: 'first line\ntask: TASK-000001'\nkind: null-result", "pins: [\ntask,\nkind\n]\nkind: null-result"]) {
      expect(() => parseFrontMatter(doc(yaml)), yaml).toThrow(/invalid YAML/);
    }
  });
});

describe("records", () => {
  const fm = (yaml: string, keys: ReadonlySet<string>): FrontMatter => scanFrontMatter(doc(yaml), keys)!;

  it("reads a task file's wave label, priority and hold", () => {
    expect(taskOf("TASK-000101", fm(FAST["a quoted task file"]!, TASK_KEYS))).toEqual({
      id: "TASK-000101", kind: "lead-research", source: "maintainer", label: "pending (Example review wave 2 of 5)", priority: 97, created: "2026-12-20", held: "paused",
    });
    expect(taskOf("TASK-000102", fm("kind: area-review\nretired: true\npaused: true", TASK_KEYS))).toMatchObject({ kind: "area-review", label: "", priority: null, created: "", held: "retired" });
  });

  it("finds a null result's task in `task`, else in `subject`, and counts only null results", () => {
    expect(nullResultOf(fm(FAST["a plain graveyard record"]!, GRAVEYARD_KEYS))).toEqual({
      task: "TASK-000101", authors: ["1001", "1002"], day: "2026-12-21", finding: null, claimed: "", leaseOnly: false,
    });
    expect(nullResultOf(fm("kind: null-result\nsubject: TASK-000104\nlease: LSE-000001", GRAVEYARD_KEYS))).toMatchObject({ task: "TASK-000104", leaseOnly: false });
    expect(nullResultOf(fm("kind: null-result\nsubject: COD-alpha\nlease: LSE-000002", GRAVEYARD_KEYS))).toMatchObject({ task: null, leaseOnly: true });
    expect(nullResultOf(fm("kind: null-result\nsubject: COD-alpha", GRAVEYARD_KEYS))).toMatchObject({ task: null, leaseOnly: false });
    for (const kind of ["failed-refutation", "abandoned-approach", "withdrawn"]) expect(nullResultOf(fm(`kind: ${kind}\ntask: TASK-000101`, GRAVEYARD_KEYS))).toBeNull();
  });

  it("reads a finding's task, authors and claimed severity", () => {
    expect(findingOf("FND-000301", fm('task: "TASK-000101"\nauthors: [1001]\ncreated: "2026-12-22"\nclaimed_severity: "medium"', FINDING_KEYS))).toEqual({
      task: "TASK-000101", authors: ["1001"], day: "2026-12-22", finding: "FND-000301", claimed: "medium", leaseOnly: false,
    });
    expect(findingOf("FND-000302", fm("task: none\nauthors: [1001]", FINDING_KEYS))).toMatchObject({ task: null, claimed: "" });
  });
});

describe("waveName", () => {
  it("groups the tranches of one wave and keeps different waves apart", () => {
    const cases: [string, string][] = [
      ["pending (Example review wave 1 of 5)", "Example review"],
      ["pending (Example review wave 5 of 5)", "Example review"],
      ["pending (Example review wave 10 of 10)", "Example review"],
      ["pending (example/library consensus review wave 2)", "example/library consensus review"],
      ["pending (Example proof-system validation wave chunk 3 of 8)", "Example proof-system validation wave"],
      ["pending (owner questions batch 7 of 10: State handling and recovery)", "owner questions"],
      ["pending (security questions R1 swarm batch 2: b2-hashes)", "security questions R1 swarm"],
      ["pending (security questions R2 chunk 1 of 10: Primitives)", "security questions R2"],
      ["Wave 3 Example Tranche 4 (1,000 wallet questions)", "Wave 3 Example"],
      ["pending (Wave 3 Tranche 5: proofs and node synthesis)", "Wave 3 Tranche 5: proofs and node synthesis"],
      ["Wave 3 Track C Backlog (500 wallet questions)", "Wave 3 Track C Backlog (500 wallet questions)"],
      ["campaign example seed wave (TASK-046001..TASK-046100)", "campaign example seed wave (TASK-046001..TASK-046100)"],
      ["pending (Example comparative library wave: vendor/library)", "Example comparative library wave: vendor/library"],
      ["  pending (  )  ", "(no label)"],
      ["", "(no label)"],
    ];
    for (const [label, wave] of cases) expect(waveName(label), label).toBe(wave);
  });
});

// ---------------------------------------------------------------- a report built by hand

const tid = (n: number): string => `TASK-${String(n).padStart(6, "0")}`;
const question = (n: number, over: Partial<TaskFile>): TaskFile => ({ id: tid(n), kind: "lead-research", source: "maintainer", label: "", priority: 90, created: "2026-12-20", held: null, ...over });
const live = (n: number, state: string, over: Partial<ExportTask> = {}): ExportTask => ({ id: tid(n), title: "Question: example", kind: "lead-research", state, priority: 90, fulfilled: 0, ...over });
const nothing = (task: string | null, author: string, day: string, over: Partial<Answer> = {}): Answer => ({ task, authors: [author], day, finding: null, claimed: "", leaseOnly: false, ...over });
const filed = (id: string, task: string | null, author: string, claimed = "low"): Answer => ({ task, authors: [author], day: "2026-12-27", finding: id, claimed, leaseOnly: false });
const outcome = (id: string, state: string, verified: string | null, author: string, over: Partial<ExportFinding> = {}): ExportFinding => ({ id, state, claimed: "low", verified, authors: [author], promoted: false, ...over });

/**
 * 300 questions of one wave in two tranches, 10 of a second wave, one task of another kind and the tasks the Task API
 * generates. Account 1 is the best finder; accounts 7 and 8 are everyone else; account 9 only has promoted findings.
 */
function handBuilt(): ReportInput {
  const tasks: TaskFile[] = [];
  const exportTasks: ExportTask[] = [];
  const answers: Answer[] = [];
  for (let n = 1; n <= 300; n++) {
    tasks.push(question(n, { label: `pending (Alpha review wave ${n % 2 === 1 ? 1 : 2} of 2)`, priority: n % 2 === 1 ? 97 : 99, created: n === 1 ? "2026-12-19" : "2026-12-20" }));
    exportTasks.push(live(n, n <= 250 ? "done" : n <= 290 ? "open" : "paused", { fulfilled: n <= 250 ? 1 : 0 }));
    if (n <= 100) answers.push(nothing(tid(n), "7", "2026-12-22"));
    else if (n <= 200) answers.push(nothing(tid(n), "7", "2026-12-27"));
    else if (n <= 240) answers.push(nothing(tid(n), "1", "2026-12-27"));
  }
  // Tasks 241 to 248 were answered with findings; 249 and 250 are fulfilled with no record that names them.
  answers.push(filed("FND-000001", tid(241), "1"), filed("FND-000002", tid(242), "1"), filed("FND-000003", tid(243), "7"), filed("FND-000004", tid(244), "7"),
    filed("FND-000005", tid(245), "7", "medium"), filed("FND-000006", tid(246), "8", "informational"), filed("FND-000007", tid(247), "7"), filed("FND-000008", tid(248), "8", "low"));
  const findings: ExportFinding[] = [
    outcome("FND-000001", "accepted", "low", "1"), outcome("FND-000002", "accepted", "medium", "1"), outcome("FND-000003", "accepted", "low", "7"),
    outcome("FND-000004", "accepted", "informational", "7"), outcome("FND-000005", "in-review", null, "7", { claimed: "medium" }),
    outcome("FND-000006", "intake", null, "8", { claimed: "informational" }), outcome("FND-000007", "refuted", null, "7"),
    // FND-000008 is not in the export yet. Five promoted findings must not make account 9 a best finder.
    ...[11, 12, 13, 14, 15].map((n) => outcome(`FND-0000${n}`, "accepted", "medium", "9", { promoted: true })),
    outcome("FND-000009", "accepted", "low", "8"),
  ];
  for (let n = 301; n <= 310; n++) {
    tasks.push(question(n, { label: "pending (Beta questions chunk 1 of 1)", priority: 60, created: "2026-12-22" }));
    exportTasks.push(live(n, n === 301 ? "done" : "open", { priority: 60, fulfilled: n === 301 ? 1 : 0 }));
  }
  answers.push(nothing(tid(301), "8", "2026-12-28"));
  // A task of another kind with an accepted finding: listed, never among the questions.
  tasks.push(question(311, { kind: "area-review", label: "pending (Alpha review wave 1 of 2)" }));
  exportTasks.push(live(311, "done", { kind: "area-review", title: "Area review", fulfilled: 1 }));
  answers.push(filed("FND-000009", tid(311), "8"));
  // Generated tasks have no file. The first follow-ups have IDs below the generated range.
  exportTasks.push(
    live(900001, "done", { title: "Follow-up: LEAD-auto-GRV-000001-1", priority: 70, fulfilled: 1 }), live(500, "done", { title: "Follow-up: LEAD-auto-GRV-000002-1", priority: 0, fulfilled: 1 }),
    live(900002, "open", { title: "Question: ASK-000001", priority: 92 }), live(900003, "done", { title: "List new security questions about an area", priority: 96, fulfilled: 2 }),
    live(900004, "full", { title: "MISALIGNMENT cross-check (MIS-1) on GRV-000003", priority: 98, fulfilled: 3 }), live(600, "open", { title: "Question: merged after this commit", priority: 80 }),
    live(900005, "open", { title: "Something new", priority: 50 }), live(900006, "done", { kind: "finding-review", title: "Review FND-000001", fulfilled: 3 }),
  );
  answers.push(nothing(tid(900001), "7", "2026-12-27"), nothing(tid(500), "7", "2026-12-12"));
  // Null results that name no task: one with a lease, one with nothing.
  answers.push(nothing(null, "7", "2026-12-13", { leaseOnly: true }), nothing(null, "8", "2026-12-14"));
  return {
    commit: "0123456789abcdef0123456789abcdef01234567", committedAt: new Date("2026-12-28T12:00:00Z"), tasks, answers, notRead: 2,
    export: { snapshot: "2026-12-28T06:00:00.000Z", tasks: exportTasks, findings },
  };
}

describe("buildReport", () => {
  const report = buildReport(handBuilt(), { topFinders: 1 });
  const row = (label: string) => [...report.waves, ...report.origins, report.questions].find((r) => r.label === label)!;

  it("gives one row per wave, with the tranches of a wave together and small waves folded", () => {
    expect(report.waves.map((r) => r.label)).toEqual(["Alpha review", "1 smaller wave (under 100 tasks each)"]);
    expect(row("Alpha review")).toEqual({
      label: "Alpha review", seeded: "2026-12-19", tasks: 300, priority_min: 97, priority_max: 99, open: 40, paused: 10,
      // 240 null results and 8 findings name a task of the wave; two more slots are fulfilled without a record.
      answers: 250, answers_without_record: 2, null_results: 240, findings: 8,
      // Accepted: FND 1 to 4. Low or above: 1, 2, 3. Medium: 2. Pending: 5, 6 and 8 (8 is not in the export yet).
      accepted: 4, low: 3, medium: 1, pending: 3, low_per_1000: 12,
      // Without account 1: 200 null results and 6 findings; FND 3 is low, FND 5 and 8 are pending and claim low or above.
      // The two answers without a record are split like the records: 250 * 206 / 248 = 207.66 answers.
      ordinary_records: 206, ordinary_low: 1, ordinary_candidates: 3, ordinary_low_per_1000: 4.8, ordinary_candidates_per_1000: 14.4,
      // 148 answers dated 12-26 or later, over two days and the half day of the commit: 59 a day, 40 open tasks.
      recent_answers: 148, recent_days: 2.5, answers_per_day: 59, stock_days: 0.7,
    });
    expect(row("1 smaller wave (under 100 tasks each)")).toMatchObject({ tasks: 10, open: 9, answers: 1, low_per_1000: null, seeded: "2026-12-22", priority_min: 60, priority_max: 60 });
  });

  it("gives one row per exact label when asked for tranches", () => {
    const tranches = buildReport(handBuilt(), { topFinders: 1, tranches: true, minTasks: 0 });
    expect(tranches.waves.map((r) => [r.label, r.tasks, r.priority_min, r.priority_max])).toEqual([
      ["pending (Alpha review wave 1 of 2)", 150, 97, 97], ["pending (Alpha review wave 2 of 2)", 150, 99, 99], ["pending (Beta questions chunk 1 of 1)", 10, 60, 60],
    ]);
  });

  it("gives one row per origin and keeps what is not a question out of the total", () => {
    expect(report.origins.map((r) => [r.label, r.tasks, r.answers])).toEqual([
      ["task files (source maintainer)", 310, 251],
      ["follow-ups to answers", 2, 2],
      ["asked questions", 1, 0],
      ["other generated questions", 1, 0],
      ["task files not in this commit", 1, 0],
      ["graveyard cross-checks", 1, 3],
      ["question sourcing", 1, 2],
      ["no task link", 0, 2],
      ["other task kinds or unknown task", 0, 1],
    ]);
    expect(row("follow-ups to answers")).toMatchObject({ priority_min: 0, priority_max: 70, null_results: 2, seeded: "" });
    expect(row("other task kinds or unknown task")).toMatchObject({ findings: 1, accepted: 1, low: 1 });
    expect(row("all question tasks")).toMatchObject({
      tasks: 315, open: 52, paused: 10, answers: 253, answers_without_record: 2, findings: 8, accepted: 4, low: 3, medium: 1, pending: 3, low_per_1000: 11.9,
    });
  });

  it("prints no rate under the smallest number of answers that carries one", () => {
    expect(MIN_RATE_ANSWERS).toBe(200);
    for (const r of [...report.waves, ...report.origins]) {
      if (r.answers < MIN_RATE_ANSWERS) expect([r.label, r.low_per_1000, r.ordinary_low_per_1000, r.ordinary_candidates_per_1000]).toEqual([r.label, null, null, null]);
    }
  });

  it("says what it could not link, read or date", () => {
    expect(report.counts).toEqual({
      task_files: 311, question_task_files: 310, null_results: 245, findings: 9, records_not_read: 2, lease_only_null_results: 1, lease_only_p90_day: "2026-12-13",
      findings_not_in_export: 1, task_files_not_in_export: 0,
    });
    expect(report.notes).toEqual([
      '1 null results name a lease but no task (nine in ten are dated 2026-12-13 or earlier). As records they are under "no task link"; in the rows of their tasks the fulfilled slots stand in for them under "no rec".',
      "2 record files have no front matter that could be read. They are in no row.",
      "1 findings in the commit are not in the export yet and count as pending.",
      "The export is 6.0 hours older than the commit: outcomes, open counts and fulfilled slots are from that other time.",
    ]);
    const later = handBuilt();
    later.tasks = [...later.tasks, question(400, { label: "pending (Alpha review wave 2 of 2)", held: "paused" }), question(401, { label: "pending (Alpha review wave 2 of 2)" })];
    const withNew = buildReport(later, { topFinders: 1 });
    expect(withNew.counts.task_files_not_in_export).toBe(2);
    expect(withNew.waves[0]).toMatchObject({ tasks: 302, open: 41, paused: 11 });
  });

  it("prints the tables with the limits of use in the first line", () => {
    const text = formatReport(report);
    const lines = text.split("\n");
    expect(lines[0]).toBe("Wave yield report. For maintainers: keep wave rows out of public text, never per target, not for dispatch (issue #63702).");
    expect(lines[1]).toBe("commit 0123456789a of 2026-12-28T12:00:00.000Z; export snapshot 2026-12-28T06:00:00.000Z");
    expect(lines[2]).toBe("read 311 task files (310 questions), 245 null results, 9 findings");
    expect(lines.find((l) => l.startsWith("Alpha review"))!.split(/\s{2,}/)).toEqual(
      ["Alpha review", "2026-12-19", "300", "97-99", "250", "2", "8", "4", "3", "1", "3", "12.0", "4.8", "14.4"]);
    expect(lines.filter((l) => l.startsWith("Alpha review"))[1]!.split(/\s{2,}/)).toEqual(["Alpha review", "40", "10", "59", "2.50", "0.7"]);
    expect(lines.find((l) => l.startsWith("asked questions"))!.split(/\s{2,}/)).toEqual(["asked questions", "-", "1", "92", "0", "0", "0", "0", "0", "0", "0", "-", "-", "-"]);
    expect(text).toContain("\nall question tasks");
  });
});

// ---------------------------------------------------------------- a repository and an export on disk

const TARGETS = ["COD-secret-alpha", "SPC-secret-beta", "IMP-secret-gamma"];
const sha256 = (s: string): string => createHash("sha256").update(s).digest("hex");

function taskFile(id: string, label: string, extra = ""): string {
  return doc([
    `id: "${id}"`, 'type: "task"', "authors: [1001]", 'created: "2026-12-20"', `title: "Question: about ${TARGETS[0]}"`, "links:", '  - type: "about"', `    target: "${TARGETS[0]}"`,
    'kind: "lead-research"', `targets: ["${TARGETS[0]}", "${TARGETS[1]}"]`, "priority: 95", 'source: "maintainer"', `created_by_pr: "${label}"`, ...(extra ? [extra] : []),
  ].join("\n"));
}

/** A throwaway repository with records in the three directories and an export beside it. */
function fixture(test: (repo: string, exportDir: string, commit: string) => Promise<void> | void): Promise<void> | void {
  const dir = mkdtempSync(join(tmpdir(), "wave-yield-"));
  const repo = join(dir, "repo");
  const exportDir = join(dir, "export");
  const git = (...args: string[]) => execFileSync("git", ["-c", "user.name=Example", "-c", "user.email=test@example.invalid", ...args], {
    cwd: repo, encoding: "utf8",
    env: { PATH: process.env.PATH, GIT_CONFIG_GLOBAL: devNull, GIT_CONFIG_NOSYSTEM: "1", GIT_AUTHOR_DATE: "2026-12-28T12:00:00Z", GIT_COMMITTER_DATE: "2026-12-28T12:00:00Z" },
  }).trim();
  const write = (path: string, text: string) => {
    mkdirSync(dirname(join(repo, path)), { recursive: true });
    writeFileSync(join(repo, path), text);
  };
  const done = () => rmSync(dir, { recursive: true, force: true });
  try {
    mkdirSync(repo, { recursive: true });
    git("init", "--quiet", "--template=");
    write("tasks/.gitkeep", "");
    write("tasks/TASK-000001.md", taskFile("TASK-000001", "pending (Gamma review wave 1 of 2)"));
    write("tasks/TASK-000002.md", taskFile("TASK-000002", "pending (Gamma review wave 2 of 2)"));
    write("tasks/TASK-000003.md", taskFile("TASK-000003", "pending (Gamma review wave 2 of 2)", "paused: true"));
    write("tasks/notes.md", "Not a task file.\n");
    write("graveyard/GRV-000001.md", doc(['id: "GRV-000001"', "kind: null-result", "authors: [1002]", "created: 2026-12-27", `subject: ${TARGETS[0]}`, "task: TASK-000001", "lease: LSE-000001"].join("\n")));
    write("graveyard/GRV-000002.md", doc(`{\n  "id": "GRV-000002",\n  "kind": "null-result",\n  "authors": [1002],\n  "created": "2026-12-27",\n  "subject": "TASK-000002",\n  "targets": ["${TARGETS[2]}"]\n}`));
    write("graveyard/GRV-000003.md", doc(["kind: failed-refutation", "authors: [1002]", "task: TASK-000001", `subject: ${TARGETS[1]}`].join("\n")));
    write("graveyard/GRV-000004.md", "A record that lost its front matter.\n");
    write("findings/FND-000001/finding.md", doc(['id: "FND-000001"', "authors: [1003]", 'created: "2026-12-28"', 'task: "TASK-000002"', 'claimed_severity: "medium"', `targets: ["${TARGETS[1]}"]`].join("\n")));
    write("findings/FND-000001/reviews/REV-000001.md", doc(['id: "REV-000001"', 'task: "TASK-000001"', "authors: [1004]"].join("\n")));
    write("findings/coverage/COV-000001.md", doc(['id: "COV-000001"', 'task: "TASK-000001"', "authors: [1004]"].join("\n")));
    git("add", ".");
    git("commit", "--quiet", "-m", "fixture");
    const commit = git("rev-parse", "HEAD");
    // The report reads the commit, not the files: these changes must not show.
    rmSync(join(repo, "tasks/TASK-000002.md"));
    write("graveyard/GRV-000005.md", doc("kind: null-result\ntask: TASK-000001"));

    mkdirSync(exportDir);
    const exportTask = (id: string, state: string, fulfilled: number) => ({ id, title: `Question: about ${TARGETS[0]}`, kind: "lead-research", track: "general", slots: 1, active: 0, fulfilled, state, holders: [], targets: TARGETS, priority: 95, live: true, inBacklog: false });
    writeFileSync(join(exportDir, "tasks.json"), JSON.stringify({ name: "tasks", records: [exportTask("TASK-000001", "done", 1), exportTask("TASK-000002", "done", 1)] }));
    writeFileSync(join(exportDir, "tasks-part-2.json"), JSON.stringify({ name: "tasks-part-2", records: [exportTask("TASK-000003", "paused", 0), { ...exportTask("TASK-900001", "open", 0), title: "Question: ASK-000001" }] }));
    writeFileSync(join(exportDir, "findings-index.json"), JSON.stringify({ name: "findings-index", records: [
      { id: "FND-000001", title: `About ${TARGETS[1]}`, finding_type: "spec-bug", state: "accepted", claimed: "medium", verified: "low", targets: TARGETS, authors: [1003], source: "finding" },
    ] }));
    writeFileSync(join(exportDir, "graveyard.json"), JSON.stringify({ name: "graveyard", records: [{ id: "GRV-000001", subject: TARGETS[0] }] }));
    const result = test(repo, exportDir, commit);
    if (result instanceof Promise) return result.finally(done);
  } catch (err) {
    done();
    throw err;
  }
  done();
}

describe("a repository and an export on disk", () => {
  it("reads task files, null results and findings from the commit, not from the working tree", () => fixture(async (repo, _exportDir, commit) => {
    const checkout = await readCheckout(repo, "HEAD");
    expect(checkout.commit).toBe(commit);
    expect(checkout.committedAt.toISOString()).toBe("2026-12-28T12:00:00.000Z");
    expect(checkout.tasks.map((t) => [t.id, t.label, t.priority, t.held]).sort()).toEqual([
      ["TASK-000001", "pending (Gamma review wave 1 of 2)", 95, null], ["TASK-000002", "pending (Gamma review wave 2 of 2)", 95, null], ["TASK-000003", "pending (Gamma review wave 2 of 2)", 95, "paused"],
    ]);
    expect(checkout.answers.map((a) => [a.finding ?? "null result", a.task, a.authors.join(","), a.day]).sort()).toEqual([
      ["FND-000001", "TASK-000002", "1003", "2026-12-28"], ["null result", "TASK-000001", "1002", "2026-12-27"], ["null result", "TASK-000002", "1002", "2026-12-27"],
    ]);
    expect(checkout.notRead).toBe(1);
    await expect(readCheckout(repo, "no-such-branch")).rejects.toThrow();
  }));

  it("reads only the two export families it needs and keeps no target of a row", () => fixture((_repo, exportDir) => {
    const data = loadExport(exportDir);
    expect(data.snapshot).toBeNull();
    expect(data.tasks.map((t) => t.id)).toEqual(["TASK-000001", "TASK-000002", "TASK-000003", "TASK-900001"]);
    expect(Object.keys(data.tasks[0]!).sort()).toEqual(["fulfilled", "id", "kind", "priority", "state", "title"]);
    expect(data.findings).toEqual([{ id: "FND-000001", state: "accepted", claimed: "medium", verified: "low", authors: ["1003"], promoted: false }]);
    expect(() => loadExport(join(exportDir, "missing"))).toThrow(/run with --fetch/);
  }));

  it("reads every part of both families: a finding in a part left unread would count as pending", () => fixture((_repo, exportDir) => {
    const row = { id: "FND-000002", title: `About ${TARGETS[0]}`, finding_type: "spec-bug", state: "refuted", claimed: "low", verified: null, targets: TARGETS, authors: [1005], source: "finding" };
    writeFileSync(join(exportDir, "findings-index-part-2.json"), JSON.stringify({ name: "findings-index-part-2", records: [row] }));
    // The `findings` family (whole records, with their targets) has part files too. They are not read.
    writeFileSync(join(exportDir, "findings-part-2.json"), JSON.stringify({ name: "findings-part-2", records: [{ ...row, id: "FND-000003" }] }));
    const data = loadExport(exportDir);
    expect(data.findings.map((f) => [f.id, f.state])).toEqual([["FND-000001", "accepted"], ["FND-000002", "refuted"]]);
    expect(data.tasks.map((t) => t.id)).toEqual(["TASK-000001", "TASK-000002", "TASK-000003", "TASK-900001"]);
  }));

  it("builds the whole report from the command line's arguments, with no target of a record in it", () => fixture(async (repo, exportDir, commit) => {
    const report = await run(parseArgs(["--export", exportDir, "--repo", repo, "--min-tasks", "0", "--top-finders", "0"]));
    expect(report.commit).toBe(commit);
    expect(report.waves).toHaveLength(1);
    expect(report.waves[0]).toMatchObject({ label: "Gamma review", tasks: 3, open: 0, paused: 1, answers: 3, null_results: 2, findings: 1, accepted: 1, low: 1, medium: 0, pending: 0 });
    expect(report.origins.map((r) => [r.label, r.tasks])).toEqual([["task files (source maintainer)", 3], ["asked questions", 1]]);
    expect(report.counts).toMatchObject({ task_files: 3, null_results: 2, findings: 1, records_not_read: 1 });
    // Issue #63702: per wave and per origin only. The fixture names its targets in titles, links, subjects and export
    // rows; none of them may reach the report.
    const output = JSON.stringify(report) + formatReport(report);
    for (const target of TARGETS) expect(output).not.toContain(target);
    expect(output).not.toMatch(/\b(?:COD|SPC|IMP|CON|PIN)-/);
  }));
});

describe("fetchExport", () => {
  const files: Record<string, string> = {
    "findings-index": JSON.stringify({ name: "findings-index", records: [] }),
    "findings-index-part-2": JSON.stringify({ name: "findings-index-part-2", records: [] }),
    tasks: JSON.stringify({ name: "tasks", records: [] }),
    "tasks-part-2": JSON.stringify({ name: "tasks-part-2", records: [] }),
    graveyard: JSON.stringify({ name: "graveyard", records: [] }),
    nodes: JSON.stringify({ name: "nodes", records: [] }),
  };
  const manifest = (over: Record<string, { sha256?: string; path?: string }> = {}): string => JSON.stringify({
    schema: "shrincs-content-manifest/1", generated_from_snapshot: "2026-12-28T06:00:00.000Z",
    files: Object.entries(files).map(([name, body]) => ({ name, sha256: sha256(body), path: `/data/content/${sha256(body)}.json`, ...over[name] })),
  });
  /** A site that serves the manifest and the content files, and records what was asked for. */
  function site(manifestBody: string, replace: Record<string, string> = {}): { get: typeof fetch; asked: string[] } {
    const asked: string[] = [];
    const byPath = new Map(Object.entries(files).map(([name, body]) => [`/data/content/${sha256(body)}.json`, replace[name] ?? body]));
    const get = (async (url: string | URL | Request, init?: RequestInit) => {
      const path = String(url).replace("https://site.example", "");
      asked.push(path);
      // Every request has a time limit: without one a dead connection holds the run for minutes.
      if (!(init?.signal instanceof AbortSignal)) throw new Error(`${path} was asked for without a time limit`);
      const body = path === "/data/content-manifest.json" ? manifestBody : byPath.get(path);
      return body === undefined ? new Response("no", { status: 404 }) : new Response(body);
    }) as typeof fetch;
    return { get, asked };
  }
  const inTemp = async (test: (dir: string) => Promise<void>): Promise<void> => {
    const dir = mkdtempSync(join(tmpdir(), "wave-yield-export-"));
    try {
      await test(join(dir, "export"));
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  };

  it("downloads the manifest and the two families, and keeps a file that has not changed", () => inTemp(async (dir) => {
    const first = site(manifest());
    expect(await fetchExport("https://site.example", dir, first.get)).toEqual({ downloaded: 4, reused: 0 });
    expect(first.asked).toEqual(["/data/content-manifest.json", ...["findings-index", "findings-index-part-2", "tasks", "tasks-part-2"].map((n) => `/data/content/${sha256(files[n]!)}.json`)]);
    expect(readFileSync(join(dir, "tasks-part-2.json"), "utf8")).toBe(files["tasks-part-2"]);
    expect(existsSync(join(dir, "graveyard.json"))).toBe(false);
    expect(loadExport(dir)).toEqual({ snapshot: "2026-12-28T06:00:00.000Z", tasks: [], findings: [] });
    const second = site(manifest());
    expect(await fetchExport("https://site.example", dir, second.get)).toEqual({ downloaded: 0, reused: 4 });
    expect(second.asked).toEqual(["/data/content-manifest.json"]);
    // A file that is not the one the manifest names (a download that stopped half way) is not read.
    writeFileSync(join(dir, "tasks-part-2.json"), JSON.stringify({ name: "tasks-part-2", records: [{ id: "TASK-000001" }] }));
    expect(() => loadExport(dir)).toThrow(/tasks-part-2\.json is not the file the manifest beside it names/);
    const third = site(manifest());
    expect(await fetchExport("https://site.example", dir, third.get)).toEqual({ downloaded: 1, reused: 3 });
    expect(loadExport(dir).tasks).toEqual([]);
  }));

  it("writes nothing it could not check against the manifest", () => inTemp(async (dir) => {
    const wrongBytes = site(manifest(), { tasks: `${files.tasks} ` });
    await expect(fetchExport("https://site.example", dir, wrongBytes.get)).rejects.toThrow("tasks: the downloaded bytes do not match the manifest hash");
    expect(existsSync(join(dir, "findings-index.json"))).toBe(true);
    expect(existsSync(join(dir, "tasks.json"))).toBe(false);
    expect(existsSync(join(dir, "content-manifest.json"))).toBe(false);
    // A manifest entry may only name the content file of its own hash on the same site.
    const swapped = site(manifest({ tasks: { path: `/data/content/${sha256(files.graveyard!)}.json` } }));
    await expect(fetchExport("https://site.example", dir, swapped.get)).rejects.toThrow("tasks: unexpected manifest entry");
    const outside = site(manifest({ "tasks-part-2": { path: "/api/v1/snapshot" } }));
    await expect(fetchExport("https://site.example", dir, outside.get)).rejects.toThrow("tasks-part-2: unexpected manifest entry");
    expect(outside.asked).not.toContain("/api/v1/snapshot");
    const down = (async () => new Response("no", { status: 503 })) as typeof fetch;
    await expect(fetchExport("https://site.example", dir, down)).rejects.toThrow("GET https://site.example/data/content-manifest.json: HTTP 503");
  }));
});

describe("command line", () => {
  it("needs an export directory and refuses what it does not know", () => {
    expect(parseArgs(["--export", "data"])).toMatchObject({ exportDir: resolve("data"), fetch: false, repo: ROOT, rev: "HEAD", json: null, tranches: false, minTasks: 100, topFinders: 10, rateDays: 2 });
    expect(parseArgs(["--export", "data", "--fetch", "--tranches", "--rev", "abc123", "--json", "out.json", "--min-tasks", "0", "--top-finders", "5", "--rate-days", "7"]))
      .toMatchObject({ fetch: true, tranches: true, rev: "abc123", json: resolve("out.json"), minTasks: 0, topFinders: 5, rateDays: 7 });
    expect(parseArgs(["--help"]).help).toBe(true);
    expect(() => parseArgs([])).toThrow("--export <dir> is required");
    expect(() => parseArgs(["--export"])).toThrow("--export needs a value");
    expect(() => parseArgs(["--export", "data", "--min-tasks", "many"])).toThrow("--min-tasks needs a whole number of 0 or more");
    expect(() => parseArgs(["--export", "data", "--rev", "--output=x"])).toThrow("--rev needs a commit");
    expect(() => parseArgs(["--export", "data", "--per-target"])).toThrow("unknown argument --per-target");
  });
});

// Owner decision of 2026-12-17 (issue #63702): no public or automatic steering by null-result counts, and no
// saturation figures per target. This report is for a maintainer's terminal. If one of these fails, read the head of
// scripts/ops/wave-yield.ts before changing the test.
describe("limits of use (issue #63702)", () => {
  it("reads no target, link or pin of a record", () => {
    for (const keys of [TASK_KEYS, GRAVEYARD_KEYS, FINDING_KEYS]) {
      for (const key of ["targets", "links", "pins", "title", "summary"]) expect(keys.has(key), key).toBe(false);
    }
    // `subject` is read to find the task of an early null result. A subject that names anything else is not kept.
    const answer = nullResultOf(scanFrontMatter(doc(`kind: null-result\nsubject: ${TARGETS[0]}\nlease: LSE-000001`), GRAVEYARD_KEYS)!);
    expect(JSON.stringify(answer)).not.toContain(TARGETS[0]);
  });

  it("is run by hand: the site, the Task API, the infrastructure, the workflows and the policy files do not mention it", () => {
    const res = spawnSync("git", ["grep", "-l", "--fixed-strings", "-e", "wave-yield", "--", "site", "rust-api", "infra", ".github", "policy"], { cwd: ROOT, encoding: "utf8" });
    // git grep exits with 1 when no tracked file under those paths holds the name.
    expect(res.stdout).toBe("");
    expect(res.status).toBe(1);
  });
});
