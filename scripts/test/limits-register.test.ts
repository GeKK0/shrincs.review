// The limits register (scripts/ops/limits-register.json), the report that measures use against it
// (scripts/ops/limits-report.ts) and the daily workflow that runs the report (.github/workflows/limits.yml).
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { gzipSync } from "node:zlib";
import { describe, expect, it } from "vitest";
import { parse } from "yaml";
import { DEFAULT_TAR_LIMITS, extractTarGz, type TarLimits } from "../../infra/lambdas/lib/tar.ts";
import { DEFAULT_LIMITS } from "../../infra/lambdas/site-deployer/untar.ts";
import { formatCheckLines } from "../ops/check-site-archive-limits.ts";
import {
  buildRow,
  countTarGz,
  definedAt,
  evalValue,
  holds,
  loadRegister,
  locate,
  main,
  parseSiteCheckLine,
  PUSH_WORKFLOW,
  REGISTER_FILE,
  REGISTER_SCHEMA,
  RegisterError,
  registerProblems,
  ROOT,
  RUN_BUDGET_MS,
  show,
  SITE_BUILD_JOB,
  SITE_CHECK_STEP,
  SITE_LOG_TRIES,
  SITE_WORKFLOW,
  type Fetch,
  type Limit,
  type Register,
} from "../ops/limits-report.ts";

const MIB = 1024 * 1024;
const FLAG = { percent_used: 70, days_to_cap: 14, slope_days: 3 };
const NOW = Date.parse("2026-12-28T21:05:00Z");

/** A scratch repository root: `files` written under it, removed after `work`. */
async function inRoot<T>(files: Record<string, string>, work: (root: string) => T | Promise<T>): Promise<T> {
  const root = mkdtempSync(join(tmpdir(), "limits-register-"));
  try {
    for (const [path, text] of Object.entries(files)) {
      mkdirSync(dirname(join(root, path)), { recursive: true });
      writeFileSync(join(root, path), text);
    }
    return await work(root);
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
}

function limit(over: Partial<Limit> & Pick<Limit, "id" | "cap" | "defined">): Limit {
  return { name: `Limit ${over.id}`, unit: "count", measure: "tarball.headers", stops: "Something stops.", raise: "Yes.", ...over };
}

function register(limits: Limit[]): Register {
  return { schema: REGISTER_SCHEMA, about: "A register for a test.", flag: FLAG, limits };
}

describe("limits register", () => {
  const raw = JSON.parse(readFileSync(join(ROOT, REGISTER_FILE), "utf8")) as Register;
  const cap = (id: string) => raw.limits.find((l) => l.id === id)?.cap;

  it("is sound, and every constant it names is in its file, on exactly one line", () => {
    expect(registerProblems(raw)).toEqual([]);
    const reg = loadRegister();
    expect(reg.flag).toEqual(FLAG);
    for (const l of reg.limits) {
      // Throws, naming the file and the text, when a constant changed, moved to another file or was removed.
      const where = definedAt(ROOT, l);
      expect(where, l.id).toHaveLength(l.defined.length);
      for (const at of where) expect(at, l.id).toMatch(/^[A-Za-z0-9_./-]+:[1-9]\d*$/);
    }
  });

  it("holds the values the code enforces", () => {
    expect(cap("lambda-tarball-compressed")).toBe(DEFAULT_TAR_LIMITS.maxCompressedBytes);
    expect(cap("lambda-tarball-kept-bytes")).toBe(DEFAULT_TAR_LIMITS.maxTotalBytes);
    expect(cap("lambda-tarball-entries")).toBe(DEFAULT_TAR_LIMITS.maxEntries);
    expect(cap("site-archive-compressed")).toBe(DEFAULT_LIMITS.maxCompressedBytes);
    expect(cap("site-archive-unpacked")).toBe(DEFAULT_LIMITS.maxTotalBytes);
    expect(cap("site-archive-files")).toBe(DEFAULT_LIMITS.maxFiles);
  });

  it("includes the time content sync allows for the tarball download: the base timeout times its factor", () => {
    const l = raw.limits.find((x) => x.id === "content-sync-download-time")!;
    expect(l.defined.map((d) => [d.file, d.value])).toEqual([["rust-api/src/server.rs", "30"], ["rust-api/src/contentsync.rs", "4"]]);
    expect(l.cap).toBe(120);
    expect(l.unit).toBe("seconds");
    // Seconds are not measured anywhere public: they are estimated from the tarball's size, and the entry says so.
    expect(l.measure).toBe("tarball.compressed_bytes");
    expect(l.divide_by).toBeGreaterThan(0);
    expect(l.estimate).toMatch(/one observation/);
  });

  it("says why a limit is not measured, for every limit this job cannot measure", () => {
    const silent = raw.limits.filter((l) => l.measure === null);
    expect(silent.map((l) => l.id).sort()).toEqual(["api-host-disk", "gate-lambda-memory", "site-deployer-lambda-memory", "train-host-disk"]);
    for (const l of silent) expect(l.not_measured, l.id).toMatch(/\S/);
  });

  it("reads a product of whole numbers the way the constants are written", () => {
    expect(evalValue("2 * 1024 * 1024 * 1024")).toBe(2 ** 31);
    expect(evalValue("800_000")).toBe(800_000);
    expect(evalValue("48G")).toBe(48 * 1024 ** 3);
    expect(evalValue("512M")).toBe(512 * MIB);
    expect(evalValue("30")).toBe(30);
    for (const bad of ["", "1.5", "2 ** 31", "MAX", "4 * x", "-1"]) expect(() => evalValue(bad), bad).toThrow(/not a product of whole numbers/);
  });

  it("matches a constant as a whole, not as part of a longer one", () => {
    expect(holds("default = 128", "default = 128")).toBe(true);
    expect(holds("  default = 1280", "default = 128")).toBe(false);
    expect(holds("my_default = 128", "default = 128")).toBe(false);
    expect(holds("timeout: Duration::from_secs(30))", "30")).toBe(true);
    expect(holds("from_secs(300)", "30")).toBe(false);
    expect(holds("anything", "")).toBe(false);
  });

  it("finds a constant by its text, so lines added above it do not matter, and fails when the constant itself changes", async () => {
    const d = { file: "src/caps.ts", text: "maxEntries: 800_000,", value: "800_000" };
    await inRoot({ "src/caps.ts": "export const CAPS = {\n  maxEntries:   800_000,\n};\n" }, (root) => {
      expect(locate(root, d)).toBe(2);
      // Unrelated lines above: still found, at its new line. This is why the register stores no line number.
      writeFileSync(join(root, d.file), "// a comment\n// another\nexport const CAPS = {\n\tmaxEntries: 800_000,\n};\n");
      expect(locate(root, d)).toBe(4);
      // The value changed.
      writeFileSync(join(root, d.file), "export const CAPS = {\n  maxEntries: 900_000,\n};\n");
      expect(() => locate(root, d)).toThrow(RegisterError);
      expect(() => locate(root, d)).toThrow(/src\/caps\.ts: "maxEntries: 800_000," is on 0 lines, expected exactly one.*update scripts\/ops\/limits-register\.json/);
      // The same text twice: the register must say which one.
      writeFileSync(join(root, d.file), "const A = {\n  maxEntries: 800_000,\n};\nconst B = {\n  maxEntries: 800_000,\n};\n");
      expect(() => locate(root, d)).toThrow(/is on 2 lines/);
      // The file is gone.
      rmSync(join(root, d.file));
      expect(() => locate(root, d)).toThrow(/src\/caps\.ts: no such file/);
    });
  });

  it("with `after`, finds a constant under the line that names it", async () => {
    const tf = [
      'variable "instance_type" {',
      '  default     = "r8g.2xlarge"',
      "}",
      'variable "data_volume_gib" {',
      "  type        = number",
      "  default     = 128",
      "}",
      'variable "root_volume_gib" {',
      '  description = "Encrypted gp3 root volume size."',
      "  type        = number",
      "  default     = 128",
      "}",
      "",
    ].join("\n");
    await inRoot({ "infra/variables.tf": tf }, (root) => {
      const d = { file: "infra/variables.tf", text: "default = 128", value: "128" };
      expect(() => locate(root, d)).toThrow(/is on 2 lines/);
      expect(locate(root, { ...d, after: 'variable "root_volume_gib" {' })).toBe(11);
      expect(locate(root, { ...d, after: 'variable "data_volume_gib" {' })).toBe(6);
      // The block ends where the indentation does: the next variable's default is not this one's.
      expect(() => locate(root, { ...d, after: 'variable "instance_type" {' })).toThrow('"default = 128" is on 0 lines in the block under "variable "instance_type" {"');
      expect(() => locate(root, { ...d, after: 'variable "swap_gib" {' })).toThrow('"variable "swap_gib" {" is on 0 lines, expected exactly one');
    });
  });

  it("reports what is wrong with a register", () => {
    const defined = [{ file: "a.ts", text: "max: 2 * 1024,", value: "2 * 1024" }];
    const good = limit({ id: "a-cap", cap: 2048, defined });
    expect(registerProblems(register([good]))).toEqual([]);
    const problems = (l: Limit) => registerProblems(register([l])).join("\n");
    expect(problems({ ...good, cap: 4096 })).toMatch(/a-cap: cap is 4096 but the values in defined multiply to 2048/);
    expect(problems({ ...good, defined: [{ ...defined[0]!, value: "2048" }] })).toMatch(/value "2048" is not part of text/);
    expect(problems({ ...good, defined: [{ ...defined[0]!, text: "max: 2 * 10240,", value: "2 * 1024" }] })).toMatch(/value "2 \* 1024" is not part of text/);
    expect(problems({ ...good, defined: [] })).toMatch(/defined must name at least one place/);
    expect(problems({ ...good, measure: null })).toMatch(/measure is null, so not_measured must say why/);
    expect(problems({ ...good, measure: "tarball.bogus" as never })).toMatch(/measure must be null or one of/);
    expect(problems({ ...good, unit: "GiB" })).toMatch(/a measured limit is in bytes, count or seconds/);
    expect(problems({ ...good, divide_by: 7 })).toMatch(/needs estimate/);
    expect(problems({ ...good, id: "Not An Id" })).toMatch(/id must be lower-case words joined by hyphens/);
    const acknowledged = { up_to_percent: 80, until: "2027-01-12", reason: "A smaller archive is on its way." };
    expect(problems({ ...good, acknowledged })).toBe("");
    for (const up_to_percent of [0, 100, Number.NaN, "80" as never]) {
      expect(problems({ ...good, acknowledged: { ...acknowledged, up_to_percent } })).toMatch(/up_to_percent must be above 0 and below 100/);
    }
    for (const until of ["2027-02-30", "2027-1-12", "soon", "2027-01-12T00:00:00Z", undefined as never]) {
      expect(problems({ ...good, acknowledged: { ...acknowledged, until } })).toMatch(/until must be a day, YYYY-MM-DD/);
    }
    expect(problems({ ...good, acknowledged: { ...acknowledged, reason: " " } })).toMatch(/reason must say what is being done/);
    expect(problems({ ...good, acknowledged: null as never })).toMatch(/up_to_percent must be above 0/);
    expect(problems({ ...good, measure: null, not_measured: "Not public.", acknowledged })).toMatch(/acknowledged needs a measured limit/);
    expect(registerProblems(register([good, good])).join("\n")).toMatch(/a-cap: id is used twice/);
    expect(registerProblems({ ...register([good]), schema: "other/1" })).toContain(`schema must be "${REGISTER_SCHEMA}"`);
    expect(registerProblems(null)).toEqual(["the register is not a JSON object"]);
  });
});

// ---- tar fixtures ---------------------------------------------------------------------------------------------------

function tarEntry(name: string, type: string, data: Buffer = Buffer.alloc(0), sizeField = data.length): Buffer {
  const h = Buffer.alloc(512);
  h.write(name, 0, 100, "utf8");
  h.write("0000644\0", 100, "latin1");
  h.write("0000000\0", 108, "latin1");
  h.write("0000000\0", 116, "latin1");
  h.write(`${sizeField.toString(8).padStart(11, "0")}\0`, 124, "latin1");
  h.write("00000000000\0", 136, "latin1");
  h.write("        ", 148, "latin1");
  h.write(type, 156, "latin1");
  h.write("ustar\0" + "00", 257, "latin1");
  let sum = 0;
  for (const b of h) sum += b;
  h.write(`${sum.toString(8).padStart(6, "0")}\0 `, 148, "latin1");
  return Buffer.concat([h, data, Buffer.alloc((512 - (data.length % 512)) % 512)]);
}

function paxRecord(key: string, value: string): Buffer {
  const body = ` ${key}=${value}\n`;
  let length = body.length + 1;
  while (String(length).length + body.length !== length) length = String(length).length + body.length;
  return Buffer.from(`${length}${body}`, "utf8");
}

/** Bytes that gzip cannot shrink, so that inflated chunks do not fall on 512-byte boundaries. */
function noise(n: number): Buffer {
  const out = Buffer.alloc(n);
  let x = 0x2545f491;
  for (let i = 0; i < n; i++) {
    x ^= x << 13;
    x ^= x >>> 17;
    x ^= x << 5;
    out[i] = x & 0xff;
  }
  return out;
}

interface Archive {
  gz: Buffer;
  headers: number;
  files: number;
  dirs: number;
  fileBytes: number;
}

/** A tarball shaped like GitHub's: a pax global header, a top directory, `files` record files under `tasks/`. */
function archive(files: number, fileSize = 700): Archive {
  const top = "o-r-0123abc";
  const parts = [
    tarEntry("pax_global_header", "g", paxRecord("comment", "0123abc0123abc0123abc0123abc0123abc0123ab")),
    tarEntry(`${top}/`, "5"),
    tarEntry(`${top}/tasks/`, "5"),
  ];
  for (let i = 0; i < files; i++) parts.push(tarEntry(`${top}/tasks/TASK-${i}.md`, "0", noise(fileSize + i)));
  const fileBytes = Array.from({ length: files }, (_, i) => fileSize + i).reduce((a, b) => a + b, 0);
  return { gz: gzipSync(Buffer.concat([...parts, Buffer.alloc(1024)])), headers: 3 + files, files, dirs: 2, fileBytes };
}

async function* pieces(data: Buffer, size: number): AsyncIterable<Uint8Array> {
  for (let i = 0; i < data.length; i += size) yield data.subarray(i, i + size);
}

describe("countTarGz", () => {
  it("counts what the Lambda extractor and content sync limit, whatever the chunk sizes", async () => {
    const a = archive(40);
    for (const size of [13, 1000, a.gz.length]) {
      const c = await countTarGz(pieces(a.gz, size));
      expect(c, `pieces of ${size}`).toMatchObject({ compressedBytes: a.gz.length, headers: a.headers, files: a.files, dirs: a.dirs, fileBytes: a.fileBytes });
      expect(c.streamBytes % 512).toBe(0);
    }
  });

  it("counts a file whose size is in a pax header, a symlink, and an empty file", async () => {
    const top = "o-r-0123abc";
    const big = noise(3000);
    const gz = gzipSync(Buffer.concat([
      tarEntry("pax_global_header", "g", paxRecord("comment", "x")),
      tarEntry(`${top}/`, "5"),
      tarEntry(`${top}/PaxHeaders/big.bin`, "x", paxRecord("size", String(big.length))),
      tarEntry(`${top}/big.bin`, "0", big, 0), // the header's own size field is wrong on purpose: pax wins
      tarEntry(`${top}/link`, "2"),
      tarEntry(`${top}/empty.md`, "0"),
      Buffer.alloc(1024),
    ]));
    const c = await countTarGz(pieces(gz, 17));
    expect(c).toMatchObject({ headers: 6, files: 2, dirs: 1, fileBytes: big.length });
  });

  it("measures exactly the thresholds of infra/lambdas/lib/tar.ts", async () => {
    const a = archive(25);
    const c = await countTarGz(pieces(a.gz, 4096));
    const run = (limits: Partial<TarLimits>) => extractTarGz([a.gz], "/limits-register-test", { ...DEFAULT_TAR_LIMITS, ...limits }, undefined, () => {});
    // At the counted value the extractor accepts the archive; one less and it refuses it.
    const kept = await run({ maxCompressedBytes: c.compressedBytes, maxEntries: c.headers, maxTotalBytes: c.fileBytes });
    expect(kept).toMatchObject({ files: c.files, bytes: c.fileBytes });
    await expect(run({ maxEntries: c.headers - 1 })).rejects.toThrow("too many archive entries");
    await expect(run({ maxTotalBytes: c.fileBytes - 1 })).rejects.toThrow("archive larger than the decompressed limit");
    await expect(run({ maxCompressedBytes: c.compressedBytes - 1 })).rejects.toThrow("archive larger than the compressed limit");
  });

  it("refuses a stream that is not a tar archive or ends inside an entry", async () => {
    await expect(countTarGz(pieces(gzipSync(Buffer.alloc(2048, 0x61)), 100))).rejects.toThrow(/not a tar header/);
    const cut = gzipSync(tarEntry("o-r-0/a.md", "0", noise(2000)).subarray(0, 1024));
    await expect(countTarGz(pieces(cut, 100))).rejects.toThrow(/ended inside an entry/);
    await expect(countTarGz(pieces(archive(3).gz.subarray(0, 200), 50))).rejects.toThrow();
  });
});

describe("parseSiteCheckLine", () => {
  const stats = { compressedBytes: Math.round(1795.8 * MIB), totalBytes: Math.round(10201.1 * MIB), fileCount: 415_834, maxFileBytes: 60 * MIB, largestFile: "a", maxPathLength: 1, longestPath: "a" };

  it("reads the line that check-site-archive-limits.ts prints, as a build log carries it", () => {
    const [line] = formatCheckLines(stats, [], []);
    const log = `\uFEFF2026-12-28T20:26:40.1000000Z Current runner version: '2.338.2'\n2026-12-28T20:41:18.0283255Z ${line}\n2026-12-28T20:41:19.0000000Z done\n`;
    expect(parseSiteCheckLine(log)).toEqual({ at: "2026-12-28T20:41:18Z", compressedBytes: stats.compressedBytes, unpackedBytes: stats.totalBytes, files: 415_834 });
    // Without a timestamp (a local run), and with Windows line ends.
    expect(parseSiteCheckLine(`${line}\r\n`)).toEqual({ compressedBytes: stats.compressedBytes, unpackedBytes: stats.totalBytes, files: 415_834 });
  });

  it("reads a build that is over a cap, takes the last line, and finds nothing in a log without one", () => {
    const over = { ...stats, compressedBytes: 2100 * MIB };
    const [first] = formatCheckLines(stats, [], []);
    const [last] = formatCheckLines(over, ["site.tgz compressed size exceeds"], []);
    expect(parseSiteCheckLine(`2026-12-31T08:40:00.0Z ${first}\n2026-12-31T08:41:00.0Z ${last}\n`)).toMatchObject({ at: "2026-12-31T08:41:00Z", compressedBytes: 2100 * MIB });
    expect(parseSiteCheckLine("2026-12-28T20:41:18.0Z echo site.tgz limits check: later\n")).toBeUndefined();
    expect(parseSiteCheckLine("")).toBeUndefined();
  });
});

describe("buildRow", () => {
  const l = limit({ id: "entries", cap: 1000, defined: [{ file: "a.ts", text: "max: 1000,", value: "1000" }] });
  /** Midnight of a day of December 2026; a fraction is part of a day. */
  const at = (day: number) => new Date(Date.UTC(2026, 11, 1) + (day - 1) * 86_400_000).toISOString();
  const row = (now: number, earlier?: number, days = 3) =>
    buildRow(l, ["a.ts:1"], FLAG, NOW, { now: { at: at(28), value: now }, ...(earlier === undefined ? {} : { earlier: { at: at(28 - days), value: earlier } }) });

  it("gives percent used, growth a day, days to the cap and its date", () => {
    const r = row(400, 340);
    expect(r).toMatchObject({ use: 400, percent: 40, perDay: 20, daysLeft: 30, capDate: "2027-01-27", flags: [] });
  });

  it("flags at 70% used or more", () => {
    expect(row(699).flags).toEqual([]);
    expect(row(700).flags).toEqual(["70.0% used"]);
    expect(row(1000).flags).toEqual(["past the cap"]);
    expect(row(1200, 900).flags).toEqual(["past the cap"]);
  });

  it("flags under 14 days to the cap", () => {
    // 600 of 1000 used: 400 left. At 28 a day that is 14.3 days, at 29 a day 13.8.
    expect(row(600, 600 - 28 * 3).flags).toEqual([]);
    expect(row(600, 600 - 29 * 3).flags).toEqual(["13.8 days to the cap"]);
    expect(row(900, 600).flags).toEqual(["90.0% used", "1.0 days to the cap"]);
  });

  it("acknowledges a flag up to its percent and through its day, and never past the cap", () => {
    const acknowledged = { up_to_percent: 80, until: "2026-12-30", reason: "Being worked on." };
    const ack = (now: number, nowMs = NOW, earlier?: number) =>
      buildRow({ ...l, acknowledged }, ["a.ts:1"], FLAG, nowMs, { now: { at: at(28), value: now }, ...(earlier === undefined ? {} : { earlier: { at: at(25), value: earlier } }) });
    expect(ack(750)).toMatchObject({ acknowledged: true, flags: ["75.0% used"] });
    expect(ack(800)).toMatchObject({ acknowledged: true, flags: ["80.0% used"] });
    // Flagged for its days only: the same percent and day bound it.
    expect(ack(600, NOW, 300)).toMatchObject({ acknowledged: true, flags: ["4.0 days to the cap"] });
    expect(ack(801)).toMatchObject({ acknowledged: false, flags: ["80.1% used", "the acknowledgement covered use up to 80%"] });
    expect(ack(1000)).toMatchObject({ acknowledged: false, flags: ["past the cap", "the acknowledgement does not cover a limit that is past its cap"] });
    expect(ack(750, Date.parse("2026-12-30T23:59:59Z")).acknowledged).toBe(true);
    expect(ack(750, Date.parse("2026-12-31T00:00:00Z"))).toMatchObject({ acknowledged: false, flags: ["75.0% used", "the acknowledgement ended on 2026-12-30"] });
    // Not flagged: nothing to acknowledge, and a note says so, even after the day.
    for (const t of [NOW, Date.parse("2027-02-01T00:00:00Z")]) {
      const r = ack(500, t);
      expect(r).toMatchObject({ acknowledged: false, flags: [] });
      expect(r.notes.join()).toMatch(/acknowledgement can be removed/);
    }
    expect(row(750).acknowledged).toBe(false);
  });

  it("gives no days to the cap when use does not grow, and no growth figure from one measurement or from two too close together", () => {
    expect(row(400, 430)).toMatchObject({ perDay: -10, flags: [] });
    expect(row(400, 430).daysLeft).toBeUndefined();
    expect(row(400).perDay).toBeUndefined();
    expect(row(400, 300, 0.5).perDay).toBeUndefined();
    expect(buildRow(l, ["a.ts:1"], FLAG, NOW)).toMatchObject({ flags: [] });
    expect(buildRow(l, ["a.ts:1"], FLAG, NOW).use).toBeUndefined();
  });

  it("turns a measurement into the limit's unit for an estimated limit, and says it is an estimate", () => {
    const seconds = limit({ id: "download-time", cap: 120, unit: "seconds", defined: l.defined, measure: "tarball.compressed_bytes", divide_by: 7 * MIB, estimate: "Seconds are estimated at 7 MiB a second." });
    const r = buildRow(seconds, ["a.rs:1", "b.rs:2"], FLAG, NOW, { now: { at: at(28), value: 588 * MIB }, earlier: { at: at(25), value: 462 * MIB } });
    expect(r.use).toBeCloseTo(84, 6);
    expect(r.percent).toBeCloseTo(70, 6);
    expect(r.perDay).toBeCloseTo(6, 6);
    expect(r.daysLeft).toBeCloseTo(6, 6);
    expect(r.flags).toEqual(["70.0% used", "6.0 days to the cap"]);
    expect(r.notes).toEqual(["Seconds are estimated at 7 MiB a second."]);
  });

  it("notes a running system that reports another limit than the repository", () => {
    const mem = limit({ id: "memory", cap: 48 * 1024 * MIB, unit: "bytes", defined: l.defined, measure: "api.peak_rss_bytes" });
    expect(buildRow(mem, [], FLAG, NOW, { now: { at: at(28), value: MIB } }, 48 * 1024 * MIB).notes).toEqual([]);
    expect(buildRow(mem, [], FLAG, NOW, { now: { at: at(28), value: MIB } }, 32 * 1024 * MIB).notes).toEqual([
      "The running system reports a limit of 32,768.0 MiB; the register and the repository say 49,152.0 MiB.",
    ]);
  });

  it("writes values for people", () => {
    expect(show(1785.2 * MIB, "bytes")).toBe("1,785.2 MiB");
    expect(show(413_905, "count")).toBe("413,905");
    expect(show(81.4, "seconds")).toBe("81.4 s");
    expect(show(10_240, "MiB")).toBe("10,240 MiB");
  });
});

// ---- a whole run against a stand-in for GitHub and the Task API ---------------------------------------------------------

const HEAD = { sha: "a".repeat(40), date: "2026-12-28T21:00:00Z" };
/** The tip main had three days before HEAD: a merge made by the train, pushed half a minute later. */
const OLDER = { sha: "b".repeat(40), date: "2026-12-25T20:59:00Z", pushed: "2026-12-25T20:59:30Z" };
/**
 * A contributor's pull request commit, written ten seconds before that three-day mark and merged after it. It is
 * what GitHub's `/commits?sha=main&until=` answers with, and its tree is a much older main plus one file.
 */
const PR = { sha: "c".repeat(40), date: "2026-12-25T20:59:50Z" };
const SITE = "https://status.example";

interface SiteRunFixture {
  id: number;
  conclusion: string;
  created_at: string;
  updated_at: string;
  /** The build job's log. Without one the build failed before its limit check. */
  log?: string;
  /** Conclusion of the limit-check step, when it is not what `log` implies. */
  step?: string;
  /** An HTTP status to answer the log download with. */
  logStatus?: number;
}

interface World {
  /** Tarballs by commit sha. */
  tarballs: Record<string, Buffer>;
  /** Pushes to main, newest first, as the push runs of ci.yml record them. */
  pushes: { head_sha: string; created_at: string; timestamp: string }[];
  /** Completed site runs, newest first. */
  runs: SiteRunFixture[];
  /** Body of /api/v1/status/live, or an HTTP status to answer with. */
  live: unknown;
}

function siteLog(at: string, compressedMiB: number, unpackedMiB: number, files: number): string {
  return `${at.replace("Z", ".1234567Z")} site.tgz limits check: compressed=${compressedMiB.toFixed(1)}/2048 MiB, uncompressed=${unpackedMiB.toFixed(1)}/16384 MiB, files=${files}/1000000, maxFile=60.5/512 MiB\n`;
}

function live(peakRssMb: number, maxMb = 49_152): { generated_at: string; service: { started_at: string; content_sync: Record<string, unknown>; memory_detail: Record<string, unknown> } } {
  return {
    generated_at: "2026-12-28T21:00:05.000Z",
    service: {
      started_at: "2026-12-28T13:12:36.065Z",
      content_sync: { enabled: true, age_seconds: 58, last_outcome: "imported" },
      memory_detail: { at: "2026-12-28T21:00:04.000Z", rss_mb: 8721, peak_rss_mb: peakRssMb, cgroup: { current_mb: 24_688, peak_mb: 32_019, max_mb: maxMb, events: { oom_kill: 0 } } },
    },
  };
}

function standIn(world: World): { fetch: Fetch; seen: { url: string; auth?: string; redirect?: string }[] } {
  const seen: { url: string; auth?: string; redirect?: string }[] = [];
  const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });
  const to = (location: string) => new Response(null, { status: 302, headers: { location } });
  const before = (u: URL) => {
    const created = u.searchParams.get("created");
    return created === null ? Number.POSITIVE_INFINITY : Date.parse(created.replace(/^<=/, ""));
  };
  const fetch: Fetch = async (url, init) => {
    seen.push({ url, auth: init?.headers?.Authorization, redirect: init?.redirect });
    const u = new URL(url);
    if (u.origin === SITE && u.pathname === "/api/v1/status/live") return typeof world.live === "number" ? json({ error: "unavailable" }, world.live) : json(world.live);
    if (u.origin === "https://codeload.example") return new Response(world.tarballs[u.pathname.slice(1)]);
    if (u.origin === "https://logs.example") return new Response(world.runs.find((r) => `/${r.id}` === u.pathname)?.log ?? "no limits line here\n");
    if (u.origin !== "https://api.github.com") return json({ message: "unexpected host" }, 500);
    const path = u.pathname.replace("/repos/o/r", "");
    if (path === "/commits") {
      // As GitHub does: without `until` the tip of main, with it the newest commit by date, a pull request commit.
      const pick = u.searchParams.get("until") === null ? { ...HEAD, parents: 2 } : { ...PR, parents: 1 };
      return json([{ sha: pick.sha, commit: { committer: { date: pick.date } }, parents: Array.from({ length: pick.parents }, () => ({ sha: "e".repeat(40) })) }]);
    }
    if (path.startsWith("/tarball/")) return path.slice(9) in world.tarballs ? to(`https://codeload.example/${path.slice(9)}`) : json({ message: "Not Found" }, 404);
    if (path === "/actions/workflows/ci.yml/runs") {
      if (u.searchParams.get("branch") !== "main" || u.searchParams.get("event") !== "push") return json({ message: "the stand-in lists push runs on main only" }, 422);
      const runs = world.pushes.filter((r) => Date.parse(r.created_at) <= before(u)).slice(0, Number(u.searchParams.get("per_page") ?? 30));
      return json({ workflow_runs: runs.map((r) => ({ head_sha: r.head_sha, created_at: r.created_at, event: "push", head_branch: "main", head_commit: { id: r.head_sha, timestamp: r.timestamp } })) });
    }
    if (path === "/actions/workflows/site.yml/runs") {
      return json({ workflow_runs: world.runs.filter((r) => Date.parse(r.created_at) <= before(u)).map(({ id, conclusion, created_at, updated_at }) => ({ id, conclusion, created_at, updated_at })) });
    }
    const jobs = /^\/actions\/runs\/(\d+)\/jobs$/.exec(path);
    if (jobs) {
      const run = world.runs.find((r) => r.id === Number(jobs[1]));
      // A build that failed in an earlier step skipped the steps after it, as GitHub reports them.
      const check = run?.step ?? (run?.log === undefined ? "skipped" : "success");
      const steps = [
        { name: "Set up job", conclusion: "success" },
        { name: "build", conclusion: check === "skipped" ? "failure" : "success" },
        { name: "pack site.tgz", conclusion: check === "skipped" ? "skipped" : "success" },
        { name: "verify site.tgz fits site-deployer limits", conclusion: check },
        { name: "Complete job", conclusion: "success" },
      ];
      return json({ jobs: [{ id: Number(jobs[1]) + 1, name: "build", steps }, { id: Number(jobs[1]) + 2, name: "site-publish", steps: [] }] });
    }
    const logs = /^\/actions\/jobs\/(\d+)\/logs$/.exec(path);
    if (logs) {
      const status = world.runs.find((r) => r.id === Number(logs[1]) - 1)?.logStatus;
      return status === undefined ? to(`https://logs.example/${Number(logs[1]) - 1}`) : json({ message: "gone" }, status);
    }
    return json({ message: "Not Found" }, 404);
  };
  return { fetch, seen };
}

describe("limits report", () => {
  const now = archive(7); // 10 tar headers
  const earlier = archive(4); // 7 tar headers, three days and a minute earlier
  const world = (): World => ({
    tarballs: { [HEAD.sha]: now.gz, [OLDER.sha]: earlier.gz, [PR.sha]: archive(1).gz },
    pushes: [
      { head_sha: HEAD.sha, created_at: "2026-12-28T21:00:20Z", timestamp: HEAD.date },
      { head_sha: OLDER.sha, created_at: OLDER.pushed, timestamp: OLDER.date },
      { head_sha: "d".repeat(40), created_at: "2026-12-25T20:30:00Z", timestamp: "2026-12-25T20:29:40Z" },
    ],
    runs: [
      { id: 500, conclusion: "failure", created_at: "2026-12-28T20:26:30Z", updated_at: "2026-12-28T20:42:16Z", log: siteLog("2026-12-28T20:41:18Z", 1795.8, 10201.1, 415_834) },
      { id: 400, conclusion: "cancelled", created_at: "2026-12-28T16:27:10Z", updated_at: "2026-12-28T16:28:00Z" },
      { id: 300, conclusion: "failure", created_at: "2026-12-25T20:25:56Z", updated_at: "2026-12-25T20:35:32Z" }, // failed before the limits line
      { id: 200, conclusion: "success", created_at: "2026-12-25T16:27:09Z", updated_at: "2026-12-25T16:54:34Z", log: siteLog("2026-12-25T16:41:18Z", 1475.8, 8701.1, 355_834) },
    ],
    live: live(12_847),
  });
  /** A root whose register has one limit for each thing the report measures, with caps a test chooses. */
  const files = (caps: { headers: number; siteMiB: number; memoryG: number }) => {
    const source = `export const CAPS = {\n  maxEntries: ${caps.headers},\n  maxCompressedBytes: ${caps.siteMiB} * 1024 * 1024,\n};\n`;
    const reg = register([
      limit({ id: "tarball-entries", name: "Tarball entries", cap: caps.headers, defined: [{ file: "src/caps.ts", text: `maxEntries: ${caps.headers},`, value: String(caps.headers) }], measure: "tarball.headers", stops: "The gate refuses every pull request.", raise: "Yes: one constant." }),
      limit({ id: "site-archive", name: "Site archive", cap: caps.siteMiB * MIB, unit: "bytes", defined: [{ file: "src/caps.ts", text: `maxCompressedBytes: ${caps.siteMiB} * 1024 * 1024,`, value: `${caps.siteMiB} * 1024 * 1024` }], measure: "site.compressed_bytes" }),
      limit({ id: "api-memory", name: "Task API memory", cap: caps.memoryG * 1024 * MIB, unit: "bytes", defined: [{ file: "host/api.service", text: `MemoryMax=${caps.memoryG}G`, value: `${caps.memoryG}G` }], measure: "api.peak_rss_bytes" }),
      limit({ id: "host-disk", name: "Host disk", cap: 128, unit: "GiB", defined: [{ file: "host/disk.tf", after: 'variable "root_volume_gib" {', text: "default = 128", value: "128" }], measure: null, not_measured: "No disk figure is published." }),
    ]);
    return {
      [REGISTER_FILE]: JSON.stringify(reg),
      "src/caps.ts": source,
      "host/api.service": `[Service]\n# 48G of the host\nMemoryMax=${caps.memoryG}G\n`,
      "host/disk.tf": 'variable "root_volume_gib" {\n  type    = number\n  default = 128\n}\n',
    };
  };
  /** Times of day on 2026-12-25 before the three-day mark of the site archive (20:41:18Z), newest first. */
  const BEFORE_MARK = ["20:10", "19:40", "19:10", "18:40", "18:10"];
  const run = async (root: string, w: World, env: Record<string, string | undefined> = { GITHUB_TOKEN: "test-token" }, argv: string[] = ["--repo", "o/r", "--site", SITE]) => {
    const { fetch, seen } = standIn(w);
    const out: string[] = [];
    const err: string[] = [];
    const code = await main(argv, env, { root, fetch, now: () => NOW, pause: async () => {}, out: (t) => out.push(t), err: (t) => err.push(t) });
    return { code, out: out.join(""), err: err.join(""), seen };
  };

  it("prints the table, flags what is at 70% or under 14 days, and exits 1", async () => {
    await inRoot(files({ headers: 20, siteMiB: 2048, memoryG: 48 }), async (root) => {
      const summary = join(root, "summary.md");
      const r = await run(root, world(), { GITHUB_TOKEN: "test-token", GITHUB_STEP_SUMMARY: summary });
      expect(r.code).toBe(1);
      expect(r.out).toContain("# Limits register, 2026-12-28T21:05:00Z");
      expect(r.out).toContain("Flagged: 2 of 3 measured limits. A limit is flagged at 70% used or more, or under 14 days from its cap.");
      // 10 of 20 headers; 7 three days earlier, so one a day and ten days left: flagged for the days, not for the 50%.
      expect(r.out).toContain("| Tarball entries | 20 | 10 | 50.0% | +1 | 10.0 (2027-01-07) | `src/caps.ts:2` | 10.0 days to the cap |");
      // 1,795.8 of 2,048 MiB; 320 MiB less three days and four hours earlier, so 101.1 MiB a day and 2.5 days left.
      expect(r.out).toContain("| Site archive | 2,048.0 MiB | 1,795.8 MiB | 87.7% | +101.1 MiB | 2.5 (2026-12-31) | `src/caps.ts:3` | 87.7% used; 2.5 days to the cap |");
      // One sample of memory: percent used, no growth figure, not flagged at 26%.
      expect(r.out).toContain("| Task API memory | 49,152.0 MiB | 12,847.0 MiB | 26.1% | n/a | n/a | `host/api.service:3` |  |");
      expect(r.out).toContain("## Flagged");
      expect(r.out).toContain("- **Tarball entries**: 10.0 days to the cap. What stops: The gate refuses every pull request. Can it be raised? Yes: one constant.");
      expect(r.out).toContain("## Registered, not measured by this job");
      expect(r.out).toContain("- Host disk: cap 128 GiB, set at `host/disk.tf:3`. No disk figure is published.");
      expect(r.out).toContain("Build log of site run 500 (2026-12-28T20:41:18Z; the run ended in failure)");
      expect(r.out).toContain("Build log of site run 200 (2026-12-25T16:41:18Z; the run ended in success)");
      expect(r.out).toContain('Content sync, for context: its last attempt was 58 s before that sample and ended in "imported".');
      expect(r.out).not.toContain("Could not be measured today");
      // One error annotation for each flagged limit, after the table.
      const annotations = r.out.split("\n").filter((line) => line.startsWith("::error "));
      expect(annotations).toHaveLength(2);
      expect(annotations[0]).toContain("::error title=Limit%3A Tarball entries::10.0 days to the cap (10 of 20, set at src/caps.ts:2).");
      // The same table goes to the job summary.
      expect(readFileSync(summary, "utf8")).toBe(r.out.slice(0, r.out.indexOf("::error ")));
    });
  });

  it("exits 0 when nothing is flagged", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const r = await run(root, world());
      expect(r.code).toBe(0);
      expect(r.out).toContain("Flagged: 0 of 3 measured limits.");
      expect(r.out).toContain("| Tarball entries | 100 | 10 | 10.0% | +1 | 90.0 (2027-03-28) | `src/caps.ts:2` |  |");
      expect(r.out).not.toContain("## Flagged");
      expect(r.out).not.toContain("::error");
    });
  });

  /** The files of a root with an `acknowledged` on the named limits. */
  const withAck = (from: ReturnType<typeof files>, acks: Record<string, Limit["acknowledged"]>) => {
    const reg = JSON.parse(from[REGISTER_FILE]) as Register;
    for (const l of reg.limits) if (acks[l.id]) l.acknowledged = acks[l.id];
    return { ...from, [REGISTER_FILE]: JSON.stringify(reg) };
  };

  it("exits 0 when every flagged limit is acknowledged, and still shows them, as warnings", async () => {
    const until = "2027-01-12";
    const acks = { "tarball-entries": { up_to_percent: 60, until, reason: "The gate will read less." }, "site-archive": { up_to_percent: 90, until, reason: "Fewer pages." } };
    await inRoot(withAck(files({ headers: 20, siteMiB: 2048, memoryG: 48 }), acks), async (root) => {
      const r = await run(root, world());
      expect(r.code).toBe(0);
      expect(r.out).toContain("Flagged: 2 of 3 measured limits.");
      expect(r.out).toContain("Acknowledged, so not failing this run: 2.");
      expect(r.out).toContain("| 87.7% used; 2.5 days to the cap (acknowledged) |");
      expect(r.out).not.toContain("## Flagged\n");
      expect(r.out).toContain("## Flagged and acknowledged");
      expect(r.out).toContain("- **Tarball entries**: 10.0 days to the cap. Acknowledged up to 60% used and through 2027-01-12: The gate will read less. What stops: The gate refuses every pull request.");
      expect(r.out).not.toContain("::error");
      expect(r.out.split("\n").filter((line) => line.startsWith("::warning title=Limit (acknowledged)%3A "))).toHaveLength(2);
    });
  });

  it("exits 1 when one flagged limit is not acknowledged, or its acknowledgement has lapsed", async () => {
    const base = files({ headers: 20, siteMiB: 2048, memoryG: 48 });
    const site = { up_to_percent: 90, until: "2027-01-12", reason: "Fewer pages." };
    const entries = { up_to_percent: 60, until: "2027-01-12", reason: "The gate will read less." };
    for (const [acks, says] of [
      [{ "site-archive": site }, "- **Tarball entries**: 10.0 days to the cap. What stops"],
      [{ "site-archive": { ...site, up_to_percent: 87 }, "tarball-entries": entries }, "- **Site archive**: 87.7% used; 2.5 days to the cap; the acknowledgement covered use up to 87%."],
      [{ "site-archive": { ...site, until: "2026-12-27" }, "tarball-entries": entries }, "- **Site archive**: 87.7% used; 2.5 days to the cap; the acknowledgement ended on 2026-12-27."],
    ] as const) {
      await inRoot(withAck(base, acks), async (root) => {
        const r = await run(root, world());
        expect(r.code).toBe(1);
        expect(r.out.slice(r.out.indexOf("## Flagged\n"), r.out.indexOf("## Flagged and acknowledged"))).toContain(says);
        expect(r.out.split("\n").filter((line) => line.startsWith("::error "))).toHaveLength(1);
        expect(r.out.split("\n").filter((line) => line.startsWith("::warning "))).toHaveLength(1);
      });
    }
  });

  it("exits 1 when an acknowledged limit could not be measured", async () => {
    const acks = { "site-archive": { up_to_percent: 90, until: "2027-01-12", reason: "Fewer pages." } };
    await inRoot(withAck(files({ headers: 100, siteMiB: 2048, memoryG: 48 }), acks), async (root) => {
      const w = world();
      for (const r of w.runs) delete r.log;
      const r = await run(root, w);
      expect(r.code).toBe(1);
      expect(r.out).toContain("## Could not be measured today");
      expect(r.out).not.toContain("## Flagged and acknowledged");
    });
  });

  it("sends the token to api.github.com only, and asks GitHub and the Task API for nothing but GETs it needs", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const r = await run(root, world());
      for (const s of r.seen) expect(s.auth, s.url).toBe(new URL(s.url).origin === "https://api.github.com" ? "Bearer test-token" : undefined);
      // The two downloads that redirect to another host are followed by hand.
      for (const s of r.seen.filter((x) => /\/tarball\/|\/logs$/.test(x.url))) expect(s.redirect, s.url).toBe("manual");
      expect(r.seen.filter((s) => s.url.startsWith(SITE)).map((s) => s.url)).toEqual([`${SITE}/api/v1/status/live`]);
      expect(r.seen.filter((s) => s.url.startsWith("https://codeload.example/"))).toHaveLength(2);
      expect(r.out + r.err).not.toContain("test-token");
      // The older site build is asked for by date. Run 300 failed before its limit check: its jobs are listed, its log
      // is not opened, and run 200 is read. Run 400 was cancelled: nothing is asked about it.
      expect(r.seen.some((s) => s.url.includes("/actions/runs/300/jobs"))).toBe(true);
      expect(r.seen.filter((s) => s.url.endsWith("/logs")).map((s) => s.url.replace(/^.*\/jobs\//, ""))).toEqual(["501/logs", "201/logs"]);
      expect(r.err).toContain("reading the build log of site run 200");
      expect(r.seen.some((s) => s.url.includes("/actions/runs/400/"))).toBe(false);
    });
  });

  it("exits 1 and says so when something could not be measured, and still prints the rest", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      w.live = 503;
      delete w.tarballs[OLDER.sha];
      for (const r of w.runs) delete r.log;
      const r = await run(root, w);
      expect(r.code).toBe(1);
      expect(r.out).toContain("Flagged: 0 of 3 measured limits.");
      expect(r.out).toContain("## Could not be measured today");
      expect(r.out).toContain('- site: none of the newest 4 completed site runs has a "site.tgz limits check:" line in its log');
      expect(r.out).toMatch(/- tarball: the earlier measurement failed, so there is no growth figure: tarball of bbbbbbbbbb: HTTP 404/);
      expect(r.out).toMatch(/- api: GET https:\/\/status\.example\/api\/v1\/status\/live: HTTP 503/);
      // The newest tarball was still measured.
      expect(r.out).toContain("| Tarball entries | 100 | 10 | 10.0% | n/a | n/a | `src/caps.ts:2` |  |");
      expect(r.out).toContain("| Site archive | 8,192.0 MiB | not measured | n/a | n/a | n/a | `src/caps.ts:3` |  |");
      expect(r.out.split("\n").filter((line) => line.startsWith("::error title=Limits register%3A not measured::"))).toHaveLength(3);
    });
  });

  it("takes the older tarball from a past tip of main, not from the newest commit by date", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      // The trap: asked for commits up to the three-day mark, GitHub answers with a pull request commit.
      const trap = await standIn(w).fetch(`https://api.github.com/repos/o/r/commits?sha=main&per_page=1&until=2026-12-25T21:00:00Z`);
      expect(await trap.json()).toMatchObject([{ sha: PR.sha, parents: [{}] }]);
      const r = await run(root, w);
      // One question finds the older tip: the newest push run of ci.yml on main from before the mark.
      expect(r.seen.filter((s) => s.url.includes(`/actions/workflows/${PUSH_WORKFLOW}/runs`)).map((s) => s.url)).toEqual([
        "https://api.github.com/repos/o/r/actions/workflows/ci.yml/runs?branch=main&event=push&per_page=1&created=%3C%3D2026-12-25T21%3A00%3A00Z",
      ]);
      expect(r.seen.some((s) => s.url.includes("until="))).toBe(false);
      expect(r.seen.filter((s) => s.url.startsWith("https://codeload.example/")).map((s) => s.url.slice(-40)).sort()).toEqual([HEAD.sha, OLDER.sha]);
      expect(r.out).toContain("Tarball of main at bbbbbbbbbb (2026-12-25T20:59:00Z): ");
      expect(r.out).not.toContain("cccccccccc");
      // 10 headers now, 7 at the older tip: one a day. The pull request commit's tree has 4, which would read two a day.
      expect(r.out).toContain("| Tarball entries | 100 | 10 | 10.0% | +1 | 90.0 (2027-03-28) | `src/caps.ts:2` |  |");
    });
  });

  it("gives no growth figure, and no error, when main has no push that old", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      w.pushes = w.pushes.slice(0, 1);
      const r = await run(root, w);
      expect(r.code).toBe(0);
      expect(r.out).toContain("| Tarball entries | 100 | 10 | 10.0% | n/a | n/a | `src/caps.ts:2` |  |");
      expect(r.out).toContain("No push to main is 3 days older than its tip, so the tarball has no growth figure.");
      expect(r.seen.filter((s) => s.url.startsWith("https://codeload.example/"))).toHaveLength(1);
    });
  });

  it("passes over site builds that failed before the limit check without opening their logs, however many there are", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      // Five builds in a row failed in their build step before the three-day mark, as eight did on 2026-12-25 and 26.
      // One more reached the limit check, but GitHub no longer has its log.
      const failed = [350, 340, 330, 320, 310].map((id, i) => ({ id, conclusion: "failure", created_at: `2026-12-25T${BEFORE_MARK[i]}:00Z`, updated_at: `2026-12-25T${BEFORE_MARK[i]}:59Z` }));
      const gone = { id: 250, conclusion: "success", created_at: "2026-12-25T17:10:00Z", updated_at: "2026-12-25T17:29:00Z", step: "success", logStatus: 404 };
      w.runs = [w.runs[0]!, ...failed, gone, w.runs[3]!];
      const r = await run(root, w);
      expect(r.code).toBe(0);
      expect(r.out).not.toContain("Could not be measured today");
      expect(r.out).toContain("Build log of site run 200 (2026-12-25T16:41:18Z; the run ended in success)");
      expect(r.out).toContain("| Site archive | 8,192.0 MiB | 1,795.8 MiB | 21.9% | +101.1 MiB |");
      expect(r.seen.filter((s) => s.url.endsWith("/logs")).map((s) => s.url.replace(/^.*\/jobs\//, ""))).toEqual(["501/logs", "251/logs", "201/logs"]);
    });
  });

  it("says so, and exits 1, when older site builds exist and none has the limits line", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      // Run 300 failed before its limit check. The five builds before it ran the check, and no log has the line.
      const noLine = [350, 340, 330, 320, 310].map((id, i) => ({ id, conclusion: "success", created_at: `2026-12-25T${BEFORE_MARK[i]}:00Z`, updated_at: `2026-12-25T${BEFORE_MARK[i]}:59Z`, step: "success" }));
      w.runs = [w.runs[0]!, w.runs[1]!, w.runs[2]!, ...noLine];
      const r = await run(root, w);
      expect(r.code).toBe(1);
      expect(r.out).toContain("Flagged: 0 of 3 measured limits.");
      // The newest size is still in the table, without a growth figure.
      expect(r.out).toContain("| Site archive | 8,192.0 MiB | 1,795.8 MiB | 21.9% | n/a | n/a | `src/caps.ts:3` |  |");
      expect(r.out).toContain("## Could not be measured today");
      // Four logs were read and the search stopped, so the message names the four logs, not all six runs.
      expect(r.out).toContain(
        '- site: none of the 4 build logs read (the most one search reads), among the 6 completed site runs from 3 days before the newest figure or earlier, has a "site.tgz limits check:" line in its log, so there is no growth figure',
      );
      expect(r.out).toContain("::error title=Limits register%3A not measured::site: none of the 4 build logs read");
      // Logs are about 8 MB each: one search opens no more than SITE_LOG_TRIES of them.
      expect(r.seen.filter((s) => s.url.endsWith("/logs")).map((s) => s.url.replace(/^.*\/jobs\//, ""))).toEqual(["501/logs", "351/logs", "341/logs", "331/logs", "321/logs"]);
      expect(SITE_LOG_TRIES).toBe(4);
    });
  });

  it("names only the logs it read when the newest search stops at the cap", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      // Five newest builds ran the limit check and no log has the line: four are read, the fifth is not.
      const at = ["23:50", "23:20", "22:50", "22:20", "21:50"];
      const noLine = [950, 940, 930, 920, 910].map((id, i) => ({ id, conclusion: "success", created_at: `2026-12-28T${at[i]}:00Z`, updated_at: `2026-12-28T${at[i]}:29Z`, step: "success" }));
      w.runs = [...noLine, ...w.runs];
      const r = await run(root, w);
      expect(r.code).toBe(1);
      expect(r.out).toContain('- site: none of the 4 build logs read (the most one search reads), among the newest 9 completed site runs, has a "site.tgz limits check:" line in its log');
      expect(r.seen.filter((s) => s.url.endsWith("/logs"))).toHaveLength(SITE_LOG_TRIES);
    });
  });

  it("gives no growth figure, and no error, when no site run is that old", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      w.runs = w.runs.slice(0, 2);
      const r = await run(root, w);
      expect(r.code).toBe(0);
      expect(r.out).toContain("No site run is 3 days older than the newest figure, so the site archive has no growth figure.");
    });
  });

  it("says how old the site figures are when the newest builds did not reach the limit check", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      const failed = (id: number, created_at: string) => ({ id, conclusion: "failure", created_at, updated_at: created_at });
      // Two builds after the newest one with the line failed in their build step, four and eight hours later.
      w.runs = [failed(700, "2026-12-29T04:23:30Z"), failed(600, "2026-12-29T00:23:30Z"), ...w.runs];
      const fresh = await run(root, w);
      expect(fresh.code).toBe(0);
      expect(fresh.out).toContain("- The newest 2 site builds left no limits figure (cancelled, or ended before the limit check), so the site archive figures are from 2026-12-28T20:41:18Z.");
      // More than a day of that: the figures are still printed, and the run says it could not measure the site today.
      w.runs = [failed(800, "2026-12-30T04:23:30Z"), ...w.runs];
      const stale = await run(root, w);
      expect(stale.code).toBe(1);
      expect(stale.out).toContain("| Site archive | 8,192.0 MiB | 1,795.8 MiB | 21.9% | +101.1 MiB |");
      expect(stale.out).toContain("- site: the newest 3 site builds left no limits figure (cancelled, or ended before the limit check), so the site archive figures are from 2026-12-28T20:41:18Z, 1.3 days before the newest build");
    });
  });

  it("counts cancelled builds when it says how old the site figures are, and asks nothing about them", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      const cancelled = (id: number, created_at: string) => ({ id, conclusion: "cancelled", created_at, updated_at: created_at });
      // A build cut by timeout-minutes ends as cancelled. One of them, four hours after the newest figure: a note.
      w.runs = [cancelled(600, "2026-12-29T00:26:30Z"), ...w.runs];
      const fresh = await run(root, w);
      expect(fresh.code).toBe(0);
      expect(fresh.out).toContain("- The newest site build left no limits figure (cancelled, or ended before the limit check), so the site archive figures are from 2026-12-28T20:41:18Z.");
      expect(fresh.seen.some((s) => s.url.includes("/actions/runs/600/"))).toBe(false);
      // Twelve over the next two days: the run fails and names the site, and still asks nothing about them.
      const later = Array.from({ length: 12 }, (_, i) => cancelled(700 + i, new Date(Date.parse("2026-12-30T20:26:30Z") - i * 4 * 3_600_000).toISOString().replace(/\.000Z$/, "Z")));
      w.runs = [...later, ...w.runs];
      const stale = await run(root, w);
      expect(stale.code).toBe(1);
      expect(stale.out).toContain("- site: the newest 13 site builds left no limits figure (cancelled, or ended before the limit check), so the site archive figures are from 2026-12-28T20:41:18Z, 2.0 days before the newest build");
      expect(stale.seen.some((s) => /\/actions\/runs\/(6|7)\d\d\//.test(s.url))).toBe(false);
    });
  });

  it("does not count a skipped run as a build", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      // A scheduled run whose job was skipped two days after the newest figure built nothing: no note, no failure.
      w.runs = [{ id: 900, conclusion: "skipped", created_at: "2026-12-30T20:26:30Z", updated_at: "2026-12-30T20:26:31Z" }, ...w.runs];
      const r = await run(root, w);
      expect(r.code).toBe(0);
      expect(r.out).not.toContain("left no limits figure");
      expect(r.seen.some((s) => s.url.includes("/actions/runs/900/"))).toBe(false);
    });
  });

  it("prints nothing from the live status as it came: times are rewritten, names must be one word", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const w = world();
      const body = live(12_847);
      body.service.started_at = "2026-12-28T13:12:36.065Z\n::error::injected";
      body.service.content_sync = { age_seconds: "58\n::warning::injected", last_outcome: "imported\n::error::injected [link](https://evil.example)" };
      body.service.memory_detail.at = "2026-12-28T21:00:04.000Z](https://evil.example)";
      body.service.memory_detail.cgroup = { peak_mb: "32019\n::error::injected", max_mb: 49_152, events: { oom_kill: "0\n::error::injected" } };
      w.live = body;
      const r = await run(root, w);
      expect(r.code).toBe(0);
      expect(r.out).not.toMatch(/injected|evil|::error|::warning/);
      // The sample's own time is not a time, so the reply's time is used.
      expect(r.out).toContain("- Task API at 2026-12-28T21:00:05Z: the process peaked at 12,847.0 MiB since it started (start time not reported). Its cgroup, page cache included, peaked at an unreported figure; kernel kills counted by the cgroup: not reported. One sample: no growth figure.");
      expect(r.out).toContain('- Content sync, for context: its last attempt was ? s before that sample and ended in "not reported".');
    });
  });

  it("says what is missing when the build logs cannot be read without a token", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const { fetch } = standIn(world());
      const refusing: Fetch = async (url, init) => (/\/actions\/jobs\/\d+\/logs$/.test(url) ? new Response("{}", { status: 403 }) : fetch(url, init));
      const out: string[] = [];
      const code = await main(["--repo", "o/r", "--site", SITE], {}, { root, fetch: refusing, pause: async () => {}, out: (t) => out.push(t), err: () => {} });
      expect(code).toBe(1);
      expect(out.join("")).toContain("- site: log of site run 500: HTTP 403 (reading build logs needs a GitHub token with Actions read access)");
    });
  });

  it("says GitHub's rate limit, not the token, when a 403 says the limit is spent", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const { fetch } = standIn(world());
      const limited: Fetch = async (url, init) =>
        /\/actions\/jobs\/\d+\/logs$/.test(url) ? new Response("{}", { status: 403, headers: { "x-ratelimit-remaining": "0" } }) : fetch(url, init);
      const out: string[] = [];
      const code = await main(["--repo", "o/r", "--site", SITE], {}, { root, fetch: limited, pause: async () => {}, out: (t) => out.push(t), err: () => {} });
      expect(code).toBe(1);
      expect(out.join("")).toContain("- site: log of site run 500: HTTP 403 (GitHub's rate limit)");
      expect(out.join("")).not.toContain("Actions read access");
    });
  });

  it("stops asking when the run's time budget is spent, and still prints the table", async () => {
    await inRoot(files({ headers: 100, siteMiB: 8192, memoryG: 48 }), async (root) => {
      const hanging: Fetch = (_url, init) => new Promise((_resolve, reject) => init?.signal?.addEventListener("abort", () => reject(new Error("aborted"))));
      const out: string[] = [];
      const code = await main(["--repo", "o/r", "--site", SITE], {}, { root, fetch: hanging, budgetMs: 20, pause: async () => {}, out: (t) => out.push(t), err: () => {} });
      expect(code).toBe(1);
      const text = out.join("");
      expect(text).toContain("Flagged: 0 of 3 measured limits.");
      for (const source of ["site", "tarball", "api"]) expect(text).toMatch(new RegExp(`- ${source}: .*the run's time budget was spent`));
    });
  });

  it("exits 2, before any request, when the register no longer matches the code", async () => {
    const f = files({ headers: 100, siteMiB: 8192, memoryG: 48 });
    f["src/caps.ts"] = f["src/caps.ts"]!.replace("maxEntries: 100,", "maxEntries: 150,");
    await inRoot(f, async (root) => {
      for (const argv of [["--list"], ["--repo", "o/r", "--site", SITE]]) {
        const r = await run(root, world(), {}, argv);
        expect(r.code, argv.join(" ")).toBe(2);
        expect(r.err).toContain('src/caps.ts: "maxEntries: 100," is on 0 lines, expected exactly one.');
        expect(r.out).toContain("::error title=Limits register does not match the code::");
        expect(r.seen).toEqual([]);
      }
    });
  });

  it("lists the real register with the current file and line of every cap, without any request", async () => {
    const out: string[] = [];
    const never: Fetch = async () => {
      throw new Error("--list must not use the network");
    };
    expect(await main(["--list"], {}, { fetch: never, out: (t) => out.push(t), err: () => {} })).toBe(0);
    const lines = out.join("").trimEnd().split("\n");
    expect(lines).toHaveLength(loadRegister().limits.length);
    for (const line of lines) expect(line).toMatch(/^[a-z0-9-]+\t[\d,.]+( MiB| GiB| s)?\t[A-Za-z0-9_./-]+:\d+(, [A-Za-z0-9_./-]+:\d+)*$/);
    expect(lines.find((line) => line.startsWith("content-sync-download-time\t"))).toMatch(/^content-sync-download-time\t120\.0 s\trust-api\/src\/server\.rs:\d+, rust-api\/src\/contentsync\.rs:\d+$/);
  });

  it("refuses arguments it does not know", async () => {
    const quiet = { out: () => {}, err: () => {} };
    expect(await main(["--apply"], {}, quiet)).toBe(2);
    expect(await main(["--repo"], {}, quiet)).toBe(2);
    expect(await main(["--repo", "not a repo"], {}, quiet)).toBe(2);
    expect(await main(["--site", "http://plain.example"], {}, quiet)).toBe(2);
    expect(await main(["--site", "https://status.example/path"], {}, quiet)).toBe(2);
    expect(await main(["--help"], {}, quiet)).toBe(0);
  });
});

describe("limits workflow", () => {
  type Step = { uses?: string; run?: string; with?: Record<string, unknown>; env?: Record<string, string> };
  const wf = parse(readFileSync(join(ROOT, ".github", "workflows", "limits.yml"), "utf8")) as {
    on: Record<string, unknown>;
    permissions: unknown;
    jobs: Record<string, { if?: string; "runs-on"?: string; "timeout-minutes"?: number; permissions?: unknown; env?: unknown; steps: Step[] }>;
  };

  it("runs once a day and by hand, never as a check on a pull request, a merge group or a push", () => {
    expect(Object.keys(wf.on).sort()).toEqual(["schedule", "workflow_dispatch"]);
    expect(wf.on.schedule).toEqual([{ cron: "47 5 * * *" }]);
    expect(Object.keys(wf.jobs)).toEqual(["report"]);
    expect(wf.jobs.report!.if).toBe("github.repository == 'shrincsnet/shrincs.review' && github.ref == 'refs/heads/main'");
  });

  it("runs on the free runner with read-only permissions and no credential but its own token", () => {
    const job = wf.jobs.report!;
    expect(job["runs-on"]).toBe("ubuntu-24.04");
    expect(wf.permissions).toEqual({ contents: "read" });
    expect(job.permissions).toEqual({ contents: "read", actions: "read" });
    expect(job.env).toBeUndefined();
    const withEnv = job.steps.filter((s) => s.env !== undefined);
    expect(withEnv.map((s) => s.env)).toEqual([{ GITHUB_TOKEN: "${{ github.token }}" }]);
    expect(withEnv[0]!.run).toBe('bun scripts/ops/limits-report.ts --repo "$GITHUB_REPOSITORY"');
    // The script ends its own requests before the job's limit, so a slow day still prints a table.
    expect(RUN_BUDGET_MS).toBeLessThan(job["timeout-minutes"]! * 60_000);
  });

  it("reads what site.yml and ci.yml provide: the build job and its limit-check step, and a run for every push to main", () => {
    type Workflow = { on: { push?: { branches?: string[]; paths?: unknown; "paths-ignore"?: unknown } }; jobs: Record<string, { name?: string; strategy?: unknown; steps: (Step & { name?: string })[] }> };
    const read = (file: string) => parse(readFileSync(join(ROOT, ".github", "workflows", file), "utf8")) as Workflow;
    // GitHub lists a job under its key only while it has no `name:` and no matrix; the report finds the job by that name.
    const build = read(SITE_WORKFLOW).jobs[SITE_BUILD_JOB]!;
    expect(build.name).toBeUndefined();
    expect(build.strategy).toBeUndefined();
    // The step that prints the limits line. The report opens a build's log only when this step ran.
    const check = build.steps.filter((s) => s.name === SITE_CHECK_STEP);
    expect(check).toHaveLength(1);
    expect(check[0]!.run).toContain("scripts/ops/check-site-archive-limits.ts");
    // The older tarball is the head of a push run of ci.yml: it must run on every push to main, whatever the paths.
    const push = read(PUSH_WORKFLOW).on.push!;
    expect(push.branches).toContain("main");
    expect(push.paths).toBeUndefined();
    expect(push["paths-ignore"]).toBeUndefined();
  });

  it("checks out the script, the register and every file the register names, and needs no install", () => {
    const checkout = wf.jobs.report!.steps[0]!;
    expect(checkout.uses).toMatch(/^actions\/checkout@/);
    expect(checkout.with).toMatchObject({ "persist-credentials": false, "fetch-depth": 1, filter: "blob:none", "sparse-checkout-cone-mode": false });
    const sparse = String(checkout.with!["sparse-checkout"]).trim().split("\n");
    const named = loadRegister().limits.flatMap((l) => l.defined.map((d) => d.file));
    expect([...sparse].sort()).toEqual([...new Set(["scripts/ops/limits-report.ts", REGISTER_FILE, ...named])].map((f) => `/${f}`).sort());
    // Nothing is installed in the job: the script may import Node built-ins only.
    const source = readFileSync(join(ROOT, "scripts", "ops", "limits-report.ts"), "utf8");
    const imports = [...source.matchAll(/^import .* from "([^"]+)";$/gm)].map((m) => m[1]!);
    expect(imports.length).toBeGreaterThan(0);
    for (const from of imports) expect(from).toMatch(/^node:/);
    expect(source).not.toMatch(/\bimport\(|\brequire\(/);
    expect(wf.jobs.report!.steps.map((s) => s.run ?? "").join("\n")).not.toMatch(/bun install|npm /);
  });
});
