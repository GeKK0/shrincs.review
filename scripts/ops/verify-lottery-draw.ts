#!/usr/bin/env bun
/**
 * Public, deterministic, independently auditable sequential 5-block lottery verifier, for every lottery week.
 *
 * Rules (matching https://shrincs.review/prizes/ and site/src/lib/prizes.ts):
 * - Cycle window: one prize week, Tuesday 9:00 AM ET to Tuesday 9:00 AM ET. Week 2 is
 *   Tue Dec 22, 2026 9:00 AM ET (2026-12-22T14:00:00Z) -> Tue Dec 29, 2026 9:00 AM ET (2026-12-29T14:00:00Z).
 *   Week 3 and later weeks follow the same rules.
 * - Tickets: `floor(week_points)` = `floor(centipoints / 100)` (1 full point = 1 ticket; minimum 1 full point).
 * - Draw order: 5 sequential Bitcoin mainnet blocks H..H+4 (where H is the first mainnet block with header
 *   timestamp at or after the week's end; 2026-12-29T14:00:00Z for Week 2), flat 1,000,000 sats (0.01 BTC) per place:
 *     Block H   -> 5th place: 1,000,000 sats (0.01 BTC)
 *     Block H+1 -> 4th place: 1,000,000 sats (0.01 BTC)
 *     Block H+2 -> 3rd place: 1,000,000 sats (0.01 BTC)
 *     Block H+3 -> 2nd place: 1,000,000 sats (0.01 BTC)
 *     Block H+4 -> 1st place: 1,000,000 sats (0.01 BTC)
 * - Strict max 1 prize per individual per week: once a contributor wins a block, ALL of their tickets are
 *   removed from the pool before the next block is drawn.
 * - At each block, remaining eligible entrants are sorted by numeric GitHub account ID ascending and assigned
 *   contiguous ranges [rangeStart, rangeEnd) over [0, remainingTickets).
 * - Winning ticket index = BigInt("0x" + SHA-256(block_hash_lowercase_hex)) % BigInt(remainingTickets).
 *
 * Usage:
 *   bun scripts/ops/verify-lottery-draw.ts \
 *     --entrants <entrants.json> \
 *     --start-height <H> \
 *     --blocks <hashH,hashH+1,hashH+2,hashH+3,hashH+4> \
 *     [--json]
 *
 * Where <entrants.json> is a JSON array of `{ id: number, login: string, centipoints: number }`
 * (or `{ id, login, points }`), exported from the frozen cutoff snapshot (excluding governance/unranked.yaml).
 */
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import {
  LOTTERY_DRAW_ORDER,
  formatBtc,
  formatSats,
  resolveSequentialBlockLottery,
  type LotteryBlockSeed,
  type LotteryEntrant,
} from "../../site/src/lib/prizes.ts";

interface RawEntrant {
  id: number;
  login: string;
  centipoints?: number;
  points?: number;
}

export function sha256BlockHash(blockHash: string): string {
  const clean = blockHash.trim().toLowerCase();
  if (!/^[0-9a-f]{64}$/.test(clean)) {
    throw new Error(`Invalid Bitcoin block hash (expected 64 lowercase hex chars): ${blockHash}`);
  }
  return createHash("sha256").update(clean, "utf8").digest("hex");
}

function parseArg(argv: string[], flag: string): string | undefined {
  const idx = argv.indexOf(flag);
  return idx >= 0 ? argv[idx + 1] : undefined;
}

function main(argv: string[]): number {
  const entrantsPath = parseArg(argv, "--entrants");
  const blocksRaw = parseArg(argv, "--blocks");
  const startHeightRaw = parseArg(argv, "--start-height");
  const asJson = argv.includes("--json");

  if (!entrantsPath || !blocksRaw || !startHeightRaw) {
    console.error(
      "Usage: bun scripts/ops/verify-lottery-draw.ts --entrants <entrants.json> --start-height <H> --blocks <h0,h1,h2,h3,h4> [--json]",
    );
    return 2;
  }

  const startHeight = Number.parseInt(startHeightRaw, 10);
  if (!Number.isInteger(startHeight) || startHeight < 0) {
    console.error(`Invalid --start-height: ${startHeightRaw}`);
    return 2;
  }

  const blockHashes = blocksRaw
    .split(",")
    .map((s) => s.trim().toLowerCase())
    .filter(Boolean);
  if (blockHashes.length !== LOTTERY_DRAW_ORDER.length) {
    console.error(`Expected exactly ${LOTTERY_DRAW_ORDER.length} comma-separated block hashes (got ${blockHashes.length}).`);
    return 2;
  }

  const blocks: LotteryBlockSeed[] = blockHashes.map((blockHash, offset) => ({
    height: startHeight + offset,
    blockHash,
    digestHex: sha256BlockHash(blockHash),
  }));

  const raw = JSON.parse(readFileSync(entrantsPath, "utf8")) as RawEntrant[];
  const entrants: LotteryEntrant[] = raw.map((e) => ({
    id: e.id,
    login: e.login,
    centipoints: e.centipoints !== undefined ? e.centipoints : Math.round((e.points ?? 0) * 100),
  }));

  const results = resolveSequentialBlockLottery(entrants, blocks);

  if (asJson) {
    console.log(JSON.stringify({ startHeight, blocks, results }, null, 2));
    return 0;
  }

  console.log(`Sequential 5-Block Lottery Verification (Blocks ${startHeight}..${startHeight + 4})`);
  console.log("Rule: 1 full point = 1 ticket (floor); sorted by numeric GitHub ID asc; SHA-256(block_hash) mod remaining_tickets; max 1 prize/person.\n");
  for (const r of results) {
    console.log(
      `Draw #${r.slot.draw} | Block ${r.blockHeight} | ${r.slot.place.padEnd(9)} | ${formatSats(r.slot.sats).padStart(10)} (${formatBtc(r.slot.sats)})` +
        ` -> @${r.winner.login} (ID ${r.winner.id})`,
    );
    console.log(
      `   block_hash=${r.blockHash}`,
    );
    console.log(
      `   sha256=${r.digestHex} | ticket=${r.winningTicket} / ${r.remainingTickets} (${r.remainingEntrants} entrants) | owner_range=[${r.winner.rangeStart}, ${r.winner.rangeEnd})`,
    );
  }
  return 0;
}

if (import.meta.main) {
  process.exit(main(process.argv.slice(2)));
}
