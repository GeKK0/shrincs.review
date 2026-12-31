#!/usr/bin/env bun
/**
 * Export the canonical eligible lottery entrant list (`entrants.json`) for a lottery prize week
 * from a local API snapshot file or the live public `https://shrincs.review/api/v1/snapshot`.
 *
 * Output is sorted by numeric GitHub account ID ascending and is directly accepted by
 * `bun scripts/ops/verify-lottery-draw.ts --entrants <out.json> ...`.
 *
 * Usage:
 *   bun scripts/ops/export-lottery-entrants.ts [--week 2] [--snapshot <path-or-https-url>] [--out <entrants.json>]
 */
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import {
  WEEK_2_CYCLE_END_MS,
  WEEK_2_CYCLE_START_MS,
  lotteryCyclesAsOf,
  serializeCanonicalEntrantsJson,
} from "../../site/src/lib/prizes.ts";
import {
  computeCycleEntrantsFromSnapshot,
  loadUnrankedIds,
  type SnapshotInput,
} from "./lottery-draw-source.ts";

function parseArg(argv: string[], flag: string): string | undefined {
  const i = argv.indexOf(flag);
  return i >= 0 ? argv[i + 1] : undefined;
}

async function main(argv: string[]): Promise<number> {
  const weekNum = Number.parseInt(parseArg(argv, "--week") ?? "2", 10);
  const snapshotSrc = parseArg(argv, "--snapshot") ?? "https://shrincs.review/api/v1/snapshot";
  const outPath = parseArg(argv, "--out");
  const repoRoot = resolve(parseArg(argv, "--repo-root") ?? join(import.meta.dirname, "../.."));

  if (!Number.isInteger(weekNum) || weekNum < 1) {
    console.error(`Invalid --week: ${weekNum}`);
    return 2;
  }

  let startMs = WEEK_2_CYCLE_START_MS;
  let endMs = WEEK_2_CYCLE_END_MS;
  if (weekNum !== 2) {
    const found = lotteryCyclesAsOf(Date.now() + 365 * 86_400_000).find((c) => c.week === weekNum);
    if (!found) {
      console.error(`Week ${weekNum} is not configured as a lottery cycle.`);
      return 2;
    }
    startMs = found.startMs;
    endMs = found.endMs;
  }

  let snapshot: SnapshotInput;
  if (/^https?:\/\//i.test(snapshotSrc)) {
    const res = await fetch(snapshotSrc, { signal: AbortSignal.timeout(30_000) });
    if (!res.ok) throw new Error(`Failed to fetch ${snapshotSrc}: HTTP ${res.status}`);
    snapshot = (await res.json()) as SnapshotInput;
  } else {
    snapshot = JSON.parse(readFileSync(resolve(snapshotSrc), "utf8")) as SnapshotInput;
  }

  const unrankedIds = loadUnrankedIds(repoRoot);
  const result = computeCycleEntrantsFromSnapshot(snapshot, unrankedIds, startMs, endMs);
  const json = serializeCanonicalEntrantsJson(result.entrants);

  if (outPath) {
    const absOut = resolve(outPath);
    mkdirSync(dirname(absOut), { recursive: true });
    writeFileSync(absOut, json);
    console.error(
      `Exported Week ${weekNum}: ${result.entrants.length} eligible entrants, ${result.totalTickets.toLocaleString("en-US")} tickets, frozen=${result.entrantsFrozen}, snapshot=${result.snapshotTime}, sha256=${result.entrantsSha256} -> ${absOut}`,
    );
  } else {
    process.stdout.write(json);
  }
  return 0;
}

if (import.meta.main) {
  main(process.argv.slice(2)).then(
    (code) => process.exit(code),
    (err) => {
      console.error(`[export-lottery-entrants] ${err instanceof Error ? err.message : String(err)}`);
      process.exit(1);
    },
  );
}
