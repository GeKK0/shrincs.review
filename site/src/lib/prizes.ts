// Weekly 0.10 BTC (10,000,000 sats) prize schedule and Tuesday 9:00 AM ET (America/New_York) cycle calculator.
// Pure functions with zero external timezone dependencies (uses standard Intl.DateTimeFormat across EST/EDT).

export const SATS_PER_BTC = 100_000_000;
export const WEEKLY_PRIZE_POOL_SATS = 10_000_000; // 0.10 BTC
export const LEADERBOARD_POOL_SATS = 5_000_000; // 0.05 BTC
export const TOP_FIVE_PRIZES_SATS = [1_000_000, 1_000_000, 1_000_000, 1_000_000, 1_000_000] as const;
export const LOTTERY_WINNERS_COUNT = TOP_FIVE_PRIZES_SATS.length;
export const PRIZE_PLACE_LABELS = ["1st place", "2nd place", "3rd place", "4th place", "5th place"] as const;

export interface LotteryDrawSlot {
  /** 1-based draw sequence (1 = first sequential block after cutoff, 5 = fifth sequential block). */
  draw: number;
  /** Offset from the first qualifying Bitcoin mainnet block H (0 = H, 4 = H+4). */
  blockOffset: number;
  /** Final leaderboard placement tier (5th -> 1st). */
  rank: number;
  place: string;
  sats: number;
}

/**
 * Sequential 5-block lottery draw order (Week 2 on): flat 1M sats (0.01 BTC) for each of the 5 places (5th -> 1st).
 * Each sequential Bitcoin mainnet block H..H+4 determines one winner; max 1 prize per contributor per week.
 */
export const LOTTERY_DRAW_ORDER: readonly LotteryDrawSlot[] = [
  { draw: 1, blockOffset: 0, rank: 5, place: "5th place", sats: TOP_FIVE_PRIZES_SATS[4] },
  { draw: 2, blockOffset: 1, rank: 4, place: "4th place", sats: TOP_FIVE_PRIZES_SATS[3] },
  { draw: 3, blockOffset: 2, rank: 3, place: "3rd place", sats: TOP_FIVE_PRIZES_SATS[2] },
  { draw: 4, blockOffset: 3, rank: 2, place: "2nd place", sats: TOP_FIVE_PRIZES_SATS[1] },
  { draw: 5, blockOffset: 4, rank: 1, place: "1st place", sats: TOP_FIVE_PRIZES_SATS[0] },
] as const;

export const PROPOSAL_POOL_SATS = 5_000_000; // 0.05 BTC
export const PRIZE_RESET_TIMEZONE = "America/New_York";
export const PRIZE_RESET_HOUR_ET = 9; // 9:00 AM ET (Tuesdays)

export type PrizeCycleMode = "top5" | "lottery";

export interface PrizeCycle {
  upcoming: boolean;
  mode: PrizeCycleMode;
  prevMode: PrizeCycleMode;
  /** 1-based prize week number (Week 1 opened Tue Dec 15, 2026 at 9:00 AM ET). */
  week: number;
  prevWeek: number;
  startMs: number;
  endMs: number;
  startIso: string;
  endIso: string;
  startIsoSec: string;
  endIsoSec: string;
  startUtcLabel: string;
  endUtcLabel: string;
  startEtLabel: string;
  endEtLabel: string;
  remainingMs: number;
  remainingLabel: string;
  elapsedPct: number;
  prevStartMs: number;
  prevEndMs: number;
  prevStartIso: string;
  prevEndIso: string;
  prevStartIsoSec: string;
  prevEndIsoSec: string;
  prevStartUtcLabel: string;
  prevEndUtcLabel: string;
  prevStartEtLabel: string;
  prevEndEtLabel: string;
}

interface WallParts {
  year: number;
  month: number;
  day: number;
  weekday: string;
  hour: number;
  minute: number;
  second: number;
}

const NY_PARTS_FMT = new Intl.DateTimeFormat("en-US", {
  timeZone: PRIZE_RESET_TIMEZONE,
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
  weekday: "short",
  hour: "2-digit",
  minute: "2-digit",
  second: "2-digit",
  hourCycle: "h23",
});

const NY_LABEL_FMT = new Intl.DateTimeFormat("en-US", {
  timeZone: PRIZE_RESET_TIMEZONE,
  weekday: "short",
  month: "short",
  day: "numeric",
  year: "numeric",
  hour: "numeric",
  minute: "2-digit",
  hour12: true,
  timeZoneName: "short",
});

/** Days elapsed since Tuesday in America/New_York. */
const DAYS_SINCE_TUE: Readonly<Record<string, number>> = {
  Tue: 0,
  Wed: 1,
  Thu: 2,
  Fri: 3,
  Sat: 4,
  Sun: 5,
  Mon: 6,
};

function nyWallParts(ms: number): WallParts {
  const parts = NY_PARTS_FMT.formatToParts(new Date(ms));
  const map: Record<string, string> = {};
  for (const p of parts) {
    if (p.type !== "literal") map[p.type] = p.value;
  }
  return {
    year: Number(map.year ?? 1970),
    month: Number(map.month ?? 1),
    day: Number(map.day ?? 1),
    weekday: map.weekday ?? "Tue",
    hour: Number(map.hour ?? 0),
    minute: Number(map.minute ?? 0),
    second: Number(map.second ?? 0),
  };
}

function addCalendarDays(year: number, month: number, day: number, deltaDays: number): { year: number; month: number; day: number } {
  const dt = new Date(Date.UTC(year, month - 1, day + deltaDays));
  return {
    year: dt.getUTCFullYear(),
    month: dt.getUTCMonth() + 1,
    day: dt.getUTCDate(),
  };
}

/** Convert an America/New_York local wall-clock timestamp to exact UTC epoch milliseconds across EST and EDT. */
export function nyWallToUtcMs(year: number, month: number, day: number, hour = PRIZE_RESET_HOUR_ET, minute = 0, second = 0): number {
  const targetWallUtc = Date.UTC(year, month - 1, day, hour, minute, second);
  let guess = targetWallUtc + 5 * 3_600_000;
  for (let i = 0; i < 2; i++) {
    const p = nyWallParts(guess);
    const observedWallUtc = Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute, p.second);
    guess += targetWallUtc - observedWallUtc;
  }
  return guess;
}

/** Inaugural Bitcoin prize week opens Tuesday, December 15, 2026 at 9:00 AM ET (2026-12-15T14:00:00Z). */
export const INAUGURAL_CYCLE_START_MS = nyWallToUtcMs(2026, 12, 15, PRIZE_RESET_HOUR_ET, 0, 0);

/** Week 2 lottery cycle: Tuesday, December 22, 2026 at 9:00 AM ET -> Tuesday, December 29, 2026 at 9:00 AM ET. */
export const WEEK_2_CYCLE_START_MS = nyWallToUtcMs(2026, 12, 22, PRIZE_RESET_HOUR_ET, 0, 0);
export const WEEK_2_CYCLE_END_MS = nyWallToUtcMs(2026, 12, 29, PRIZE_RESET_HOUR_ET, 0, 0);

/**
 * Prize format for a cycle starting at `startMs`: Week 1 used the Top 5 ladder. Week 2 and every later week run as a
 * lottery drawing under Week 2's rules (owner, 2026-12-29: Week 3 is another lottery draw like Week 2).
 */
export function prizeCycleModeForStart(startMs: number): PrizeCycleMode {
  return startMs >= WEEK_2_CYCLE_START_MS ? "lottery" : "top5";
}

/** Whole lottery tickets for net settled centipoints (1 full point = 100 centipoints = 1 ticket; floored, minimum 1 full point). */
export function lotteryTicketsForCentipoints(centipoints: number): number {
  if (!Number.isFinite(centipoints) || centipoints < 100) return 0;
  return Math.floor(centipoints / 100);
}

/** Format a contributor's share of total lottery tickets (e.g. "42.3%", "1.73%", "<0.1%", or "—"). */
export function formatTicketShare(tickets: number, totalTickets: number): string {
  if (tickets <= 0 || totalTickets <= 0) return "—";
  const pct = (tickets / totalTickets) * 100;
  if (pct >= 10) return `${pct.toFixed(1)}%`;
  if (pct >= 0.1) return `${pct.toFixed(2)}%`;
  return "<0.1%";
}

export const LOTTERY_DRAW_SCHEMA = "shrincs-lottery-draw/1";
export const LOTTERY_DRAWS_BUNDLE_SCHEMA = "shrincs-lottery-draws/1";
/** Confirmations on Block H+4 required before a 5-block draw is considered permanently finalized. */
export const LOTTERY_FINAL_CONFIRMATIONS = 6;

export interface LotteryEntrant {
  id: number;
  login: string;
  centipoints: number;
}

export interface LotteryEntrantRecord extends LotteryEntrant {
  tickets: number;
}

export interface LotteryBlockSeed {
  height: number;
  /** 64-char lowercase hex Bitcoin mainnet block hash. */
  blockHash: string;
  /** 64-char lowercase hex SHA-256 of `blockHash` (ASCII lowercase hex string). */
  digestHex: string;
}

export interface LotteryBlockRecord extends LotteryBlockSeed {
  /** 0..4 offset from H. */
  offset: number;
  /** Block header timestamp (Unix seconds). */
  timestamp: number;
  /** Block header timestamp (ISO-8601 UTC without fractional seconds). */
  timestampIso: string;
  /** Parent block hash (64-char lowercase hex) proving sequential chain linkage. */
  previousBlockHash: string;
  /** Observed confirmations (`tipHeight - height + 1`). */
  confirmations: number;
}

export interface LotteryBoundaryPrevBlock {
  height: number;
  blockHash: string;
  timestamp: number;
  timestampIso: string;
}

export type LotteryDrawStatus = "pending-cutoff" | "awaiting-blocks" | "drawing" | "complete";

export interface LotteryDrawResult {
  slot: LotteryDrawSlot;
  blockHeight: number;
  blockHash: string;
  digestHex: string;
  remainingEntrants: number;
  remainingTickets: number;
  winningTicket: number;
  winner: {
    id: number;
    login: string;
    tickets: number;
    rangeStart: number;
    rangeEnd: number;
  };
}

export interface LotteryCycleDrawArtifact {
  schema: typeof LOTTERY_DRAW_SCHEMA;
  week: number;
  label: string;
  startIso: string;
  endIso: string;
  cutoffUnix: number;
  policyVersion: string;
  /** True once entrants were captured from a snapshot at or after endIso (or committed in config). */
  entrantsFrozen: boolean;
  entrantsSnapshotTime: string;
  entrantsLedgerMaxSeq: number | null;
  /** SHA-256 hex digest of `serializeCanonicalEntrantsJson(entrants)`. */
  entrantsSha256: string;
  totalEntrants: number;
  totalTickets: number;
  /** Eligible entrants (`tickets >= 1`), sorted by numeric GitHub account ID ascending. */
  entrants: LotteryEntrantRecord[];
  /** Mainnet block immediately preceding H (`height = H - 1`, `timestamp < cutoffUnix`). */
  boundaryPrevBlock?: LotteryBoundaryPrevBlock;
  /** Sequential mainnet blocks H..H+k mined so far (0..5). */
  blocks: LotteryBlockRecord[];
  /** Mainnet tip height observed when blocks were fetched. */
  tipHeight: number | null;
  /** Public block explorers that corroborated these block hashes. */
  blockSources: string[];
  /** ISO-8601 UTC timestamp when blocks were fetched. */
  blocksFetchedAt: string | null;
  /** True when entrants are frozen, all 5 blocks are present, and H+4 has >= LOTTERY_FINAL_CONFIRMATIONS (or locked in config). */
  finalized: boolean;
  status: LotteryDrawStatus;
  /** Resolved sequential draws for the available blocks (0..5). */
  draws: LotteryDrawResult[];
}

export interface LotteryDrawsBundle {
  schema: typeof LOTTERY_DRAWS_BUNDLE_SCHEMA;
  generatedAt: string;
  /** Keyed by cycle `startIso` (e.g. `"2026-12-22T14:00:00Z"`). */
  draws: Record<string, LotteryCycleDrawArtifact>;
}

export interface LotteryCycleDescriptor {
  week: number;
  label: string;
  startMs: number;
  endMs: number;
  startIso: string;
  endIso: string;
  cutoffUnix: number;
  startEtLabel: string;
  endEtLabel: string;
  startUtcLabel: string;
  endUtcLabel: string;
}

/** Canonical eligible lottery entrant list: `tickets >= 1`, sorted by numeric GitHub account ID ascending. */
export function canonicalizeLotteryEntrants(entrants: readonly LotteryEntrant[]): LotteryEntrantRecord[] {
  return entrants
    .map((e) => ({
      id: e.id,
      login: e.login,
      centipoints: e.centipoints,
      tickets: lotteryTicketsForCentipoints(e.centipoints),
    }))
    .filter((e) => e.tickets >= 1)
    .sort((a, b) => a.id - b.id);
}

/** Deterministic JSON encoding of the eligible entrant list (also valid `--entrants` input for `verify-lottery-draw.ts`). */
export function serializeCanonicalEntrantsJson(entrants: readonly LotteryEntrantRecord[]): string {
  return `${JSON.stringify(entrants, null, 2)}\n`;
}

/** 1-based prize week number anchored to Inaugural Week 1 (Tue Dec 15, 2026 9:00 AM ET), DST-safe. */
export function lotteryWeekNumberForStart(startMs: number): number {
  const days = Math.round((startMs - INAUGURAL_CYCLE_START_MS) / 86_400_000);
  return 1 + Math.round(days / 7);
}

/** Enumerate every lottery-mode prize cycle starting at or after Week 1 whose start is `<= nowMs` (or whose end is `<= nowMs` when `completedOnly` is true). */
export function lotteryCyclesAsOf(nowMs: number, opts?: { completedOnly?: boolean }): LotteryCycleDescriptor[] {
  const completedOnly = opts?.completedOnly ?? false;
  if (nowMs < INAUGURAL_CYCLE_START_MS) return [];
  const out: LotteryCycleDescriptor[] = [];
  let cursor = { year: 2026, month: 12, day: 15 };
  for (let guard = 0; guard < 520; guard++) {
    const startMs = nyWallToUtcMs(cursor.year, cursor.month, cursor.day, PRIZE_RESET_HOUR_ET, 0, 0);
    if (startMs > nowMs) break;
    const next = addCalendarDays(cursor.year, cursor.month, cursor.day, 7);
    const endMs = nyWallToUtcMs(next.year, next.month, next.day, PRIZE_RESET_HOUR_ET, 0, 0);
    if (prizeCycleModeForStart(startMs) === "lottery" && (!completedOnly || endMs <= nowMs)) {
      const week = lotteryWeekNumberForStart(startMs);
      out.push({
        week,
        label: `Week ${week}`,
        startMs,
        endMs,
        startIso: toIsoSec(startMs),
        endIso: toIsoSec(endMs),
        cutoffUnix: Math.floor(endMs / 1000),
        startEtLabel: formatEtTimestamp(startMs),
        endEtLabel: formatEtTimestamp(endMs),
        startUtcLabel: toUtcLabel(startMs),
        endUtcLabel: toUtcLabel(endMs),
      });
    }
    cursor = next;
  }
  return out;
}

/**
 * Deterministically map a 64-char hex SHA-256 digest to a 0-based ticket index in [0, totalTickets).
 */
export function selectLotteryTicketIndex(digestHex: string, totalTickets: number): number {
  const clean = digestHex.trim().toLowerCase();
  if (!/^[0-9a-f]{64}$/.test(clean)) {
    throw new Error(`Invalid 64-char hex digest: ${digestHex}`);
  }
  if (!Number.isInteger(totalTickets) || totalTickets <= 0) {
    throw new Error(`totalTickets must be a positive integer (got ${totalTickets})`);
  }
  return Number(BigInt(`0x${clean}`) % BigInt(totalTickets));
}

/**
 * Resolve 0..5 sequential blocks of a lottery draw (removing each winning contributor's tickets before the next block).
 * Used both for progressive live results as blocks H..H+4 mine and by `resolveSequentialBlockLottery` once all 5 exist.
 */
export function resolvePartialSequentialBlockLottery(
  entrants: readonly LotteryEntrant[],
  blocks: readonly LotteryBlockSeed[],
): LotteryDrawResult[] {
  let pool = canonicalizeLotteryEntrants(entrants).map(({ id, login, tickets }) => ({ id, login, tickets }));
  const count = Math.min(blocks.length, LOTTERY_DRAW_ORDER.length);
  const results: LotteryDrawResult[] = [];
  for (let i = 0; i < count; i++) {
    if (pool.length === 0) break;
    const slot = LOTTERY_DRAW_ORDER[i]!;
    const block = blocks[i]!;
    const remainingTickets = pool.reduce((sum, e) => sum + e.tickets, 0);
    if (remainingTickets <= 0) break;

    const winningTicket = selectLotteryTicketIndex(block.digestHex, remainingTickets);
    let cursor = 0;
    let picked: { id: number; login: string; tickets: number; rangeStart: number; rangeEnd: number } | null = null;
    for (const entry of pool) {
      const rangeStart = cursor;
      const rangeEnd = cursor + entry.tickets;
      if (winningTicket >= rangeStart && winningTicket < rangeEnd) {
        picked = { ...entry, rangeStart, rangeEnd };
        break;
      }
      cursor = rangeEnd;
    }
    if (!picked) {
      throw new Error(`Unreachable: winningTicket ${winningTicket} out of [0, ${remainingTickets})`);
    }
    results.push({
      slot,
      blockHeight: block.height,
      blockHash: block.blockHash.trim().toLowerCase(),
      digestHex: block.digestHex.trim().toLowerCase(),
      remainingEntrants: pool.length,
      remainingTickets,
      winningTicket,
      winner: picked,
    });
    // Strict max 1 prize per contributor: remove all tickets of the winning contributor before the next block.
    pool = pool.filter((e) => e.id !== picked!.id);
  }
  return results;
}

/**
 * Resolve the sequential 5-block lottery draw (flat 1M sats each across 5 sequential blocks, 5th -> 1st).
 *
 * Rules:
 * - Each contributor receives `floor(centipoints / 100)` tickets (1 full point = 1 ticket, min 1 full point).
 * - Remaining eligible entrants are ordered by numeric GitHub account ID ascending and assigned contiguous
 *   half-open ranges `[rangeStart, rangeEnd)` over `[0, remainingTickets)`.
 * - Block `H + k` (`k = 0..4`) selects `BigInt("0x" + sha256(blockHash)) % BigInt(remainingTickets)`.
 * - Strict max 1 prize per individual per week: once a contributor wins a block, ALL of their tickets are
 *   removed before the next sequential block is drawn (if fewer than 5 eligible contributors exist, remaining
 *   slots remain unawarded rather than double-awarding any individual).
 */
export function resolveSequentialBlockLottery(
  entrants: readonly LotteryEntrant[],
  blocks: readonly LotteryBlockSeed[],
): LotteryDrawResult[] {
  if (blocks.length < LOTTERY_DRAW_ORDER.length) {
    throw new Error(`Expected ${LOTTERY_DRAW_ORDER.length} sequential blocks (got ${blocks.length})`);
  }
  return resolvePartialSequentialBlockLottery(entrants, blocks);
}

export function formatEtTimestamp(ms: number): string {
  return NY_LABEL_FMT.format(new Date(ms));
}

function toIsoSec(ms: number): string {
  return new Date(ms).toISOString().replace(/\.\d{3}Z$/, "Z");
}

function toUtcLabel(ms: number): string {
  const s = toIsoSec(ms);
  return `${s.slice(0, 10)} ${s.slice(11, 16)} UTC`;
}

export function formatDurationParts(durationMs: number, suffix: string): string {
  const clamped = Math.max(0, durationMs);
  const totalMinutes = Math.floor(clamped / 60_000);
  const days = Math.floor(totalMinutes / (24 * 60));
  const hours = Math.floor((totalMinutes % (24 * 60)) / 60);
  const minutes = totalMinutes % 60;
  if (days > 0) return `${days}d ${hours}h ${suffix}`;
  if (hours > 0) return `${hours}h ${minutes}m ${suffix}`;
  return `${Math.max(1, minutes)}m ${suffix}`;
}

export function formatRemainingDuration(remainingMs: number): string {
  return formatDurationParts(remainingMs, "remaining");
}

/**
 * Compute the weekly prize cycle [startMs, endMs) anchored to Tuesdays at 9:00 AM America/New_York.
 * Before the inaugural cycle opens on Tue, Dec 15, 2026 at 9:00 AM ET, returns the inaugural
 * [Tue Dec 15 9:00 AM ET, Tue Dec 22 9:00 AM ET) window with `upcoming: true` and `prev` set to
 * [Tue Dec 8 9:00 AM ET, Tue Dec 15 9:00 AM ET).
 */
export function prizeCycleFor(nowMs: number): PrizeCycle {
  if (nowMs < INAUGURAL_CYCLE_START_MS) {
    const startMs = INAUGURAL_CYCLE_START_MS;
    const endMs = nyWallToUtcMs(2026, 12, 22, PRIZE_RESET_HOUR_ET, 0, 0);
    const prevStartMs = nyWallToUtcMs(2026, 12, 8, PRIZE_RESET_HOUR_ET, 0, 0);
    const prevEndMs = startMs;
    const untilStartMs = Math.max(0, startMs - nowMs);
    return {
      upcoming: true,
      mode: prizeCycleModeForStart(startMs),
      prevMode: prizeCycleModeForStart(prevStartMs),
      week: lotteryWeekNumberForStart(startMs),
      prevWeek: lotteryWeekNumberForStart(prevStartMs),
      startMs,
      endMs,
      startIso: new Date(startMs).toISOString(),
      endIso: new Date(endMs).toISOString(),
      startIsoSec: toIsoSec(startMs),
      endIsoSec: toIsoSec(endMs),
      startUtcLabel: toUtcLabel(startMs),
      endUtcLabel: toUtcLabel(endMs),
      startEtLabel: formatEtTimestamp(startMs),
      endEtLabel: formatEtTimestamp(endMs),
      remainingMs: endMs - startMs,
      remainingLabel: `Starts in ${formatDurationParts(untilStartMs, "").trim()}`,
      elapsedPct: 0,
      prevStartMs,
      prevEndMs,
      prevStartIso: new Date(prevStartMs).toISOString(),
      prevEndIso: new Date(prevEndMs).toISOString(),
      prevStartIsoSec: toIsoSec(prevStartMs),
      prevEndIsoSec: toIsoSec(prevEndMs),
      prevStartUtcLabel: toUtcLabel(prevStartMs),
      prevEndUtcLabel: toUtcLabel(prevEndMs),
      prevStartEtLabel: formatEtTimestamp(prevStartMs),
      prevEndEtLabel: formatEtTimestamp(prevEndMs),
    };
  }

  const p = nyWallParts(nowMs);
  const daysSinceTue = DAYS_SINCE_TUE[p.weekday] ?? 0;
  const thisTue = addCalendarDays(p.year, p.month, p.day, -daysSinceTue);
  const candidateStartMs = nyWallToUtcMs(thisTue.year, thisTue.month, thisTue.day, PRIZE_RESET_HOUR_ET, 0, 0);

  const startTue = nowMs < candidateStartMs
    ? addCalendarDays(thisTue.year, thisTue.month, thisTue.day, -7)
    : thisTue;
  const endTue = addCalendarDays(startTue.year, startTue.month, startTue.day, 7);
  const prevTue = addCalendarDays(startTue.year, startTue.month, startTue.day, -7);

  const startMs = nyWallToUtcMs(startTue.year, startTue.month, startTue.day, PRIZE_RESET_HOUR_ET, 0, 0);
  const endMs = nyWallToUtcMs(endTue.year, endTue.month, endTue.day, PRIZE_RESET_HOUR_ET, 0, 0);
  const prevStartMs = nyWallToUtcMs(prevTue.year, prevTue.month, prevTue.day, PRIZE_RESET_HOUR_ET, 0, 0);
  const prevEndMs = startMs;

  const remainingMs = Math.max(0, endMs - nowMs);
  const spanMs = Math.max(1, endMs - startMs);
  const elapsedPct = Math.max(0, Math.min(100, Math.round(((nowMs - startMs) / spanMs) * 100)));

  return {
    upcoming: false,
    mode: prizeCycleModeForStart(startMs),
    prevMode: prizeCycleModeForStart(prevStartMs),
    week: lotteryWeekNumberForStart(startMs),
    prevWeek: lotteryWeekNumberForStart(prevStartMs),
    startMs,
    endMs,
    startIso: new Date(startMs).toISOString(),
    endIso: new Date(endMs).toISOString(),
    startIsoSec: toIsoSec(startMs),
    endIsoSec: toIsoSec(endMs),
    startUtcLabel: toUtcLabel(startMs),
    endUtcLabel: toUtcLabel(endMs),
    startEtLabel: formatEtTimestamp(startMs),
    endEtLabel: formatEtTimestamp(endMs),
    remainingMs,
    remainingLabel: formatRemainingDuration(remainingMs),
    elapsedPct,
    prevStartMs,
    prevEndMs,
    prevStartIso: new Date(prevStartMs).toISOString(),
    prevEndIso: new Date(prevEndMs).toISOString(),
    prevStartIsoSec: toIsoSec(prevStartMs),
    prevEndIsoSec: toIsoSec(prevEndMs),
    prevStartUtcLabel: toUtcLabel(prevStartMs),
    prevEndUtcLabel: toUtcLabel(prevEndMs),
    prevStartEtLabel: formatEtTimestamp(prevStartMs),
    prevEndEtLabel: formatEtTimestamp(prevEndMs),
  };
}

/** Format satoshis concisely: `2_500_000` -> `"2.5M sats"`, `750_000` -> `"750k sats"`, `500` -> `"500 sats"`. */
export function formatSats(sats: number): string {
  const whole = Math.round(sats);
  const abs = Math.abs(whole);
  const sign = whole < 0 ? "-" : "";
  if (abs >= 1_000_000) {
    const m = abs / 1_000_000;
    const str = Number.isInteger(m) ? String(m) : m.toFixed(2).replace(/0+$/, "").replace(/\.$/, "");
    return `${sign}${str}M sats`;
  }
  if (abs >= 1_000) {
    const k = abs / 1_000;
    const str = Number.isInteger(k) ? String(k) : k.toFixed(1).replace(/\.0$/, "");
    return `${sign}${str}k sats`;
  }
  return `${sign}${abs.toLocaleString("en-US")} sats`;
}

/** Format satoshis as BTC with at least 2 decimal places and no trailing zeros beyond hundredths (`5_000_000` -> `"0.05 BTC"`, `1_250_000` -> `"0.0125 BTC"`). */
export function formatBtc(sats: number): string {
  const btc = sats / SATS_PER_BTC;
  const fixed8 = btc.toFixed(8);
  const trimmed = fixed8.replace(/(\.\d{2,}?)0+$/, "$1");
  return `${trimmed} BTC`;
}

/**
 * Compute the next cycle's discretionary proposal pool in satoshis when `awardedSats` (0..availablePoolSats)
 * are awarded in the current cycle and any remaining satoshis roll over to the following week.
 */
export function rolloverProposalPool(awardedSats: number, carriedInSats = 0): {
  availablePoolSats: number;
  awardedSats: number;
  carriedOutSats: number;
  nextWeekPoolSats: number;
} {
  const safeCarryIn = Math.max(0, Math.floor(carriedInSats));
  const availablePoolSats = PROPOSAL_POOL_SATS + safeCarryIn;
  const clampedAwarded = Math.max(0, Math.min(availablePoolSats, Math.floor(awardedSats)));
  const carriedOutSats = availablePoolSats - clampedAwarded;
  const nextWeekPoolSats = PROPOSAL_POOL_SATS + carriedOutSats;
  return {
    availablePoolSats,
    awardedSats: clampedAwarded,
    carriedOutSats,
    nextWeekPoolSats,
  };
}
