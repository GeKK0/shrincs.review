// Regression tests for Wave 2 track `data` (WP-data_pins-2):
// Issues #127702, #148315, #159726, #170132, #170150, #171557, #172321,
// #172394, #173004, #176318, #178422, #187638, #189352, #199764.
import { readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { parseFrontMatter } from "../src/frontmatter.ts";
import type { PinFrontMatter, PinRef, RecordFile } from "../src/model.ts";
import { buildPinMap, checkNodePinCitations } from "../src/pins.ts";
import { loadPolicy } from "../src/policy.ts";
import { checkFileSizes } from "../src/pr.ts";
import { validateRecord } from "../src/schema.ts";
import { ROOT } from "./fixtures.ts";

function readDoc(rel: string) {
  const raw = readFileSync(join(ROOT, rel), "utf8");
  const parsed = parseFrontMatter(raw, rel);
  return { raw, data: parsed.data as Record<string, unknown>, body: parsed.body };
}

const TARGET_PINS = [
  "baseline/R4/PIN-R4-anthropic-000002.md",
  "baseline/R4/PIN-R4-anthropic-000011.md",
  "baseline/R4/PIN-R4-net-node.md",
  "baseline/R4/PIN-R4-net-wallet.md",
  "baseline/external/PIN-EXT-ext-hashstone-rest.md",
  "baseline/external/PIN-EXT-ext-libsecp521r1.md",
] as const;

const PIN_DOCS = new Map(TARGET_PINS.map((rel) => [rel, readDoc(rel)]));
const PIN_MAP = buildPinMap(
  TARGET_PINS.map((rel) => PIN_DOCS.get(rel)!.data as unknown as PinFrontMatter),
);

const checkPins = (refs: PinRef[]) =>
  checkNodePinCitations("graveyard/GRV-999999.md", "R4", refs, PIN_MAP).map((i) => `${i.level}:${i.rule}`);

describe("data-pins manifest cleanout regressions (WP-data_pins-2)", () => {
  it("all 6 updated baseline pin manifests pass baseline-pin schema validation and REQ-771 file size cap with zero errors", () => {
    const policy = loadPolicy(ROOT);
    const prFiles = TARGET_PINS.map((rel) => ({
      path: rel,
      bytes: statSync(join(ROOT, rel)).size,
      status: "modified" as const,
    }));
    expect(checkFileSizes(prFiles, policy, { platformBrand: true })).toEqual([]);
    for (const rel of TARGET_PINS) {
      const { data, body } = PIN_DOCS.get(rel)!;
      const rec: RecordFile<unknown> = { path: rel, data, body };
      expect(validateRecord("baseline-pin", rec).filter((i) => i.level === "error"), rel).toEqual([]);
    }
  });

  it("#189352, #178422, #172394, #171557, #187638, #172321, #170132, #199764: PIN-R4-anthropic-000002 inventories 2,070 verified blobs plus 5 directory fallbacks at a9d52cd5 within REQ-771", () => {
    const { data, body } = PIN_DOCS.get("baseline/R4/PIN-R4-anthropic-000002.md")!;
    expect(data.commit).toBe("a9d52cd52f439085d5bcb306a8c318cd258878e9");
    expect(data.date_pinned).toBe("2026-12-22");
    const paths = data.paths as Record<string, string>;
    expect(Object.keys(paths)).toHaveLength(2075);
    expect(Object.entries(paths).filter(([k, v]) => !k.endsWith("/") && v !== "unverified")).toHaveLength(2070);
    expect(Object.entries(paths).filter(([k, v]) => k.endsWith("/") && v === "unverified")).toHaveLength(5);
    expect(body).toContain("2,070 verified blobs");

    // Pre-existing verified blobs remain intact
    expect(paths["notes/000002-fast-p521-p384/README.md"]).toBe("4134e45debe35bd883b25b2f44f250c2e1220836");
    expect(paths["notes/000002-fast-p521-p384/writeup/E-results.md"]).toBe("f298deb3a3a1d1858fd9766753645008b4f5b66f");

    const addedRefs: PinRef[] = [
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/asm/abi.h", blob: "1048075cfa7a10cb5c50c0fd8beb06ab8fba4d31" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/go/_asm/arm64/code.go", blob: "92aa7eeaad4035358194392e898a09cc40de5898" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/paired521.go", blob: "3f96f6a570e34133d7d2a584a7432392cff47644" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/times521.go", blob: "990de2dbffb558f4ee57e71d1009387920166bb5" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/times384.go", blob: "9ed7fe5bd5134c9a78913fd5255b5b36e3e23874" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/x86.go", blob: "355f329a4fe3fa854eed5e76e7b5f4b0eb587251" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/svestep.go", blob: "103b32a74b07ee383c09833751ca88741e0a4ebf" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/doubles.go", blob: "aa1e07686f8449167b20acedd4e1685918f50b5d" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/open384.go", blob: "c45977afb0450af22e648f36590d65ecfb4c963a" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/code/small/gen/a64.go", blob: "7df62b3e905327435775b56c409ae03191f577d9" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/FORMAT.md", blob: "c39a172a980907b3e4a2d432859f60621e6f7f72" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/catalogue/public/INTRO.in", blob: "16afabbd67410e81f61904accf8eee4d6c14ea84" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/catalogue/shipped/INTRO.in", blob: "47fafdaed940bc9cc92578a4fa9426f9ad7c1727" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/catalogue/lanes/step-6r3.formula", blob: "124441b14a1434e3220c68df605cd41d5ea91cd8" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/catalogue/common/column-6-three-sums-54.formula", blob: "d61899d5bfe63bdaf223528a6a19e0edca313f69" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/catalogue/doubling/dbl-lagged-4m4s.formula", blob: "1f81246fc8520b082757485199310b0bc3802cf2" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/catalogue/doubling/LOWER-BOUNDS.md", blob: "dad56d0807c9770b413796551d587e28614ac68a" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/writeup/arguments/README.md", blob: "58bcab95cac7076d9cc1d0610b7f26d1360b9581" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/writeup/programs/homogeneous_search.cpp", blob: "4c463daf3caee4ea1457b7e1c9b06e1496ec733d" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/writeup/programs/out/homogeneous_search.txt", blob: "ce476b68bbea52ffb8feb6dba2ef123ab6104a19" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/bench/ablations/results/cascade-lake/chains.csv", blob: "a6339cffa0546bffe6b23dd661c2752b2b6b44c7" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Formulas/LowerBound/Homogeneous.lean", blob: "aebb2b0be283a9b7a1ecc937b99ddb77185f4724" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Formulas/LowerBound/Programs.lean", blob: "f21fa67bc4fc139af0cd02ad40c40ff3e0f89ba8" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Routines/Doubles/Main.lean", blob: "a378dcd771a4fc7f483cd8e9bf560f6b003c33b1" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Routines/README.md", blob: "96e6d6ad4e4d06679036803eecde54d9d63b458d" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Small/Routine/Stated.lean", blob: "b8b13679a6c776c6f65cf98ae8aaf8a922a3c936" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Small/Aeneas/Layouts.lean", blob: "19952a0c73d54cde45e7b786cf249dae365e24d3" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/SmallBase/Math/Layouts.lean", blob: "d55af896f5431b24b8f11844e146a2bfb469ff1e" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Small/End.lean", blob: "be402b95ab307b6435cffbad83e74e07cefd263e" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Models/Link/README.md", blob: "74f0d199f7dacd1b0b4c3893dc9d944d699541d0" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Small/Rust/test/known.txt", blob: "041df88f0f384e19c9a25471f2b6eb951e6469d0" },
      { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Small/Rust/test/results.txt", blob: "827dc5c8893fb30f89075551de6fff3276fa2669" },
    ];
    expect(checkPins(addedRefs)).toEqual([]);
    expect(
      checkPins([
        { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/formulas/FORMAT.md", blob: "0".repeat(40) },
      ]),
    ).toEqual(["error:pin.blob-mismatch"]);
    // Remaining generated Lean/certificate files resolve via directory fallbacks without pin.path-unknown
    expect(
      checkPins([
        { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/proofs/NistP/Small/X86/Example.lean" },
      ]),
    ).toEqual([]);
    expect(
      checkPins([
        { pin: "PIN-R4-anthropic-000002", path: "notes/000002-fast-p521-p384/nonexistent-top-level.md" },
      ]),
    ).toEqual(["error:pin.path-unknown"]);
  });

  it("#170150: PIN-R4-anthropic-000011 includes shared tools/check/* helpers at a9d52cd5", () => {
    const { data, body } = PIN_DOCS.get("baseline/R4/PIN-R4-anthropic-000011.md")!;
    expect(data.commit).toBe("a9d52cd52f439085d5bcb306a8c318cd258878e9");
    expect(data.date_pinned).toBe("2026-12-22");
    const paths = data.paths as Record<string, string>;
    expect(Object.keys(paths)).toHaveLength(329);
    expect(body).toContain("329");
    expect(
      checkPins([
        { pin: "PIN-R4-anthropic-000011", path: "tools/check/lib.sh", blob: "3a2dff61275bf73200fcd8544234bd0830ab8f15" },
        { pin: "PIN-R4-anthropic-000011", path: "tools/check/dynamic.py", blob: "c07968e38a287cb5951d1d3ab41db9f36f905002" },
        { pin: "PIN-R4-anthropic-000011", path: "tools/check/record.py", blob: "fb0551082e885afc32415c9727984641861a05c4" },
        { pin: "PIN-R4-anthropic-000011", path: "tools/check/scripts.py", blob: "3a386bf6ed19deddfabdf44746019187a8655f61" },
        { pin: "PIN-R4-anthropic-000011", path: "tools/check/text.py", blob: "ec92f544e5930a7c021cfbaa47bb8b87cb2f0e01" },
        { pin: "PIN-R4-anthropic-000011", path: "tools/check/usage.py", blob: "781eedf64e1a1d89970f219b61f45918ab9fe71b" },
        { pin: "PIN-R4-anthropic-000011", path: "tools/check/README.md", blob: "ac758a4aaa751537c8311e377e2ed358c3211712" },
      ]),
    ).toEqual([]);
  });

  it("#148315, #173004, #187638: PIN-R4-net-node qualifies 2026-12-09 pre-HashCover snapshot, drops stale PIN-R2-bip refs, and inventories wallet/mempool blobs", () => {
    const { data, body } = PIN_DOCS.get("baseline/R4/PIN-R4-net-node.md")!;
    expect(data.commit).toBe("d8b78453361927175ce9c3c4465bd9294659f26a");
    expect(data.date_pinned).toBe("2026-12-14");
    expect(data.constant_time_claim).toBe(false);

    const paths = data.paths as Record<string, string>;
    expect(Object.keys(paths)).toHaveLength(55);
    expect(paths["doc/p2mr-pqc.md"]).toBe("3b020bd70810c933a4b8315e2915e1bd0ffa10ea");
    expect(paths["src/script/interpreter.cpp"]).toBe("2f3989308d270872db9e1c869b9084d232eb8925");

    expect(String(data.title)).toContain("2026-12-09 pre-HashCover pin-time snapshot");
    expect(String(data.summary)).toContain("2026-12-09 pre-HashCover pin-time snapshot");
    expect(String(data.summary).length).toBeLessThanOrEqual(300);
    expect(String(data.role)).toContain("2026-12-09 pre-HashCover pin-time snapshot");

    expect(body).toContain("2026-12-09 pre-HashCover pin-time snapshot");
    expect(body).toContain("`PIN-R4-bip`");
    expect(body).toContain("`PIN-R4-bip-impl`");
    expect(body).not.toContain("PIN-R2-bip");

    expect(
      checkPins([
        { pin: "PIN-R4-net-node", path: "src/wallet/coinselection.h", blob: "21fe9ff74bc7313690118edce3b672005d911a7e" },
        { pin: "PIN-R4-net-node", path: "src/wallet/coinselection.cpp", blob: "51c50647871e705e389432d186085f571455cc7d" },
        { pin: "PIN-R4-net-node", path: "src/wallet/spend.h", blob: "e64e73179cad568c122b8e556a7c3d792c2bdf6b" },
        { pin: "PIN-R4-net-node", path: "src/wallet/spend.cpp", blob: "cf5be440f73291914b20c5de9303b81c2d0e74f9" },
        { pin: "PIN-R4-net-node", path: "src/wallet/fees.cpp", blob: "87e34e56e335f1c6ac4152707d44ce80f9a6fbcf" },
        { pin: "PIN-R4-net-node", path: "src/wallet/coincontrol.h", blob: "0ed51f161f40b8980beba8c09cd37e11d46571a5" },
        { pin: "PIN-R4-net-node", path: "src/txmempool.cpp", blob: "ed758a3ceb80cd9c883309edce9fe7ed084272c1" },
        { pin: "PIN-R4-net-node", path: "src/txgraph.cpp", blob: "3ca0aaa103ebe122139c439a592ea425a7ac8d85" },
      ]),
    ).toEqual([]);
  });

  it("#187638: PIN-R4-net-wallet inventories .github/workflows/cont_integration.yml at 88a2202a", () => {
    const { data } = PIN_DOCS.get("baseline/R4/PIN-R4-net-wallet.md")!;
    expect(data.commit).toBe("88a2202a87c4cce92db474c5c0c4997ada2d4cab");
    expect(data.date_pinned).toBe("2026-12-14");
    expect(Object.keys(data.paths as Record<string, string>)).toHaveLength(31);
    expect(
      checkPins([
        {
          pin: "PIN-R4-net-wallet",
          path: ".github/workflows/cont_integration.yml",
          blob: "c071aa84bc46edc2a513509a6f1cb3e810b1692e",
        },
      ]),
    ).toEqual([]);
  });

  it("#159726, #176318: PIN-EXT-ext-hashstone-rest inventories test script and key_io blobs at b469e9c9", () => {
    const { data, body } = PIN_DOCS.get("baseline/external/PIN-EXT-ext-hashstone-rest.md")!;
    expect(data.commit).toBe("b469e9c9409301429f46a1fbeda005df702e7ca0");
    expect(Object.keys(data.paths as Record<string, string>)).toHaveLength(96);
    expect(body).toContain("Verified file blobs: 96");
    expect(
      checkPins([
        { pin: "PIN-EXT-ext-hashstone-rest", path: "src/test/util/script.cpp", blob: "1efa19ab0d5cb13f11842713e4f187b260904be7" },
        { pin: "PIN-EXT-ext-hashstone-rest", path: "src/test/key_io_tests.cpp", blob: "2ea9c0b8efe319155784da6a9a225616e4ebe623" },
        { pin: "PIN-EXT-ext-hashstone-rest", path: "src/test/data/key_io_valid.json", blob: "bff7ecff0993b7224301f07c8c624853832b61df" },
      ]),
    ).toEqual([]);
  });

  it("#127702: PIN-EXT-ext-libsecp521r1 inventories p521/tools/gen_testdata.py at 5576d1da", () => {
    const { data, body } = PIN_DOCS.get("baseline/external/PIN-EXT-ext-libsecp521r1.md")!;
    expect(data.commit).toBe("5576d1da62415864b2046e0e208ad63f89d95258");
    expect(Object.keys(data.paths as Record<string, string>)).toHaveLength(87);
    expect(body).toContain("Verified file blobs: 87");
    expect(
      checkPins([
        { pin: "PIN-EXT-ext-libsecp521r1", path: "p521/tools/gen_testdata.py", blob: "f4b915fd3c33fa57bfd6dd1882e7061fb40ee97f" },
      ]),
    ).toEqual([]);
  });
});
