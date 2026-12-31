// ADR 0050 Phase 1b: rust-api serves every /node/<id>/ in production, so the static build renders only a fixed
// sample of node pages (shard 0 only) and reads the stylesheet list of data/ssr-assets.json from one of them.
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { NODE_TYPES } from "../../checker/src/model.ts";
import { SHARD_MERGE_DIRS, SHARD_WORKER_PAGES, extractNodeSsrAssets } from "../../scripts/site/build.ts";
import type { NodeEntry } from "../src/lib/data.ts";
import { sampleNodeEntries } from "../src/lib/route-partition.ts";

const NODE_PAGE = join(import.meta.dirname, "../src/pages/node/[id].astro");
const MAX_PER_TYPE = 11;

function entry(type: string, n: number, bodyBytes: number): NodeEntry {
  const id = `${type.toUpperCase()}-${String(n).padStart(6, "0")}`;
  return { id, type, title: id, summary: "", path: `${type}/${id}.md`, data: {}, body: "", bodyBytes, links: [], authors: [], created: "" };
}

/** `perType` records of each type; the record in the middle of each type has the longest body. */
function corpus(types: readonly string[], perType: number): NodeEntry[] {
  const longest = Math.floor(perType / 2);
  return types.flatMap((type) => Array.from({ length: perType }, (_, i) => entry(type, i + 1, i === longest ? 9_000 : 100)));
}

function countByType(nodes: readonly NodeEntry[]): Map<string, number> {
  const counts = new Map<string, number>();
  for (const n of nodes) counts.set(n.type, (counts.get(n.type) ?? 0) + 1);
  return counts;
}

describe("static /node/<id>/ pages (ADR 0050 Phase 1b)", () => {
  it("renders the node sample on shard 0 and nothing on the worker shards", () => {
    const src = readFileSync(NODE_PAGE, "utf8");
    expect(src).toMatch(/\(isPrimaryShard\(\)\s*\?\s*sampleNodeEntries\(\[\.\.\.nodeIndex\.values\(\)\]\)\s*:\s*\[\]\)\s*\.map\(/);
    expect(src).not.toMatch(/\bpartitionShardedRoute\b/);
    expect(SHARD_WORKER_PAGES as readonly string[]).not.toContain("node/[id].astro");
    expect(SHARD_MERGE_DIRS as readonly string[]).not.toContain("node");
  });

  it("keeps at most 11 pages per record type, however large the corpus is", () => {
    const types = ["task", "graveyard", "finding"];
    for (const perType of [1_000, 50_000]) {
      const nodes = [...corpus(types, perType), entry("decision", 1, 100), entry("decision", 2, 100), entry("decision", 3, 100)];
      const sample = sampleNodeEntries(nodes);
      const counts = countByType(sample);
      expect([...counts.keys()].sort()).toEqual(["decision", "finding", "graveyard", "task"]);
      for (const type of types) expect(counts.get(type), `${type} at ${perType} per type`).toBe(MAX_PER_TYPE);
      expect(counts.get("decision")).toBe(3);
      expect(sample).toHaveLength(types.length * MAX_PER_TYPE + 3);

      const ids = new Set(sample.map((n) => n.id));
      const pad = (n: number) => String(n).padStart(6, "0");
      // The first 6, the last 4 and the longest body of each type.
      for (const n of [1, 6, Math.floor(perType / 2) + 1, perType - 3, perType]) expect(ids.has(`TASK-${pad(n)}`), `TASK-${pad(n)}`).toBe(true);
      expect(ids.has(`TASK-${pad(7)}`)).toBe(false);
    }
  });

  it("renders at most 11 node pages for each record type of checker/src/model.ts (220 for the 20 types of 2026-12-28)", () => {
    // Not pinned to 20: a new record type adds at most 11 node pages to every build and should not fail this test.
    const types = Object.keys(NODE_TYPES);
    expect(types.length).toBeGreaterThan(0);
    expect(sampleNodeEntries(corpus(types, 5_000))).toHaveLength(types.length * MAX_PER_TYPE);
  });

  it("renders every page of a corpus of 240 records or fewer (e2e fixtures, a new project)", () => {
    const small = corpus(["task"], 240);
    expect(sampleNodeEntries(small)).toEqual(small);
    expect(sampleNodeEntries(corpus(["task"], 241))).toHaveLength(MAX_PER_TYPE);
    expect(sampleNodeEntries([])).toEqual([]);
  });
});

describe("data/ssr-assets.json reads a built node page", () => {
  const page = (stylesheets: readonly string[]) =>
    `<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">`
    + `<link rel="icon" href="/favicon.svg">`
    + `<link rel="preload" as="font" type="font/woff2" href="/_astro/plex.f0f0.woff2" crossorigin>`
    + stylesheets.map((href) => `<link rel="stylesheet" href="${href}">`).join("")
    + `<link rel="stylesheet" href="https://elsewhere.example/x.css">`
    + `</head><body><link rel="stylesheet" href="/_astro/in-body.css"></body></html>`;

  function withDist(run: (dist: string, write: (rel: string, html: string) => void) => void): void {
    const dist = mkdtempSync(join(tmpdir(), "site-ssr-assets-test-"));
    try {
      run(dist, (rel, html) => {
        mkdirSync(join(dist, rel), { recursive: true });
        writeFileSync(join(dist, rel, "index.html"), html);
      });
    } finally {
      rmSync(dist, { recursive: true, force: true });
    }
  }

  it("lists the stylesheets and fonts of the first node page, not those of a findings page", () => {
    withDist((dist, write) => {
      write("node/TASK-000002", page(["/_astro/other.cccc.css"]));
      write("node/GRV-000001", page(["/_astro/Base.aaaa.css", "/_astro/pages-b.bbbb.css"]));
      write("findings/FND-000001", page(["/_astro/findings.dddd.css"]));
      expect(extractNodeSsrAssets(dist)).toEqual({
        schema: "shrincs-ssr-assets/1",
        stylesheets: ["/_astro/Base.aaaa.css", "/_astro/pages-b.bbbb.css"],
        fonts: ["/_astro/plex.f0f0.woff2"],
      });
    });
  });

  it("falls back to a findings page only when no node page was built, which the sample prevents", () => {
    withDist((dist, write) => {
      write("findings/FND-000001", page(["/_astro/findings.dddd.css"]));
      expect(extractNodeSsrAssets(dist).stylesheets).toEqual(["/_astro/findings.dddd.css"]);
    });
  });
});
