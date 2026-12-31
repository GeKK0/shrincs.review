// Regression tests for Wave 2 track `data` (WP-data_pins-1):
// Issues #141218, #146628, #168217, #169400, #170456, #172077, #172323, #175404,
// #176007, #178917, #178985, #182680, #186189, #186284, #186762, #186763, #192417.
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { parseFrontMatter } from "../src/frontmatter.ts";
import type { PinFrontMatter, PinRef, RecordFile } from "../src/model.ts";
import { buildPinMap, checkNodePinCitations } from "../src/pins.ts";
import { validateRecord } from "../src/schema.ts";
import { ROOT } from "./fixtures.ts";

const HAS_LIVE_TASKS = existsSync(join(ROOT, "tasks/TASK-072145.md"));

function readDoc(rel: string) {
  const raw = readFileSync(join(ROOT, rel), "utf8");
  const parsed = parseFrontMatter(raw, rel);
  return { raw, data: parsed.data as Record<string, unknown>, body: parsed.body };
}

function loadPins(rels: string[]) {
  const pins = rels.map((rel) => readDoc(rel).data as unknown as PinFrontMatter);
  return buildPinMap(pins);
}

const PIN_MAP = loadPins([
  "baseline/R4/PIN-R4-anthropic-000002.md",
  "baseline/R4/PIN-R4-anthropic-000011.md",
  "baseline/R4/PIN-R4-bip.md",
  "baseline/R4/PIN-R4-net-node.md",
  "baseline/R4/PIN-R4-net-wallet.md",
]);

const checkPins = (rel: string, baseline: string, refs: PinRef[]) =>
  checkNodePinCitations(rel, baseline, refs, PIN_MAP).map((i) => `${i.level}:${i.rule}`);

const ALL_EDITED_TASKS = [
  "TASK-072145",
  "TASK-116347",
  "TASK-116697",
  "TASK-127976",
  "TASK-128096",
  "TASK-128392",
  "TASK-128478",
  "TASK-128480",
  "TASK-129266",
  "TASK-129327",
  "TASK-129509",
  "TASK-129949",
  "TASK-130817",
  "TASK-130886",
  "TASK-130915",
  "TASK-130995",
  "TASK-131195",
  "TASK-131347",
  "TASK-131365",
  "TASK-131417",
  "TASK-131574",
  "TASK-131957",
  "TASK-132223",
  "TASK-132632",
  "TASK-132701",
  "TASK-132791",
  "TASK-136101",
  "TASK-137886",
  "TASK-138420",
  "TASK-138851",
  "TASK-140178",
  "TASK-140654",
  "TASK-141216",
  "TASK-142775",
  "TASK-143492",
  "TASK-145412",
  "TASK-147049",
  "TASK-147383",
  "TASK-147573",
  "TASK-147650",
] as const;

describe.skipIf(!HAS_LIVE_TASKS)("data-pins active tasks cleanout regressions", () => {
  it("every edited task passes schema validation and checkNodePinCitations with zero errors", () => {
    for (const tid of ALL_EDITED_TASKS) {
      const rel = `tasks/${tid}.md`;
      const { data, body } = readDoc(rel);
      const rec: RecordFile<unknown> = { path: rel, data, body };
      const schemaErrors = validateRecord("task", rec).filter((i) => i.level === "error");
      expect(schemaErrors, `${tid} schema errors`).toEqual([]);
      expect(checkPins(rel, String(data.baseline), data.pins as PinRef[]), `${tid} pin citations`).toEqual([]);
    }
  });

  it("#175404: TASK-132632 replaces i-devices.md with appendices/i-signing-devices.md and separates pin entries", () => {
    const { raw, data } = readDoc("tasks/TASK-132632.md");
    expect(raw).not.toContain("i-devices.md");
    const pins = data.pins as PinRef[];
    expect(pins).toHaveLength(2);
    expect(pins.some((p) => p.path === "notes/000011-bitcoin-upgrade/appendices/g-many-keys.md")).toBe(true);
    expect(
      pins.some(
        (p) =>
          p.pin === "PIN-R4-anthropic-000011" &&
          p.path === "notes/000011-bitcoin-upgrade/appendices/i-signing-devices.md" &&
          p.blob === "ec90eb17c43ca425af43f428952ae9d6f158b3d3",
      ),
    ).toBe(true);
  });

  it("#172077: TASK-132223 and TASK-131417 align pin symbols and paths", () => {
    const t1 = readDoc("tasks/TASK-132223.md");
    expect(t1.raw).not.toContain("wots_tw_sign");

    const t2 = readDoc("tasks/TASK-131417.md");
    expect(t2.raw).not.toContain("shrincs.py:441");
    const pins = t2.data.pins as PinRef[];
    expect(pins.find((p) => p.path === "notes/000011-bitcoin-upgrade/appendices/f-sharing.md")?.symbol).not.toContain(
      "verify.c",
    );
    expect(
      pins.some(
        (p) =>
          p.pin === "PIN-R4-anthropic-000011" &&
          p.path === "notes/000011-bitcoin-upgrade/scripts/vectors/verify.c" &&
          p.blob === "2cefe2bae36404c7325a05a7b1f0e674747076f7",
      ),
    ).toBe(true);
    expect(
      pins.some(
        (p) =>
          p.pin === "PIN-R4-anthropic-000011" &&
          p.path === "notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py" &&
          p.blob === "979a5807f761dd9f2a8a77135ea5654f4228214f",
      ),
    ).toBe(true);
  });

  it("#169400: TASK-131957 pins SOUNDNESS.md and attributes Assumption A3 to SOUNDNESS.md", () => {
    const { data, body } = readDoc("tasks/TASK-131957.md");
    const pins = data.pins as PinRef[];
    expect(
      pins.some(
        (p) =>
          p.pin === "PIN-R4-anthropic-000011" &&
          p.path === "notes/000011-bitcoin-upgrade/SOUNDNESS.md" &&
          p.blob === "60871da30204dc67b833796c51d3edaa14077cb8",
      ),
    ).toBe(true);
    expect(body).toContain("Assumption A3 in `SOUNDNESS.md`");
    expect(body).not.toContain("Under Assumption A3 in appendices/g-many-keys.md");
  });

  it("#168217: TASK-136101 separates 07-rules.md, 06-validation.md, and PIN-R4-net-node doc/p2mr-pqc.md", () => {
    const { raw, data } = readDoc("tasks/TASK-136101.md");
    expect(raw).not.toContain("doc/p2mr-pqc.md#multi-mr-bounds");
    const pins = data.pins as PinRef[];
    expect(pins.some((p) => p.pin === "PIN-R4-anthropic-000011" && p.path === "notes/000011-bitcoin-upgrade/07-rules.md")).toBe(true);
    expect(
      pins.some(
        (p) =>
          p.pin === "PIN-R4-anthropic-000011" &&
          p.path === "notes/000011-bitcoin-upgrade/06-validation.md" &&
          p.blob === "84bf9adc58348a58b8354599c6f5dd7725d82760",
      ),
    ).toBe(true);
    expect(
      pins.some(
        (p) =>
          p.pin === "PIN-R4-net-node" &&
          p.path === "doc/p2mr-pqc.md" &&
          p.blob === "3b020bd70810c933a4b8315e2915e1bd0ffa10ea",
      ),
    ).toBe(true);
  });

  it("#192417: TASK-130886 replaces nonexistent 13-devices.md with 13-signing-devices.md and appendices/i-signing-devices.md", () => {
    const { raw, data } = readDoc("tasks/TASK-130886.md");
    expect(raw).not.toContain("13-devices.md");
    expect(String(data.title)).toContain("13-signing-devices.md");
    expect(String(data.summary)).toContain("13-signing-devices.md");
    const pins = data.pins as PinRef[];
    expect(pins.some((p) => p.path === "notes/000011-bitcoin-upgrade/13-signing-devices.md")).toBe(true);
    expect(pins.some((p) => p.path === "notes/000011-bitcoin-upgrade/appendices/i-signing-devices.md")).toBe(true);
  });

  it("#186284: TASK-131365 and siblings replace 10-shared.md / 10-sharing.md / 10-shared-sigs.md with 10-shared-signatures.md", () => {
    for (const tid of ["TASK-131365", "TASK-128478", "TASK-128392", "TASK-131347", "TASK-131574"]) {
      const { raw, data } = readDoc(`tasks/${tid}.md`);
      expect(raw, `${tid} must not cite 10-shared.md`).not.toContain("10-shared.md");
      expect(raw, `${tid} must not cite 10-sharing.md`).not.toContain("10-sharing.md");
      expect(raw, `${tid} must not cite 10-shared-sigs.md`).not.toContain("10-shared-sigs.md");
      const pins = data.pins as PinRef[];
      expect(
        pins.some(
          (p) =>
            p.pin === "PIN-R4-anthropic-000011" &&
            p.path === "notes/000011-bitcoin-upgrade/10-shared-signatures.md" &&
            p.blob === "18f5baff06b608dc013043b35937dfa305ef9565",
        ),
        `${tid} must pin 10-shared-signatures.md`,
      ).toBe(true);
    }
  });

  it("#186189: TASK-130995, TASK-130915, and TASK-131195 remove Rust symbols from 07-rules.md and bind PIN-R4-net-wallet", () => {
    for (const tid of ["TASK-130995", "TASK-130915", "TASK-131195"]) {
      const { data } = readDoc(`tasks/${tid}.md`);
      const pins = data.pins as PinRef[];
      const rulesPin = pins.find((p) => p.path === "notes/000011-bitcoin-upgrade/07-rules.md");
      expect(rulesPin?.symbol).not.toContain("crates/p521:");
      expect(
        pins.some(
          (p) =>
            p.pin === "PIN-R4-net-wallet" &&
            p.path === "crates/p521/src/lib.rs" &&
            p.blob === "0e7cdea5cb02f43d247fb92470c5d188d0f1167b",
        ),
        `${tid} must pin PIN-R4-net-wallet crates/p521/src/lib.rs`,
      ).toBe(true);
    }
  });

  it("#172323: TASK-137886 pins README.md alongside writeup/01-problem.md", () => {
    const { data, body } = readDoc("tasks/TASK-137886.md");
    const pins = data.pins as PinRef[];
    expect(
      pins.some(
        (p) =>
          p.pin === "PIN-R4-anthropic-000002" &&
          p.path === "notes/000002-fast-p521-p384/README.md" &&
          p.blob === "4134e45debe35bd883b25b2f44f250c2e1220836",
      ),
    ).toBe(true);
    expect(body).toContain("notes/000002-fast-p521-p384/README.md");
  });

  it("#182680: TASK-145412 aligns Research axis / Slice labels with canonical s-range validation", () => {
    const { raw, data } = readDoc("tasks/TASK-145412.md");
    expect(raw).not.toContain("A02-W4-29-schnorr-98b-squeeze-vs-sha512");
    expect(String(data.summary)).toContain("A02-W4-schnorr-canonical-s-range");
    const pins = data.pins as PinRef[];
    expect(pins.some((p) => p.path === "notes/000002-fast-p521-p384/examples/schnorr/order.h")).toBe(true);
    expect(pins.some((p) => p.path === "notes/000002-fast-p521-p384/examples/schnorr/schnorr.h")).toBe(true);
  });

  it("#141218: TASK-072145 lists required computer-algebra tooling instead of none", () => {
    const { data } = readDoc("tasks/TASK-072145.md");
    expect(data.tools_needed).toEqual(["pari-gp", "sagemath"]);
  });

  it("#170456, #146628, #186762, #186763, #178985, #178917, #176007: refuted, superseded, and duplicate tasks are retired", () => {
    const retiredTasks = [
      // #170456
      "TASK-129266",
      "TASK-129327",
      "TASK-132701",
      "TASK-132791",
      "TASK-128096",
      // #146628
      "TASK-116697",
      // #186763 & #186762
      "TASK-147383",
      "TASK-147573",
      "TASK-147650",
      "TASK-142775",
      "TASK-147049",
      "TASK-143492",
      // #178985
      "TASK-129509",
      "TASK-127976",
      "TASK-129949",
      "TASK-128480",
      "TASK-130817",
      // #178917
      "TASK-116347",
      // #176007 redundant mis-sliced duplicates
      "TASK-138420",
      "TASK-138851",
      "TASK-140178",
      "TASK-140654",
    ];
    for (const tid of retiredTasks) {
      const { data, body } = readDoc(`tasks/${tid}.md`);
      expect(data.retired, `${tid} must be retired`).toBe(true);
      expect(body, `${tid} must record a retirement note`).toContain("**Retired (");
    }

    // Canonical Zen 2/3 FP64 P-384 verification ticket remains open
    const canonical = readDoc("tasks/TASK-141216.md");
    expect(canonical.data.retired).not.toBe(true);
  });
});
