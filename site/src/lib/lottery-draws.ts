// Build-time loader and fallback synthesizer for auditable Bitcoin sequential 5-block lottery draws.
// Reads `LOTTERY_DRAWS_FILE` (produced by `scripts/ops/lottery-draw-source.ts` in `site.yml`) and any
// committed `config/lottery-draws/week-*.json` records, falling back to live `prizeStandings()` so
// `/prizes/` and `/prizes/draws/week-N*.json` always render consistent, verifiable draw artifacts.
import { createHash } from "node:crypto";
import { existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { buildNow, loginOf, policy, prizeStandings, snapshot } from "./data.ts";
import {
  LOTTERY_DRAW_ORDER,
  LOTTERY_DRAW_SCHEMA,
  LOTTERY_DRAWS_BUNDLE_SCHEMA,
  canonicalizeLotteryEntrants,
  lotteryCyclesAsOf,
  resolvePartialSequentialBlockLottery,
  serializeCanonicalEntrantsJson,
  type LotteryCycleDrawArtifact,
  type LotteryDrawStatus,
  type LotteryDrawsBundle,
} from "./prizes.ts";

const REPO_ROOT = resolve(import.meta.dirname, "../../..");

function sha256Utf8(text: string): string {
  return createHash("sha256").update(text, "utf8").digest("hex");
}

function validateArtifact(raw: unknown): LotteryCycleDrawArtifact | null {
  if (typeof raw !== "object" || raw === null || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  if (r.schema !== LOTTERY_DRAW_SCHEMA) return null;
  if (typeof r.startIso !== "string" || typeof r.endIso !== "string") return null;
  if (typeof r.week !== "number" || !Number.isSafeInteger(r.week) || r.week < 1) return null;
  if (!Array.isArray(r.entrants) || !Array.isArray(r.blocks)) return null;
  return r as unknown as LotteryCycleDrawArtifact;
}

function loadCommittedDraws(): Map<string, LotteryCycleDrawArtifact> {
  const out = new Map<string, LotteryCycleDrawArtifact>();
  const dir = join(REPO_ROOT, "config", "lottery-draws");
  if (!existsSync(dir)) return out;
  for (let week = 1; week <= 520; week++) {
    const file = join(dir, `week-${week}.json`);
    if (!existsSync(file)) continue;
    try {
      const parsed = validateArtifact(JSON.parse(readFileSync(file, "utf8")) as unknown);
      if (parsed) out.set(parsed.startIso, parsed);
    } catch {
      // Ignore invalid optional file.
    }
  }
  return out;
}

function loadEnvBundle(): Map<string, LotteryCycleDrawArtifact> {
  const out = new Map<string, LotteryCycleDrawArtifact>();
  const rawPath = process.env.LOTTERY_DRAWS_FILE?.trim();
  if (!rawPath) return out;
  const candidates = [resolve(rawPath), resolve(REPO_ROOT, rawPath)];
  const file = candidates.find((p) => existsSync(p));
  if (!file) return out;
  try {
    const parsed = JSON.parse(readFileSync(file, "utf8")) as unknown;
    if (typeof parsed !== "object" || parsed === null || Array.isArray(parsed)) return out;
    const obj = parsed as Record<string, unknown>;
    if (obj.schema === LOTTERY_DRAWS_BUNDLE_SCHEMA && typeof obj.draws === "object" && obj.draws !== null) {
      for (const v of Object.values(obj.draws as Record<string, unknown>)) {
        const valid = validateArtifact(v);
        if (valid) out.set(valid.startIso, valid);
      }
    } else {
      const single = validateArtifact(obj);
      if (single) out.set(single.startIso, single);
    }
  } catch {
    // Fail open to live standings if env bundle cannot be parsed.
  }
  return out;
}

function normalizeArtifact(raw: LotteryCycleDrawArtifact, nowMs: number): LotteryCycleDrawArtifact {
  const entrants = canonicalizeLotteryEntrants(raw.entrants);
  const entrantsSha256 = sha256Utf8(serializeCanonicalEntrantsJson(entrants));
  const totalTickets = entrants.reduce((s, e) => s + e.tickets, 0);
  const blocks = [...raw.blocks].sort((a, b) => a.offset - b.offset);
  const draws = resolvePartialSequentialBlockLottery(entrants, blocks);
  const endMs = Date.parse(raw.endIso);
  let status: LotteryDrawStatus;
  if (Number.isFinite(endMs) && nowMs < endMs) status = "pending-cutoff";
  else if (blocks.length === 0) status = "awaiting-blocks";
  else if (blocks.length < LOTTERY_DRAW_ORDER.length) status = "drawing";
  else status = "complete";

  return {
    ...raw,
    entrants,
    entrantsSha256,
    totalEntrants: entrants.length,
    totalTickets,
    blocks,
    status,
    draws,
  };
}

let cachedDraws: Map<string, LotteryCycleDrawArtifact> | null = null;

function resolveAll(): Map<string, LotteryCycleDrawArtifact> {
  if (cachedDraws) return cachedDraws;
  const nowMs = buildNow.getTime();
  const committed = loadCommittedDraws();
  const fromEnv = loadEnvBundle();
  const cycles = lotteryCyclesAsOf(nowMs, { completedOnly: false });
  const map = new Map<string, LotteryCycleDrawArtifact>();

  for (const c of cycles) {
    const pre = committed.get(c.startIso) ?? fromEnv.get(c.startIso);
    if (pre) {
      map.set(c.startIso, normalizeArtifact(pre, nowMs));
      continue;
    }
    const rows = prizeStandings(c.startMs, c.endMs);
    const entrants = canonicalizeLotteryEntrants(
      rows.map((r) => ({ id: r.id, login: loginOf(r.id), centipoints: r.centipoints })),
    );
    const entrantsSha256 = sha256Utf8(serializeCanonicalEntrantsJson(entrants));
    const totalTickets = entrants.reduce((s, e) => s + e.tickets, 0);
    const snapMs = Date.parse(snapshot.generated_at);
    const entrantsFrozen = Number.isFinite(snapMs) && snapMs >= c.endMs;
    const ledgerMaxSeq =
      typeof snapshot.ledger_max_seq === "number" && Number.isSafeInteger(snapshot.ledger_max_seq)
        ? snapshot.ledger_max_seq
        : snapshot.ledger.reduce<number | null>((m, e) => (m === null || e.seq > m ? e.seq : m), null);
    map.set(c.startIso, {
      schema: LOTTERY_DRAW_SCHEMA,
      week: c.week,
      label: c.label,
      startIso: c.startIso,
      endIso: c.endIso,
      cutoffUnix: c.cutoffUnix,
      policyVersion: policy.points.version,
      entrantsFrozen,
      entrantsSnapshotTime: snapshot.generated_at,
      entrantsLedgerMaxSeq: ledgerMaxSeq,
      entrantsSha256,
      totalEntrants: entrants.length,
      totalTickets,
      entrants,
      blocks: [],
      tipHeight: null,
      blockSources: [],
      blocksFetchedAt: null,
      finalized: false,
      status: nowMs < c.endMs ? "pending-cutoff" : "awaiting-blocks",
      draws: [],
    });
  }

  // Also include any committed/env draw whose cycle falls outside `lotteryCyclesAsOf` (e.g. archived records).
  for (const [key, art] of [...fromEnv.entries(), ...committed.entries()]) {
    if (!map.has(key)) map.set(key, normalizeArtifact(art, nowMs));
  }

  cachedDraws = map;
  return map;
}

export function lotteryDrawForCycle(startIso: string): LotteryCycleDrawArtifact | null {
  return resolveAll().get(startIso) ?? null;
}

export function publishedLotteryDraws(): LotteryCycleDrawArtifact[] {
  return [...resolveAll().values()].sort((a, b) => b.week - a.week);
}

export function completedLotteryDraws(): LotteryCycleDrawArtifact[] {
  return publishedLotteryDraws().filter((d) => d.status !== "pending-cutoff");
}

export function latestCompletedLotteryDraw(): LotteryCycleDrawArtifact | null {
  return completedLotteryDraws()[0] ?? null;
}

export function lotteryDrawsBundle(): LotteryDrawsBundle {
  const draws: Record<string, LotteryCycleDrawArtifact> = {};
  for (const [k, v] of resolveAll().entries()) draws[k] = v;
  return {
    schema: LOTTERY_DRAWS_BUNDLE_SCHEMA,
    generatedAt: buildNow.toISOString().replace(/\.\d{3}Z$/, "Z"),
    draws,
  };
}
