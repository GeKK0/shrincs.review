#!/usr/bin/env bun
/**
 * Build-time resolver for auditable Bitcoin sequential 5-block lottery draws (`site.yml`).
 *
 * Responsibilities:
 * 1. For every lottery cycle up to `now` (e.g. Week 2: Dec 22 -> Dec 29, 2026 9:00 AM ET):
 *    - Prefer any committed override in `config/lottery-draws/week-<N>.json`.
 *    - Otherwise preserve already-frozen entrants from the last published `site-current` tarball
 *      (`_build/lottery-draws.json`) so post-cutoff ledger adjustments never drift the ticket pool.
 *    - Otherwise compute eligible entrants from `API_SNAPSHOT` + `governance/unranked.yaml` using the
 *      exact same `buildEffectiveAtBySeq` + `isInPrizeWindow` + `tier !== "T0"` rules as `site/src/lib/data.ts`,
 *      freezing them once `snapshot.generated_at >= cycle.endIso`.
 * 2. Once a lottery cycle's cutoff has passed (`now >= cycle.endMs`) and the draw is not yet finalized:
 *    - Discover the lowest Bitcoin mainnet block height `H` with header timestamp `>= cutoffUnix` and
 *      sequential blocks `H..H+4` (however many exist up to tip) from public Esplora APIs
 *      (`mempool.space/api` and `blockstream.info/api`), verifying `H-1` timestamp `< cutoffUnix`,
 *      `previousblockhash` linkage, and cross-provider hash agreement.
 *    - Never fail a site build on external explorer outage: fall back cleanly to last-good blocks with a warning.
 * 3. Write a `shrincs-lottery-draws/1` bundle JSON (and export `LOTTERY_DRAWS_FILE` in `$GITHUB_ENV` when set).
 */
import { createHash } from "node:crypto";
import { appendFileSync, createReadStream, existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { parse as parseYaml } from "yaml";
import type { SnapshotLedgerEntry } from "../../checker/src/snapshot.ts";
import { parsePointer } from "../../infra/lambdas/site-deployer/handler.ts";
import { readTarGzEntry } from "../../infra/lambdas/site-deployer/untar.ts";
import { buildEffectiveAtBySeq, isInPrizeWindow } from "../../site/src/lib/leaderboard-telemetry.ts";
import {
  LOTTERY_DRAW_ORDER,
  LOTTERY_DRAW_SCHEMA,
  LOTTERY_DRAWS_BUNDLE_SCHEMA,
  LOTTERY_FINAL_CONFIRMATIONS,
  canonicalizeLotteryEntrants,
  lotteryCyclesAsOf,
  resolvePartialSequentialBlockLottery,
  serializeCanonicalEntrantsJson,
  type LotteryBlockRecord,
  type LotteryBoundaryPrevBlock,
  type LotteryCycleDescriptor,
  type LotteryCycleDrawArtifact,
  type LotteryDrawStatus,
  type LotteryDrawsBundle,
  type LotteryEntrantRecord,
} from "../../site/src/lib/prizes.ts";

export const EMBEDDED_LOTTERY_DRAWS = "_build/lottery-draws.json";
/** 2-hour lookback safety margin for Bitcoin header timestamps (consensus allows timestamps slightly below parent). */
const TIMESTAMP_LOOKBACK_SEC = 7_200;
const DEFAULT_REQUEST_TIMEOUT_MS = 12_000;
const HEX64_RE = /^[0-9a-f]{64}$/;

export interface EsploraBlock {
  id: string;
  height: number;
  timestamp: number;
  previousblockhash: string;
}

export interface BitcoinBlockProvider {
  readonly name: string;
  getTipHeight(): Promise<number>;
  getBlocksPage(startHeight?: number): Promise<EsploraBlock[]>;
  getBlockHashAtHeight(height: number): Promise<string | null>;
  getBlockByHash(hash: string): Promise<EsploraBlock | null>;
}

export interface SnapshotInput {
  generated_at: string;
  ledger_max_seq?: number | null;
  people: Array<{ id: number; login: string; tier: string }>;
  ledger: SnapshotLedgerEntry[];
}

export interface ResolvedBlocksOutcome {
  tipHeight: number | null;
  boundaryPrevBlock?: LotteryBoundaryPrevBlock;
  blocks: LotteryBlockRecord[];
  blockSources: string[];
  fetchedAt: string | null;
  annotations: string[];
}

const oneLine = (s: string) => s.replace(/%/g, "%25").replace(/\r/g, "%0D").replace(/\n/g, "%0A");
const warn = (msg: string) => `::warning title=Lottery draw::${oneLine(msg)}`;
const notice = (msg: string) => `::notice title=Lottery draw::${oneLine(msg)}`;

export function sha256HexUtf8(text: string): string {
  return createHash("sha256").update(text, "utf8").digest("hex");
}

function isoSecFromUnix(unixSec: number): string {
  return new Date(unixSec * 1000).toISOString().replace(/\.\d{3}Z$/, "Z");
}

async function sha256File(path: string): Promise<string> {
  const hash = createHash("sha256");
  for await (const chunk of createReadStream(path)) {
    hash.update(chunk as Uint8Array);
  }
  return hash.digest("hex");
}

/** Load unranked numeric GitHub IDs from `governance/unranked.yaml`. */
export function loadUnrankedIds(repoRoot: string): Set<number> {
  const path = join(repoRoot, "governance", "unranked.yaml");
  const out = new Set<number>();
  if (!existsSync(path)) return out;
  const doc = parseYaml(readFileSync(path, "utf8")) as { unranked?: Array<{ id?: number }> } | null;
  for (const row of doc?.unranked ?? []) {
    if (typeof row?.id === "number" && Number.isSafeInteger(row.id)) out.add(row.id);
  }
  return out;
}

/** Load active points policy version from `policy/points.yaml`. */
export function loadPointsPolicyVersion(repoRoot: string): string {
  const path = join(repoRoot, "policy", "points.yaml");
  if (!existsSync(path)) return "unknown";
  const doc = parseYaml(readFileSync(path, "utf8")) as { version?: string } | null;
  return typeof doc?.version === "string" && doc.version.trim() ? doc.version.trim() : "unknown";
}

/**
 * Compute canonical eligible lottery entrants for `[startMs, endMs)` from an API snapshot, matching
 * `site/src/lib/data.ts#prizeStandings()` identically (`isRanked` + `buildEffectiveAtBySeq` + `isInPrizeWindow`).
 */
export function computeCycleEntrantsFromSnapshot(
  snapshot: SnapshotInput,
  unrankedIds: ReadonlySet<number>,
  startMs: number,
  endMs: number,
): {
  entrants: LotteryEntrantRecord[];
  entrantsSha256: string;
  totalTickets: number;
  snapshotTime: string;
  ledgerMaxSeq: number | null;
  entrantsFrozen: boolean;
} {
  const snapMs = Date.parse(snapshot.generated_at);
  const cutoffAsOfMs = Number.isFinite(snapMs) ? snapMs : Date.now();
  const peopleById = new Map<number, { login: string; tier: string }>();
  for (const p of snapshot.people) {
    peopleById.set(p.id, { login: p.login, tier: p.tier });
  }
  const isRanked = (id: number): boolean => {
    if (unrankedIds.has(id)) return false;
    const p = peopleById.get(id);
    return (p?.tier ?? "T1") !== "T0";
  };

  const rankingLedger = snapshot.ledger.filter((e) => Date.parse(e.at) <= cutoffAsOfMs);
  const ledgerBySeq = new Map(rankingLedger.map((e) => [e.seq, e]));
  const effectiveAtBySeq = buildEffectiveAtBySeq(rankingLedger, ledgerBySeq);

  const byPerson = new Map<number, number>();
  let computedMaxSeq: number | null = null;
  for (const e of rankingLedger) {
    if (computedMaxSeq === null || e.seq > computedMaxSeq) computedMaxSeq = e.seq;
    if (!isRanked(e.person)) continue;
    const at = effectiveAtBySeq.get(e.seq) ?? Date.parse(e.at);
    if (!Number.isFinite(at) || !isInPrizeWindow(at, startMs, endMs)) continue;
    byPerson.set(e.person, (byPerson.get(e.person) ?? 0) + e.centipoints);
  }

  const rawEntrants: Array<{ id: number; login: string; centipoints: number }> = [];
  for (const [id, centipoints] of byPerson.entries()) {
    if (centipoints < 100) continue;
    rawEntrants.push({
      id,
      login: peopleById.get(id)?.login ?? `u${id}`,
      centipoints,
    });
  }
  const entrants = canonicalizeLotteryEntrants(rawEntrants);
  const entrantsSha256 = sha256HexUtf8(serializeCanonicalEntrantsJson(entrants));
  const totalTickets = entrants.reduce((sum, e) => sum + e.tickets, 0);
  const ledgerMaxSeq =
    typeof snapshot.ledger_max_seq === "number" && Number.isSafeInteger(snapshot.ledger_max_seq)
      ? snapshot.ledger_max_seq
      : computedMaxSeq;

  return {
    entrants,
    entrantsSha256,
    totalTickets,
    snapshotTime: snapshot.generated_at,
    ledgerMaxSeq,
    entrantsFrozen: Number.isFinite(snapMs) && snapMs >= endMs,
  };
}

/** Create a standard Esplora REST provider (works with both mempool.space and blockstream.info). */
export function createEsploraProvider(
  name: string,
  baseUrl: string,
  fetchFn: typeof fetch = fetch,
  timeoutMs: number = DEFAULT_REQUEST_TIMEOUT_MS,
): BitcoinBlockProvider {
  const cleanBase = baseUrl.replace(/\/+$/, "");
  async function getText(path: string, allow404 = false): Promise<string | null> {
    const res = await fetchFn(`${cleanBase}${path}`, {
      signal: AbortSignal.timeout(timeoutMs),
      headers: { accept: "application/json, text/plain" },
    });
    if (allow404 && res.status === 404) return null;
    if (!res.ok) throw new Error(`${name} ${path} HTTP ${res.status}`);
    return await res.text();
  }
  return {
    name,
    async getTipHeight(): Promise<number> {
      const txt = (await getText("/blocks/tip/height"))?.trim() ?? "";
      const n = Number.parseInt(txt, 10);
      if (!Number.isSafeInteger(n) || n < 0) throw new Error(`${name} invalid tip height: ${txt}`);
      return n;
    },
    async getBlocksPage(startHeight?: number): Promise<EsploraBlock[]> {
      const path = startHeight === undefined ? "/blocks" : `/blocks/${startHeight}`;
      const txt = await getText(path);
      const parsed = JSON.parse(txt ?? "[]") as unknown;
      if (!Array.isArray(parsed)) throw new Error(`${name} ${path} expected array`);
      return parsed.map(validateEsploraBlock);
    },
    async getBlockHashAtHeight(height: number): Promise<string | null> {
      const txt = await getText(`/block-height/${height}`, true);
      if (txt === null) return null;
      const hash = txt.trim().toLowerCase();
      if (!HEX64_RE.test(hash)) throw new Error(`${name} invalid block hash at ${height}: ${hash}`);
      return hash;
    },
    async getBlockByHash(hash: string): Promise<EsploraBlock | null> {
      const txt = await getText(`/block/${hash.trim().toLowerCase()}`, true);
      if (txt === null) return null;
      return validateEsploraBlock(JSON.parse(txt) as unknown);
    },
  };
}

function validateEsploraBlock(raw: unknown): EsploraBlock {
  if (typeof raw !== "object" || raw === null || Array.isArray(raw)) {
    throw new Error("Invalid Esplora block payload");
  }
  const r = raw as Record<string, unknown>;
  const id = typeof r.id === "string" ? r.id.trim().toLowerCase() : "";
  const prev = typeof r.previousblockhash === "string" ? r.previousblockhash.trim().toLowerCase() : "";
  const height = typeof r.height === "number" ? r.height : NaN;
  const timestamp = typeof r.timestamp === "number" ? r.timestamp : NaN;
  if (!HEX64_RE.test(id)) throw new Error(`Invalid block hash: ${String(r.id)}`);
  if (height > 0 && !HEX64_RE.test(prev)) throw new Error(`Invalid previousblockhash at ${height}: ${String(r.previousblockhash)}`);
  if (!Number.isSafeInteger(height) || height < 0) throw new Error(`Invalid block height: ${String(r.height)}`);
  if (!Number.isSafeInteger(timestamp) || timestamp < 0) throw new Error(`Invalid block timestamp: ${String(r.timestamp)}`);
  return { id, height, timestamp, previousblockhash: prev };
}

async function fetchBlockByHeight(provider: BitcoinBlockProvider, height: number): Promise<EsploraBlock | null> {
  const hash = await provider.getBlockHashAtHeight(height);
  if (!hash) return null;
  const block = await provider.getBlockByHash(hash);
  if (!block || block.id !== hash || block.height !== height) {
    throw new Error(`${provider.name} block mismatch at height ${height}`);
  }
  return block;
}

/**
 * Find the lowest Bitcoin mainnet block height `H` with `block.timestamp >= cutoffUnix` and fetch
 * sequential blocks `H..min(H+4, tipHeight)` plus `H-1` boundary block, verifying chain linkage.
 */
async function scanBlocksFromProvider(
  provider: BitcoinBlockProvider,
  cutoffUnix: number,
  targetCount: number,
): Promise<{
  tipHeight: number;
  boundaryPrevBlock?: LotteryBoundaryPrevBlock;
  blocks: LotteryBlockRecord[];
}> {
  const tipHeight = await provider.getTipHeight();
  const latest = await provider.getBlocksPage();
  if (latest.length === 0) throw new Error(`${provider.name} returned empty /blocks`);

  const byHeight = new Map<number, EsploraBlock>();
  for (const b of latest) byHeight.set(b.height, b);

  const tipBlock = latest[0]!;
  // Fast path: cutoff hasn't been reached by any recent block yet.
  const latestMaxTs = latest.reduce((m, b) => Math.max(m, b.timestamp), 0);
  if (latestMaxTs < cutoffUnix) {
    return { tipHeight, blocks: [] };
  }

  const safetyCutoff = cutoffUnix - TIMESTAMP_LOOKBACK_SEC;
  const oldestLatest = latest[latest.length - 1]!;

  if (oldestLatest.timestamp >= safetyCutoff) {
    const hoursPastCutoff = Math.max(0, (tipBlock.timestamp - cutoffUnix) / 3600);
    if (hoursPastCutoff <= 18) {
      // Near cutoff (the normal Tuesday case): walk backward in 10-block pages.
      let cursor = oldestLatest.height - 1;
      for (let step = 0; step < 30 && cursor >= 0; step++) {
        const page = await provider.getBlocksPage(cursor);
        if (page.length === 0) break;
        for (const b of page) byHeight.set(b.height, b);
        const oldest = page[page.length - 1]!;
        if (oldest.timestamp < safetyCutoff || oldest.height === 0) break;
        cursor = oldest.height - 1;
      }
    } else {
      // Far past cutoff (e.g. cold rebuild days/months later): exponentially bracket below `safetyCutoff`
      // from the estimated height, then binary search [lo, hi] in O(log delta) requests.
      const estBlocksAgo = Math.max(10, Math.ceil((tipBlock.timestamp - safetyCutoff) / 600));
      let hi = oldestLatest.height;
      let lo = Math.max(0, tipHeight - Math.ceil(estBlocksAgo * 1.5));
      let span = Math.max(64, estBlocksAgo);
      while (lo > 0) {
        const b = byHeight.get(lo) ?? (await fetchBlockByHeight(provider, lo));
        if (!b) throw new Error(`${provider.name} missing block at height ${lo}`);
        byHeight.set(lo, b);
        if (b.timestamp < safetyCutoff) break;
        hi = lo;
        span *= 2;
        lo = Math.max(0, lo - span);
      }
      while (lo < hi) {
        const mid = Math.floor((lo + hi) / 2);
        const b = byHeight.get(mid) ?? (await fetchBlockByHeight(provider, mid));
        if (!b) throw new Error(`${provider.name} missing block at height ${mid}`);
        byHeight.set(mid, b);
        if (b.timestamp < safetyCutoff) lo = mid + 1;
        else hi = mid;
      }
      // Pull a clean window around `lo` covering [lo-2 .. lo+35] (capped at tipHeight).
      let scanEnd = Math.min(tipHeight, lo + 35);
      while (scanEnd >= Math.max(0, lo - 2)) {
        const page = await provider.getBlocksPage(scanEnd);
        if (page.length === 0) break;
        for (const b of page) byHeight.set(b.height, b);
        const oldest = page[page.length - 1]!;
        if (oldest.height <= Math.max(0, lo - 2)) break;
        scanEnd = oldest.height - 1;
      }
    }
  }

  // Find the lowest height H with timestamp >= cutoffUnix among scanned blocks.
  const sortedHeights = [...byHeight.keys()].sort((a, b) => a - b);
  let startHeight: number | null = null;
  for (const h of sortedHeights) {
    const b = byHeight.get(h)!;
    if (b.timestamp >= cutoffUnix) {
      startHeight = h;
      break;
    }
  }
  if (startHeight === null) {
    return { tipHeight, blocks: [] };
  }

  // Ensure boundary H-1 is present and strictly before cutoff.
  const prevHeight = startHeight - 1;
  let prevBlock: EsploraBlock | null = null;
  if (prevHeight >= 0) {
    prevBlock = byHeight.get(prevHeight) ?? (await fetchBlockByHeight(provider, prevHeight));
    if (!prevBlock) throw new Error(`${provider.name} missing boundary block ${prevHeight}`);
    if (prevBlock.timestamp >= cutoffUnix) {
      throw new Error(`${provider.name} boundary block ${prevHeight} timestamp ${prevBlock.timestamp} >= cutoff ${cutoffUnix}`);
    }
  }

  // Collect sequential blocks H .. min(H + targetCount - 1, tipHeight).
  const maxHeight = Math.min(tipHeight, startHeight + targetCount - 1);
  const seqBlocks: EsploraBlock[] = [];
  for (let h = startHeight; h <= maxHeight; h++) {
    const b = byHeight.get(h) ?? (await fetchBlockByHeight(provider, h));
    if (!b) break;
    seqBlocks.push(b);
  }

  // Verify strict parent linkage across H-1 -> H -> ... -> H+k.
  for (let i = 0; i < seqBlocks.length; i++) {
    const cur = seqBlocks[i]!;
    const expectedPrev = i === 0 ? prevBlock?.id : seqBlocks[i - 1]!.id;
    if (expectedPrev && cur.previousblockhash !== expectedPrev) {
      throw new Error(`${provider.name} broken chain linkage at height ${cur.height}`);
    }
  }

  const boundaryPrevBlock: LotteryBoundaryPrevBlock | undefined = prevBlock
    ? {
        height: prevBlock.height,
        blockHash: prevBlock.id,
        timestamp: prevBlock.timestamp,
        timestampIso: isoSecFromUnix(prevBlock.timestamp),
      }
    : undefined;

  const blocks: LotteryBlockRecord[] = seqBlocks.map((b, offset) => ({
    offset,
    height: b.height,
    blockHash: b.id,
    timestamp: b.timestamp,
    timestampIso: isoSecFromUnix(b.timestamp),
    previousBlockHash: b.previousblockhash,
    digestHex: sha256HexUtf8(b.id),
    confirmations: Math.max(1, tipHeight - b.height + 1),
  }));

  return { tipHeight, boundaryPrevBlock, blocks };
}

/**
 * Fetch and cross-verify sequential mainnet blocks `H..H+4` across multiple Esplora providers.
 * Always fails open (returns empty/fallback + warnings) rather than aborting a site build.
 */
export async function fetchSequentialBlocksAfterCutoff(
  cutoffUnix: number,
  providers: readonly BitcoinBlockProvider[],
  nowIso: string,
  targetCount: number = LOTTERY_DRAW_ORDER.length,
): Promise<ResolvedBlocksOutcome> {
  const annotations: string[] = [];
  let primaryIdx = -1;
  let primaryResult: Awaited<ReturnType<typeof scanBlocksFromProvider>> | null = null;

  for (let i = 0; i < providers.length; i++) {
    const p = providers[i]!;
    try {
      primaryResult = await scanBlocksFromProvider(p, cutoffUnix, targetCount);
      primaryIdx = i;
      break;
    } catch (err) {
      annotations.push(warn(`${p.name} block query failed: ${(err as Error).message}`));
    }
  }

  if (!primaryResult || primaryIdx < 0) {
    return {
      tipHeight: null,
      blocks: [],
      blockSources: [],
      fetchedAt: null,
      annotations,
    };
  }

  const sources = [providers[primaryIdx]!.name];
  let blocks = primaryResult.blocks;
  let boundaryPrevBlock = primaryResult.boundaryPrevBlock;

  // Cross-verify against any remaining secondary provider(s).
  if (blocks.length > 0 && providers.length > 1) {
    for (let i = 0; i < providers.length; i++) {
      if (i === primaryIdx) continue;
      const secondary = providers[i]!;
      try {
        if (boundaryPrevBlock) {
          const secPrev = await secondary.getBlockHashAtHeight(boundaryPrevBlock.height);
          if (secPrev && secPrev !== boundaryPrevBlock.blockHash) {
            annotations.push(
              warn(
                `${secondary.name} disagreed with ${providers[primaryIdx]!.name} on boundary block ${boundaryPrevBlock.height}; waiting for chain tip to settle`,
              ),
            );
            blocks = [];
            boundaryPrevBlock = undefined;
            break;
          }
        }
        let matchedPrefix = 0;
        let sawSecondary = false;
        for (const blk of blocks) {
          const secHash = await secondary.getBlockHashAtHeight(blk.height);
          if (secHash === null) break;
          sawSecondary = true;
          if (secHash !== blk.blockHash) {
            annotations.push(
              warn(
                `${secondary.name} disagreed with ${providers[primaryIdx]!.name} at height ${blk.height}; trimming unconfirmed divergent suffix`,
              ),
            );
            break;
          }
          matchedPrefix += 1;
        }
        if (sawSecondary && matchedPrefix < blocks.length) {
          blocks = blocks.slice(0, matchedPrefix);
        }
        if (sawSecondary && matchedPrefix === blocks.length && blocks.length > 0) {
          sources.push(secondary.name);
        }
      } catch (err) {
        annotations.push(warn(`${secondary.name} cross-check failed: ${(err as Error).message}`));
      }
    }
  }

  return {
    tipHeight: primaryResult.tipHeight,
    boundaryPrevBlock,
    blocks,
    blockSources: sources,
    fetchedAt: nowIso,
    annotations,
  };
}

/** Read previously embedded `_build/lottery-draws.json` from a digest-checked `site-current` tarball. */
export async function readLastGoodLotteryDraws(dir: string): Promise<LotteryDrawsBundle | null> {
  const pointerFile = join(dir, "site-current.json");
  const tgzFile = join(dir, "site.tgz");
  if (!existsSync(pointerFile) || !existsSync(tgzFile)) return null;
  try {
    const pointer = parsePointer(readFileSync(pointerFile));
    const digest = await sha256File(tgzFile);
    if (digest !== pointer.digest) return null;
    const body = await readTarGzEntry(() => createReadStream(tgzFile), EMBEDDED_LOTTERY_DRAWS);
    if (!body) return null;
    const parsed = JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(body)) as unknown;
    return parseLotteryDrawsBundle(parsed);
  } catch {
    return null;
  }
}

/** Load any committed override draw artifacts from `config/lottery-draws/week-*.json`. */
export function loadCommittedLotteryDraws(repoRoot: string): Map<string, LotteryCycleDrawArtifact> {
  const out = new Map<string, LotteryCycleDrawArtifact>();
  const dir = join(repoRoot, "config", "lottery-draws");
  if (!existsSync(dir)) return out;
  for (let week = 1; week <= 520; week++) {
    const file = join(dir, `week-${week}.json`);
    if (!existsSync(file)) continue;
    try {
      const parsed = JSON.parse(readFileSync(file, "utf8")) as unknown;
      const valid = validateLotteryCycleArtifact(parsed);
      if (valid) out.set(valid.startIso, valid);
    } catch {
      // Ignore malformed optional override; validation tests guard committed files.
    }
  }
  return out;
}

export function validateLotteryCycleArtifact(raw: unknown): LotteryCycleDrawArtifact | null {
  if (typeof raw !== "object" || raw === null || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  if (r.schema !== LOTTERY_DRAW_SCHEMA) return null;
  if (typeof r.startIso !== "string" || typeof r.endIso !== "string") return null;
  if (typeof r.week !== "number" || !Number.isSafeInteger(r.week) || r.week < 1) return null;
  if (!Array.isArray(r.entrants) || !Array.isArray(r.blocks)) return null;
  return r as unknown as LotteryCycleDrawArtifact;
}

export function parseLotteryDrawsBundle(raw: unknown): LotteryDrawsBundle | null {
  if (typeof raw !== "object" || raw === null || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  if (r.schema !== LOTTERY_DRAWS_BUNDLE_SCHEMA) return null;
  if (typeof r.generatedAt !== "string" || typeof r.draws !== "object" || r.draws === null || Array.isArray(r.draws)) {
    return null;
  }
  const draws: Record<string, LotteryCycleDrawArtifact> = {};
  for (const [k, v] of Object.entries(r.draws as Record<string, unknown>)) {
    const valid = validateLotteryCycleArtifact(v);
    if (valid) draws[k] = valid;
  }
  return { schema: LOTTERY_DRAWS_BUNDLE_SCHEMA, generatedAt: r.generatedAt, draws };
}

function statusForCycle(nowMs: number, cycle: LotteryCycleDescriptor, blocksCount: number): LotteryDrawStatus {
  if (nowMs < cycle.endMs) return "pending-cutoff";
  if (blocksCount === 0) return "awaiting-blocks";
  if (blocksCount < LOTTERY_DRAW_ORDER.length) return "drawing";
  return "complete";
}

/**
 * Resolve all lottery cycle draw artifacts up to `nowMs`.
 * Purely injectable for fast unit tests without network or filesystem side effects.
 */
export async function resolveLotteryDrawsBundle(input: {
  nowMs: number;
  snapshot: SnapshotInput | null;
  unrankedIds: ReadonlySet<number>;
  policyVersion: string;
  committedDraws: ReadonlyMap<string, LotteryCycleDrawArtifact>;
  lastGoodBundle: LotteryDrawsBundle | null;
  providers: readonly BitcoinBlockProvider[];
}): Promise<{ bundle: LotteryDrawsBundle; annotations: string[] }> {
  const annotations: string[] = [];
  const nowIso = new Date(input.nowMs).toISOString().replace(/\.\d{3}Z$/, "Z");
  const cycles = lotteryCyclesAsOf(input.nowMs, { completedOnly: false });
  const draws: Record<string, LotteryCycleDrawArtifact> = {};

  for (const cycle of cycles) {
    // 1. Committed git override takes absolute precedence.
    const committed = input.committedDraws.get(cycle.startIso);
    if (committed) {
      const recomputed = resolvePartialSequentialBlockLottery(committed.entrants, committed.blocks);
      draws[cycle.startIso] = { ...committed, draws: recomputed };
      annotations.push(notice(`${cycle.label}: using committed draw record (${committed.blocks.length}/5 blocks)`));
      continue;
    }

    // 2. Preserve frozen entrants from last-good site.tgz if already locked after cutoff.
    const prev = input.lastGoodBundle?.draws[cycle.startIso] ?? null;
    let entrants: LotteryEntrantRecord[];
    let entrantsSha256: string;
    let totalTickets: number;
    let entrantsSnapshotTime: string;
    let entrantsLedgerMaxSeq: number | null;
    let entrantsFrozen: boolean;

    if (prev && prev.entrantsFrozen && prev.entrants.length > 0 && HEX64_RE.test(prev.entrantsSha256)) {
      entrants = canonicalizeLotteryEntrants(prev.entrants);
      entrantsSha256 = sha256HexUtf8(serializeCanonicalEntrantsJson(entrants));
      totalTickets = entrants.reduce((s, e) => s + e.tickets, 0);
      entrantsSnapshotTime = prev.entrantsSnapshotTime;
      entrantsLedgerMaxSeq = prev.entrantsLedgerMaxSeq;
      entrantsFrozen = true;
    } else if (input.snapshot) {
      const computed = computeCycleEntrantsFromSnapshot(input.snapshot, input.unrankedIds, cycle.startMs, cycle.endMs);
      entrants = computed.entrants;
      entrantsSha256 = computed.entrantsSha256;
      totalTickets = computed.totalTickets;
      entrantsSnapshotTime = computed.snapshotTime;
      entrantsLedgerMaxSeq = computed.ledgerMaxSeq;
      entrantsFrozen = computed.entrantsFrozen;
    } else if (prev) {
      entrants = canonicalizeLotteryEntrants(prev.entrants);
      entrantsSha256 = sha256HexUtf8(serializeCanonicalEntrantsJson(entrants));
      totalTickets = entrants.reduce((s, e) => s + e.tickets, 0);
      entrantsSnapshotTime = prev.entrantsSnapshotTime;
      entrantsLedgerMaxSeq = prev.entrantsLedgerMaxSeq;
      entrantsFrozen = prev.entrantsFrozen;
    } else {
      entrants = [];
      entrantsSha256 = sha256HexUtf8(serializeCanonicalEntrantsJson([]));
      totalTickets = 0;
      entrantsSnapshotTime = nowIso;
      entrantsLedgerMaxSeq = null;
      entrantsFrozen = false;
    }

    // 3. Before cutoff: no Bitcoin blocks to query yet.
    if (input.nowMs < cycle.endMs) {
      draws[cycle.startIso] = {
        schema: LOTTERY_DRAW_SCHEMA,
        week: cycle.week,
        label: cycle.label,
        startIso: cycle.startIso,
        endIso: cycle.endIso,
        cutoffUnix: cycle.cutoffUnix,
        policyVersion: input.policyVersion,
        entrantsFrozen: false,
        entrantsSnapshotTime,
        entrantsLedgerMaxSeq,
        entrantsSha256,
        totalEntrants: entrants.length,
        totalTickets,
        entrants,
        blocks: [],
        tipHeight: null,
        blockSources: [],
        blocksFetchedAt: null,
        finalized: false,
        status: "pending-cutoff",
        draws: [],
      };
      continue;
    }

    // 4. Already finalized in last-good: keep locked without hitting external APIs.
    if (
      prev &&
      prev.finalized &&
      prev.entrantsFrozen &&
      prev.blocks.length === LOTTERY_DRAW_ORDER.length &&
      (prev.blocks[LOTTERY_DRAW_ORDER.length - 1]?.confirmations ?? 0) >= LOTTERY_FINAL_CONFIRMATIONS
    ) {
      const resolvedDraws = resolvePartialSequentialBlockLottery(entrants, prev.blocks);
      draws[cycle.startIso] = {
        schema: LOTTERY_DRAW_SCHEMA,
        week: cycle.week,
        label: cycle.label,
        startIso: cycle.startIso,
        endIso: cycle.endIso,
        cutoffUnix: cycle.cutoffUnix,
        policyVersion: prev.policyVersion || input.policyVersion,
        entrantsFrozen: true,
        entrantsSnapshotTime,
        entrantsLedgerMaxSeq,
        entrantsSha256,
        totalEntrants: entrants.length,
        totalTickets,
        entrants,
        boundaryPrevBlock: prev.boundaryPrevBlock,
        blocks: prev.blocks,
        tipHeight: prev.tipHeight,
        blockSources: prev.blockSources,
        blocksFetchedAt: prev.blocksFetchedAt,
        finalized: true,
        status: "complete",
        draws: resolvedDraws,
      };
      annotations.push(notice(`${cycle.label}: preserved finalized 5-block draw from published site`));
      continue;
    }

    // 5. Post-cutoff and not yet finalized: query Bitcoin mainnet blocks H..H+4.
    const fetched = await fetchSequentialBlocksAfterCutoff(cycle.cutoffUnix, input.providers, nowIso);
    annotations.push(...fetched.annotations);

    // Fall back to last-good blocks if live explorers failed completely.
    const useFallback = fetched.blockSources.length === 0 && (prev?.blocks.length ?? 0) > 0;
    const blocks = useFallback ? prev!.blocks : fetched.blocks;
    const boundaryPrevBlock = useFallback ? prev!.boundaryPrevBlock : fetched.boundaryPrevBlock;
    const tipHeight = useFallback ? prev!.tipHeight : fetched.tipHeight;
    const blockSources = useFallback ? prev!.blockSources : fetched.blockSources;
    const blocksFetchedAt = useFallback ? prev!.blocksFetchedAt : fetched.fetchedAt;

    const resolvedDraws = resolvePartialSequentialBlockLottery(entrants, blocks);
    const lastConfirmations =
      blocks.length === LOTTERY_DRAW_ORDER.length ? (blocks[LOTTERY_DRAW_ORDER.length - 1]?.confirmations ?? 0) : 0;
    const finalized =
      entrantsFrozen &&
      blocks.length === LOTTERY_DRAW_ORDER.length &&
      lastConfirmations >= LOTTERY_FINAL_CONFIRMATIONS;
    const status = statusForCycle(input.nowMs, cycle, blocks.length);

    draws[cycle.startIso] = {
      schema: LOTTERY_DRAW_SCHEMA,
      week: cycle.week,
      label: cycle.label,
      startIso: cycle.startIso,
      endIso: cycle.endIso,
      cutoffUnix: cycle.cutoffUnix,
      policyVersion: input.policyVersion,
      entrantsFrozen,
      entrantsSnapshotTime,
      entrantsLedgerMaxSeq,
      entrantsSha256,
      totalEntrants: entrants.length,
      totalTickets,
      entrants,
      ...(boundaryPrevBlock ? { boundaryPrevBlock } : {}),
      blocks,
      tipHeight,
      blockSources,
      blocksFetchedAt,
      finalized,
      status,
      draws: resolvedDraws,
    };
    annotations.push(
      notice(
        `${cycle.label}: status=${status}, entrants=${entrants.length} (${totalTickets} tickets, frozen=${entrantsFrozen}), blocks=${blocks.length}/5, sources=${blockSources.join("+") || "none"}`,
      ),
    );
  }

  return {
    bundle: { schema: LOTTERY_DRAWS_BUNDLE_SCHEMA, generatedAt: nowIso, draws },
    annotations,
  };
}

function parseArg(argv: string[], flag: string): string | undefined {
  const i = argv.indexOf(flag);
  return i >= 0 ? argv[i + 1] : undefined;
}

async function main(argv: string[]): Promise<number> {
  const outPath = parseArg(argv, "--out");
  const snapshotPath = parseArg(argv, "--snapshot") || process.env.API_SNAPSHOT || "";
  const lastGoodDir = parseArg(argv, "--last-good") || "";
  const repoRoot = resolve(parseArg(argv, "--repo-root") || join(import.meta.dirname, "../.."));
  const nowOverride = parseArg(argv, "--now");
  const offline = argv.includes("--offline");

  if (!outPath) {
    console.error("Usage: bun scripts/ops/lottery-draw-source.ts --out <file> [--snapshot <file>] [--last-good <dir>] [--now <iso>] [--offline]");
    return 2;
  }

  let snapshot: SnapshotInput | null = null;
  if (snapshotPath && existsSync(snapshotPath)) {
    snapshot = JSON.parse(readFileSync(snapshotPath, "utf8")) as SnapshotInput;
  }
  const nowMs = nowOverride
    ? Date.parse(nowOverride)
    : snapshot && Number.isFinite(Date.parse(snapshot.generated_at))
      ? Math.max(Date.now(), Date.parse(snapshot.generated_at))
      : Date.now();

  const unrankedIds = loadUnrankedIds(repoRoot);
  const policyVersion = loadPointsPolicyVersion(repoRoot);
  const committedDraws = loadCommittedLotteryDraws(repoRoot);
  const lastGoodBundle = lastGoodDir ? await readLastGoodLotteryDraws(lastGoodDir) : null;
  const providers = offline
    ? []
    : [
        createEsploraProvider("mempool.space", "https://mempool.space/api"),
        createEsploraProvider("blockstream.info", "https://blockstream.info/api"),
      ];

  const { bundle, annotations } = await resolveLotteryDrawsBundle({
    nowMs,
    snapshot,
    unrankedIds,
    policyVersion,
    committedDraws,
    lastGoodBundle,
    providers,
  });

  const absOut = resolve(outPath);
  mkdirSync(dirname(absOut), { recursive: true });
  writeFileSync(absOut, `${JSON.stringify(bundle, null, 2)}\n`);

  for (const line of annotations) console.log(line);
  if (process.env.GITHUB_ENV) {
    appendFileSync(process.env.GITHUB_ENV, `LOTTERY_DRAWS_FILE=${absOut}\n`);
  }
  return 0;
}

if (import.meta.main) {
  main(process.argv.slice(2)).then(
    (code) => process.exit(code),
    (err) => {
      console.error(`[lottery-draw-source] ${err instanceof Error ? err.message : String(err)}`);
      process.exit(1);
    },
  );
}
