import { describe, expect, it } from "vitest";
import type { SnapshotLedgerEntry } from "../../checker/src/snapshot.ts";
import {
  LOTTERY_FINAL_CONFIRMATIONS,
  WEEK_2_CYCLE_END_MS,
  WEEK_2_CYCLE_START_MS,
  resolveSequentialBlockLottery,
} from "../../site/src/lib/prizes.ts";
import {
  computeCycleEntrantsFromSnapshot,
  fetchSequentialBlocksAfterCutoff,
  resolveLotteryDrawsBundle,
  sha256HexUtf8,
  type BitcoinBlockProvider,
  type EsploraBlock,
  type SnapshotInput,
} from "../ops/lottery-draw-source.ts";

function makeSyntheticChain(
  startHeight: number,
  count: number,
  startTs: number,
  opts?: { stepSec?: number; tag?: string; overrides?: Record<number, Partial<EsploraBlock>> },
): EsploraBlock[] {
  const step = opts?.stepSec ?? 600;
  const tag = opts?.tag ?? "main";
  const chain: EsploraBlock[] = [];
  let prevHash = sha256HexUtf8(`${tag}-genesis-${startHeight - 1}`);
  for (let i = 0; i < count; i++) {
    const height = startHeight + i;
    const ov = opts?.overrides?.[height];
    const id = ov?.id ?? sha256HexUtf8(`${tag}-block-${height}`);
    const block: EsploraBlock = {
      id,
      height,
      timestamp: ov?.timestamp ?? startTs + i * step,
      previousblockhash: ov?.previousblockhash ?? prevHash,
    };
    chain.push(block);
    prevHash = block.id;
  }
  return chain;
}

function makeMockProvider(
  name: string,
  chain: EsploraBlock[],
  opts?: { fail?: boolean; calls?: { count: number } },
): BitcoinBlockProvider {
  const byHeight = new Map(chain.map((b) => [b.height, b]));
  const byHash = new Map(chain.map((b) => [b.id, b]));
  const tipHeight = chain.reduce((m, b) => Math.max(m, b.height), 0);
  const bump = () => {
    if (opts?.calls) opts.calls.count += 1;
    if (opts?.fail) throw new Error(`${name} unreachable`);
  };
  return {
    name,
    async getTipHeight() {
      bump();
      return tipHeight;
    },
    async getBlocksPage(startHeight?: number) {
      bump();
      const top = startHeight ?? tipHeight;
      const out: EsploraBlock[] = [];
      for (let h = top; h >= 0 && out.length < 10; h--) {
        const b = byHeight.get(h);
        if (b) out.push(b);
      }
      return out;
    },
    async getBlockHashAtHeight(height: number) {
      bump();
      return byHeight.get(height)?.id ?? null;
    },
    async getBlockByHash(hash: string) {
      bump();
      return byHash.get(hash.toLowerCase()) ?? null;
    },
  };
}

function makeSnapshot(generatedAt: string, entries: SnapshotLedgerEntry[]): SnapshotInput {
  return {
    generated_at: generatedAt,
    ledger_max_seq: entries.reduce<number | null>((m, e) => (m === null || e.seq > m ? e.seq : m), null),
    people: [
      { id: 100, login: "alice", tier: "T2" },
      { id: 200, login: "bob", tier: "T1" },
      { id: 300, login: "carol", tier: "T1" },
      { id: 400, login: "dave", tier: "T1" },
      { id: 500, login: "erin", tier: "T1" },
      { id: 600, login: "frank", tier: "T0" },
      { id: 700, login: "owner-unranked", tier: "T3" },
    ],
    ledger: entries,
  };
}

const mkEntry = (
  seq: number,
  person: number,
  centipoints: number,
  event: string,
  subject: string,
  at: string,
  reverses: number | null = null,
): SnapshotLedgerEntry => ({
  seq,
  person,
  centipoints,
  event,
  subject,
  policy_version: "points-12",
  at,
  agent: null,
  reverses,
});

describe("lottery-draw-source: entrant computation, freezing, and Bitcoin block verification", () => {
  const cutoffUnix = Math.floor(WEEK_2_CYCLE_END_MS / 1000); // 2026-12-29T14:00:00Z

  it("computes canonical Week 2 entrants matching prizeStandings (unranked/T0 excluded, first-paid attribution, sorted by ID asc)", () => {
    const snap = makeSnapshot("2026-12-29T14:05:00Z", [
      // Week 1 finding + Week 2 clawback -> attributes to Week 1, must NOT deduct from Week 2
      mkEntry(1, 100, 1000, "finding-accepted", "FND-000001", "2026-12-18T12:00:00Z"),
      mkEntry(2, 100, -1000, "reconcile-adjust", "FND-000001", "2026-12-24T12:00:00Z", 1),
      // Week 2 legitimate points
      mkEntry(3, 300, 1550, "finding-accepted", "FND-000002", "2026-12-23T10:00:00Z"), // 15 tickets
      mkEntry(4, 100, 2075, "review-matched", "FND-000002", "2026-12-24T10:00:00Z"), // 20 tickets
      mkEntry(5, 200, 99, "null-result-accepted", "GRV-000001", "2026-12-25T10:00:00Z"), // <1 pt -> excluded
      mkEntry(6, 600, 5000, "finding-accepted", "FND-000003", "2026-12-25T10:00:00Z"), // T0 -> excluded
      mkEntry(7, 700, 5000, "finding-accepted", "FND-000004", "2026-12-25T10:00:00Z"), // unranked -> excluded
      // Week 3 entry at exact cutoff (14:00:00Z) -> outside half-open [start, end)
      mkEntry(8, 400, 1000, "finding-accepted", "FND-000005", "2026-12-29T14:00:00Z"),
    ]);

    const res = computeCycleEntrantsFromSnapshot(snap, new Set([700]), WEEK_2_CYCLE_START_MS, WEEK_2_CYCLE_END_MS);
    expect(res.entrantsFrozen).toBe(true);
    expect(res.totalTickets).toBe(35);
    expect(res.ledgerMaxSeq).toBe(8);
    expect(res.entrants).toEqual([
      { id: 100, login: "alice", centipoints: 2075, tickets: 20 },
      { id: 300, login: "carol", centipoints: 1550, tickets: 15 },
    ]);
    expect(res.entrantsSha256).toMatch(/^[0-9a-f]{64}$/);
  });

  it("discovers exact boundary block H and progressive blocks H..H+4 with dual-provider verification", async () => {
    // Blocks 982100..982120 where 982112 is the first block with timestamp >= cutoffUnix (even with a non-monotonic later block)
    const chain = makeSyntheticChain(982_100, 15, cutoffUnix - 12 * 600 - 120, {
      overrides: {
        // 982111 is 120s before cutoff; 982112 is 480s after cutoff; 982113 has a slightly earlier timestamp than 982112 (Bitcoin consensus allows this)
        982_111: { timestamp: cutoffUnix - 120 },
        982_112: { timestamp: cutoffUnix + 480 },
        982_113: { timestamp: cutoffUnix + 420 },
        982_114: { timestamp: cutoffUnix + 1080 },
      },
    });
    const mempool = makeMockProvider("mempool.space", chain);
    const blockstream = makeMockProvider("blockstream.info", chain);

    const out = await fetchSequentialBlocksAfterCutoff(cutoffUnix, [mempool, blockstream], "2026-12-29T14:25:00Z");
    expect(out.blockSources).toEqual(["mempool.space", "blockstream.info"]);
    expect(out.boundaryPrevBlock?.height).toBe(982_111);
    expect(out.blocks.map((b) => b.height)).toEqual([982_112, 982_113, 982_114]);
    expect(out.blocks[0]!.confirmations).toBe(3);
    expect(out.blocks[2]!.confirmations).toBe(1);
    expect(out.blocks[0]!.digestHex).toBe(sha256HexUtf8(out.blocks[0]!.blockHash));
  });

  it("handles awaiting-blocks before H mines, binary search days later, provider failover, and reorg disagreement", async () => {
    // 1. Before block H mines
    const preChain = makeSyntheticChain(982_100, 12, cutoffUnix - 12 * 600 - 300);
    const awaiting = await fetchSequentialBlocksAfterCutoff(
      cutoffUnix,
      [makeMockProvider("mempool.space", preChain)],
      "2026-12-29T14:02:00Z",
    );
    expect(awaiting.blocks).toEqual([]);
    expect(awaiting.tipHeight).toBe(982_111);

    // 2. Cold rebuild 48 hours after cutoff (binary search path across 520 blocks; 982020 is 50s before cutoff, 982021 is 550s after)
    const longChain = makeSyntheticChain(981_800, 520, cutoffUnix - 220 * 600 - 50);
    const far = await fetchSequentialBlocksAfterCutoff(
      cutoffUnix,
      [makeMockProvider("mempool.space", longChain), makeMockProvider("blockstream.info", longChain)],
      "2026-12-31T14:00:00Z",
    );
    expect(far.boundaryPrevBlock?.height).toBe(982_020);
    expect(far.blocks.map((b) => b.height)).toEqual([982_021, 982_022, 982_023, 982_024, 982_025]);
    expect(far.blockSources).toEqual(["mempool.space", "blockstream.info"]);

    // 3. Primary fails -> falls back to secondary
    const failover = await fetchSequentialBlocksAfterCutoff(
      cutoffUnix,
      [makeMockProvider("mempool.space", longChain, { fail: true }), makeMockProvider("blockstream.info", longChain)],
      "2026-12-31T14:00:00Z",
    );
    expect(failover.blocks).toHaveLength(5);
    expect(failover.blockSources).toEqual(["blockstream.info"]);
    expect(failover.annotations.some((a) => a.includes("mempool.space"))).toBe(true);

    // 4. Secondary disagrees at tip (height 982023) -> trims divergent suffix to confirmed matching prefix
    const forkedChain = makeSyntheticChain(982_000, 26, cutoffUnix - 20 * 600 - 50);
    const altChain = forkedChain.map((b) =>
      b.height >= 982_023 ? { ...b, id: sha256HexUtf8(`alt-fork-${b.height}`) } : b,
    );
    const reorg = await fetchSequentialBlocksAfterCutoff(
      cutoffUnix,
      [makeMockProvider("mempool.space", forkedChain), makeMockProvider("blockstream.info", altChain)],
      "2026-12-29T14:40:00Z",
    );
    expect(reorg.blocks.map((b) => b.height)).toEqual([982_021, 982_022]);
    expect(reorg.annotations.some((a) => a.includes("disagreed"))).toBe(true);
  });

  it("freezes entrants at cutoff, preserves them across later snapshot drift, and skips API calls once finalized", async () => {
    const entries = [
      mkEntry(1, 100, 1000, "finding-accepted", "FND-1", "2026-12-23T12:00:00Z"),
      mkEntry(2, 200, 800, "finding-accepted", "FND-2", "2026-12-24T12:00:00Z"),
      mkEntry(3, 300, 600, "finding-accepted", "FND-3", "2026-12-25T12:00:00Z"),
      mkEntry(4, 400, 400, "finding-accepted", "FND-4", "2026-12-26T12:00:00Z"),
      mkEntry(5, 500, 200, "finding-accepted", "FND-5", "2026-12-27T12:00:00Z"),
    ];

    // Pre-cutoff: zero external calls, status pending-cutoff
    const preCalls = { count: 0 };
    const preChain = makeSyntheticChain(982_100, 10, cutoffUnix - 5000);
    const preSnap = makeSnapshot("2026-12-28T20:00:00Z", entries);
    const preOut = await resolveLotteryDrawsBundle({
      nowMs: Date.parse("2026-12-28T20:00:00Z"),
      snapshot: preSnap,
      unrankedIds: new Set([700]),
      policyVersion: "points-12",
      committedDraws: new Map(),
      lastGoodBundle: null,
      providers: [makeMockProvider("mempool.space", preChain, { calls: preCalls })],
    });
    expect(preCalls.count).toBe(0);
    const preWeek2 = preOut.bundle.draws["2026-12-22T14:00:00Z"]!;
    expect(preWeek2.status).toBe("pending-cutoff");
    expect(preWeek2.entrantsFrozen).toBe(false);
    expect(preWeek2.totalTickets).toBe(30);

    // Post-cutoff with 2 blocks mined (982112 is 100s before cutoff; 982113 & 982114 are after cutoff)
    const partialChain = makeSyntheticChain(982_100, 15, cutoffUnix - 12 * 600 - 100);
    const postSnap1 = makeSnapshot("2026-12-29T14:25:00Z", entries);
    const post1 = await resolveLotteryDrawsBundle({
      nowMs: Date.parse("2026-12-29T14:25:00Z"),
      snapshot: postSnap1,
      unrankedIds: new Set([700]),
      policyVersion: "points-12",
      committedDraws: new Map(),
      lastGoodBundle: preOut.bundle,
      providers: [makeMockProvider("mempool.space", partialChain)],
    });
    const w2Partial = post1.bundle.draws["2026-12-22T14:00:00Z"]!;
    expect(w2Partial.entrantsFrozen).toBe(true);
    expect(w2Partial.status).toBe("drawing");
    expect(w2Partial.blocks).toHaveLength(2);
    expect(w2Partial.draws).toHaveLength(2);
    expect(w2Partial.finalized).toBe(false);

    // Later run with a mutated snapshot (late reversal on FND-1) AND 5 blocks with >= 6 confirmations:
    // MUST preserve the frozen entrants from post1 verbatim, and finalize!
    const mutatedSnap = makeSnapshot("2026-12-29T16:30:00Z", [
      ...entries,
      mkEntry(99, 100, -1000, "reconcile-adjust", "FND-1", "2026-12-29T16:00:00Z", 1),
    ]);
    const finalChain = makeSyntheticChain(982_100, 13 + 5 + LOTTERY_FINAL_CONFIRMATIONS, cutoffUnix - 12 * 600 - 100);
    const post2 = await resolveLotteryDrawsBundle({
      nowMs: Date.parse("2026-12-29T16:30:00Z"),
      snapshot: mutatedSnap,
      unrankedIds: new Set([700]),
      policyVersion: "points-12",
      committedDraws: new Map(),
      lastGoodBundle: post1.bundle,
      providers: [
        makeMockProvider("mempool.space", finalChain),
        makeMockProvider("blockstream.info", finalChain),
      ],
    });
    const w2Final = post2.bundle.draws["2026-12-22T14:00:00Z"]!;
    expect(w2Final.entrantsSha256).toBe(w2Partial.entrantsSha256);
    expect(w2Final.totalTickets).toBe(30); // Alice's late clawback did NOT mutate frozen Week 2 pool
    expect(w2Final.status).toBe("complete");
    expect(w2Final.finalized).toBe(true);
    expect(w2Final.draws).toEqual(resolveSequentialBlockLottery(w2Final.entrants, w2Final.blocks));

    // Subsequent build after finalization: ZERO explorer API calls!
    const post3Calls = { count: 0 };
    const post3 = await resolveLotteryDrawsBundle({
      nowMs: Date.parse("2026-12-30T10:00:00Z"),
      snapshot: mutatedSnap,
      unrankedIds: new Set([700]),
      policyVersion: "points-12",
      committedDraws: new Map(),
      lastGoodBundle: post2.bundle,
      providers: [makeMockProvider("mempool.space", finalChain, { calls: post3Calls })],
    });
    expect(post3Calls.count).toBe(0);
    expect(post3.bundle.draws["2026-12-22T14:00:00Z"]!.draws).toEqual(w2Final.draws);
  });
});
