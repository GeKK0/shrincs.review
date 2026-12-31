import { createHash } from "node:crypto";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { runInNewContext } from "node:vm";
import { describe, expect, it, vi } from "vitest";
import { emptySnapshot, type SnapshotLedgerEntry } from "@shrincs/checker";
import { emptyRepo } from "../../checker/test/fixtures.ts";
import { writePreloadedRepo } from "../src/lib/preload.ts";
import {
  INAUGURAL_CYCLE_START_MS,
  LEADERBOARD_POOL_SATS,
  LOTTERY_DRAW_ORDER,
  LOTTERY_WINNERS_COUNT,
  PROPOSAL_POOL_SATS,
  SATS_PER_BTC,
  TOP_FIVE_PRIZES_SATS,
  WEEK_2_CYCLE_END_MS,
  WEEK_2_CYCLE_START_MS,
  WEEKLY_PRIZE_POOL_SATS,
  canonicalizeLotteryEntrants,
  formatBtc,
  formatSats,
  formatTicketShare,
  lotteryCyclesAsOf,
  lotteryTicketsForCentipoints,
  lotteryWeekNumberForStart,
  prizeCycleFor,
  prizeCycleModeForStart,
  resolvePartialSequentialBlockLottery,
  resolveSequentialBlockLottery,
  rolloverProposalPool,
  selectLotteryTicketIndex,
  serializeCanonicalEntrantsJson,
} from "../src/lib/prizes.ts";

describe("weekly 0.10 BTC (10M sats) prize schedule & rolling Tuesday 9:00 AM ET reset", () => {
  it("sums the flat Top 5 (5 × 1M sats = 5M sats / 0.05 BTC) and 5M sats (0.05 BTC) proposal pool to 10M sats (0.10 BTC), rolling unused sats to next week", () => {
    expect(TOP_FIVE_PRIZES_SATS).toEqual([1_000_000, 1_000_000, 1_000_000, 1_000_000, 1_000_000]);
    expect(TOP_FIVE_PRIZES_SATS.reduce((s, v) => s + v, 0)).toBe(LEADERBOARD_POOL_SATS);
    expect(LEADERBOARD_POOL_SATS).toBe(5_000_000);
    expect(PROPOSAL_POOL_SATS).toBe(5_000_000);
    expect(LEADERBOARD_POOL_SATS + PROPOSAL_POOL_SATS).toBe(WEEKLY_PRIZE_POOL_SATS);
    expect(WEEKLY_PRIZE_POOL_SATS / SATS_PER_BTC).toBe(0.1);

    expect(TOP_FIVE_PRIZES_SATS.map(formatSats)).toEqual(["1M sats", "1M sats", "1M sats", "1M sats", "1M sats"]);
    expect(formatBtc(WEEKLY_PRIZE_POOL_SATS)).toBe("0.10 BTC");
    expect(formatBtc(LEADERBOARD_POOL_SATS)).toBe("0.05 BTC");
    expect(formatBtc(1_000_000)).toBe("0.01 BTC");
    expect(formatBtc(2_500_000)).toBe("0.025 BTC");
    expect(formatBtc(1_250_000)).toBe("0.0125 BTC");

    // Full 5M sats discretionary proposal pool awarded -> 0 carried over, next week resets to 5M sats
    expect(rolloverProposalPool(5_000_000)).toEqual({
      availablePoolSats: 5_000_000,
      awardedSats: 5_000_000,
      carriedOutSats: 0,
      nextWeekPoolSats: 5_000_000,
    });

    // 1.8M sats awarded -> 3.2M sats carries forward so next week has 8.2M sats (0.082 BTC)
    expect(rolloverProposalPool(1_800_000)).toEqual({
      availablePoolSats: 5_000_000,
      awardedSats: 1_800_000,
      carriedOutSats: 3_200_000,
      nextWeekPoolSats: 8_200_000,
    });

    // Multi-week accumulation: 3.2M carried in (8.2M available), 4.2M awarded -> 4M carried out -> next week has 9M sats
    expect(rolloverProposalPool(4_200_000, 3_200_000)).toEqual({
      availablePoolSats: 8_200_000,
      awardedSats: 4_200_000,
      carriedOutSats: 4_000_000,
      nextWeekPoolSats: 9_000_000,
    });
  });

  it("opens Week 1 on Tue Dec 15, 2026 at 9:00 AM ET -> Tue Dec 22, 2026 at 9:00 AM ET and rolls every Tuesday at 9:00 AM ET across EST and EDT", () => {
    expect(new Date(INAUGURAL_CYCLE_START_MS).toISOString()).toBe("2026-12-15T14:00:00.000Z");

    // Before Tue Dec 15, 2026 9:00 AM EST (e.g. Mon Dec 14, 2026 10:00 PM EST = 2026-12-15T03:00:00Z): upcoming Week 1
    const preLaunch = prizeCycleFor(Date.parse("2026-12-15T03:00:00.000Z"));
    expect(preLaunch.upcoming).toBe(true);
    expect(preLaunch.startIso).toBe("2026-12-15T14:00:00.000Z");
    expect(preLaunch.endIso).toBe("2026-12-22T14:00:00.000Z");
    expect(preLaunch.remainingLabel).toBe("Starts in 11h 0m");

    // Exact Tue Dec 15, 2026 9:00 AM EST (2026-12-15T14:00:00Z): Week 1 is live for 7 days until Tue Dec 22 9:00 AM EST
    const week1Start = prizeCycleFor(Date.parse("2026-12-15T14:00:00.000Z"));
    expect(week1Start.upcoming).toBe(false);
    expect(week1Start.startIso).toBe("2026-12-15T14:00:00.000Z");
    expect(week1Start.endIso).toBe("2026-12-22T14:00:00.000Z");
    expect(week1Start.remainingLabel).toBe("7d 0h remaining");

    // 1 minute before Tue Dec 22, 2026 9:00 AM EST (2026-12-22T13:59:00Z)
    const beforeWeek2 = prizeCycleFor(Date.parse("2026-12-22T13:59:00.000Z"));
    expect(beforeWeek2.startIso).toBe("2026-12-15T14:00:00.000Z");
    expect(beforeWeek2.endIso).toBe("2026-12-22T14:00:00.000Z");
    expect(beforeWeek2.remainingLabel).toBe("1m remaining");

    // Exact Tue Dec 22, 2026 9:00 AM EST (2026-12-22T14:00:00Z): rolls cleanly to Dec 22 -> Dec 29 (Week 2 lottery)
    const week2Start = prizeCycleFor(Date.parse("2026-12-22T14:00:00.000Z"));
    expect(week2Start.startIso).toBe("2026-12-22T14:00:00.000Z");
    expect(week2Start.endIso).toBe("2026-12-29T14:00:00.000Z");
    expect(week2Start.prevStartIso).toBe("2026-12-15T14:00:00.000Z");
    expect(week2Start.prevEndIso).toBe("2026-12-22T14:00:00.000Z");
    expect(week2Start.mode).toBe("lottery");
    expect(week2Start.prevMode).toBe("top5");
    expect([week2Start.week, week2Start.prevWeek]).toEqual([2, 1]);

    // Week 1 & pre-launch are top5; Week 3 is another lottery like Week 2, and so is every later week
    expect(preLaunch.mode).toBe("top5");
    expect(week1Start.mode).toBe("top5");
    const week3Start = prizeCycleFor(Date.parse("2026-12-29T14:00:00.000Z"));
    expect(week3Start.mode).toBe("lottery");
    expect(week3Start.prevMode).toBe("lottery");
    expect([week3Start.week, week3Start.prevWeek]).toEqual([3, 2]);
    expect(week3Start.endIso).toBe("2027-01-05T14:00:00.000Z");
    const week4Start = prizeCycleFor(Date.parse("2027-01-05T14:00:00.000Z"));
    expect(week4Start.mode).toBe("lottery");
    expect(week4Start.prevMode).toBe("lottery");
    expect([week4Start.week, week4Start.prevWeek]).toEqual([4, 3]);
    expect([week1Start.week, week1Start.prevWeek]).toEqual([1, 0]);
    // Week numbers hold across the change to summer time (a 167-hour week): Tue Jul 13, 2027 9:00 AM EDT opens Week 31
    expect(lotteryWeekNumberForStart(Date.parse("2027-07-13T13:00:00.000Z"))).toBe(31);

    // Summer EDT (UTC-4): Tuesday Jul 13, 2027 9:00 AM EDT = 2027-07-13T13:00:00Z
    const summerBefore = prizeCycleFor(Date.parse("2027-07-13T12:45:00.000Z"));
    expect(summerBefore.startIso).toBe("2027-07-06T13:00:00.000Z");
    expect(summerBefore.endIso).toBe("2027-07-13T13:00:00.000Z");

    const summerAfter = prizeCycleFor(Date.parse("2027-07-13T13:00:00.000Z"));
    expect(summerAfter.startIso).toBe("2027-07-13T13:00:00.000Z");
    expect(summerAfter.endIso).toBe("2027-07-20T13:00:00.000Z");
  });

  it("computes Week 2 5-block sequential lottery (flat 1M sats each, max 1 prize/person), whole-point tickets, and ticket share labels", () => {
    expect(LOTTERY_WINNERS_COUNT).toBe(5);
    expect(LOTTERY_DRAW_ORDER.map((s) => ({ draw: s.draw, offset: s.blockOffset, rank: s.rank, sats: s.sats }))).toEqual([
      { draw: 1, offset: 0, rank: 5, sats: 1_000_000 },
      { draw: 2, offset: 1, rank: 4, sats: 1_000_000 },
      { draw: 3, offset: 2, rank: 3, sats: 1_000_000 },
      { draw: 4, offset: 3, rank: 2, sats: 1_000_000 },
      { draw: 5, offset: 4, rank: 1, sats: 1_000_000 },
    ]);
    expect(LOTTERY_DRAW_ORDER.reduce((sum, s) => sum + s.sats, 0)).toBe(LEADERBOARD_POOL_SATS);
    expect(new Date(WEEK_2_CYCLE_START_MS).toISOString()).toBe("2026-12-22T14:00:00.000Z");
    expect(new Date(WEEK_2_CYCLE_END_MS).toISOString()).toBe("2026-12-29T14:00:00.000Z");

    expect(prizeCycleModeForStart(INAUGURAL_CYCLE_START_MS)).toBe("top5");
    expect(prizeCycleModeForStart(WEEK_2_CYCLE_START_MS)).toBe("lottery");
    expect(prizeCycleModeForStart(WEEK_2_CYCLE_END_MS)).toBe("lottery");
    expect(prizeCycleModeForStart(WEEK_2_CYCLE_START_MS - 1)).toBe("top5");

    // 1 full point (100 centipoints) = 1 ticket, floored, minimum 1 full point
    expect(lotteryTicketsForCentipoints(-500)).toBe(0);
    expect(lotteryTicketsForCentipoints(0)).toBe(0);
    expect(lotteryTicketsForCentipoints(99)).toBe(0);
    expect(lotteryTicketsForCentipoints(100)).toBe(1);
    expect(lotteryTicketsForCentipoints(199)).toBe(1);
    expect(lotteryTicketsForCentipoints(26025)).toBe(260);
    expect(lotteryTicketsForCentipoints(Number.NaN)).toBe(0);

    // Ticket share formatting
    expect(formatTicketShare(0, 0)).toBe("—");
    expect(formatTicketShare(0, 1000)).toBe("—");
    expect(formatTicketShare(500, 1000)).toBe("50.0%");
    expect(formatTicketShare(173, 10_000)).toBe("1.73%");
    expect(formatTicketShare(1, 15_000)).toBe("<0.1%");

    // Deterministic 5-block sequential draw: 5th -> 1st, max 1 prize per contributor, whale removed once drawn
    const mkBlock = (height: number, hexDigit: string) => {
      const blockHash = hexDigit.repeat(64);
      const digestHex = createHash("sha256").update(blockHash, "utf8").digest("hex");
      return { height, blockHash, digestHex };
    };
    const blocks = [
      mkBlock(930_000, "0"),
      mkBlock(930_001, "1"),
      mkBlock(930_002, "2"),
      mkBlock(930_003, "3"),
      mkBlock(930_004, "4"),
    ];
    const entrants = [
      { id: 300, login: "carol", centipoints: 500 }, // 5 tickets
      { id: 100, login: "whale", centipoints: 1_000_000 }, // 10,000 tickets (id asc -> range [0, 10000))
      { id: 200, login: "bob", centipoints: 400 }, // 4 tickets
      { id: 400, login: "dave", centipoints: 300 }, // 3 tickets
      { id: 500, login: "erin", centipoints: 200 }, // 2 tickets
      { id: 600, login: "frank", centipoints: 100 }, // 1 ticket
      { id: 700, login: "sub-one", centipoints: 99 }, // 0 tickets -> excluded
    ];
    const results = resolveSequentialBlockLottery(entrants, blocks);
    expect(results).toHaveLength(5);
    expect(results.map((r) => r.slot.rank)).toEqual([5, 4, 3, 2, 1]);
    expect(results.map((r) => r.slot.sats)).toEqual([1_000_000, 1_000_000, 1_000_000, 1_000_000, 1_000_000]);
    expect(results.map((r) => r.blockHeight)).toEqual([930_000, 930_001, 930_002, 930_003, 930_004]);

    // Every winner is unique (strict max 1 prize per individual) and sub-one (<1 pt) never enters
    const winnerIds = results.map((r) => r.winner.id);
    expect(new Set(winnerIds).size).toBe(5);
    expect(winnerIds).not.toContain(700);

    // Whale (10,000 / 10,015 tickets) wins Draw #1 (5th place, 1M sats) and is removed from Draws #2..#5
    expect(results[0]!.winner.id).toBe(100);
    expect(results[0]!.remainingTickets).toBe(10_015);
    expect(results[1]!.remainingTickets).toBe(15);
    expect(results.slice(1).map((r) => r.winner.id)).not.toContain(100);

    // Independently verify each draw's ticket index formula
    for (const r of results) {
      expect(r.winningTicket).toBe(selectLotteryTicketIndex(r.digestHex, r.remainingTickets));
      expect(r.winningTicket).toBeGreaterThanOrEqual(r.winner.rangeStart);
      expect(r.winningTicket).toBeLessThan(r.winner.rangeEnd);
    }

    // Fewer than 5 eligible entrants: strictly max 1 prize per person (stops after 2 draws)
    const twoEntrants = [
      { id: 10, login: "a", centipoints: 500 },
      { id: 20, login: "b", centipoints: 500 },
    ];
    const shortResults = resolveSequentialBlockLottery(twoEntrants, blocks);
    expect(shortResults).toHaveLength(2);
    expect(new Set(shortResults.map((r) => r.winner.id)).size).toBe(2);
    expect(shortResults.map((r) => r.slot.rank)).toEqual([5, 4]);

    // Partial progressive draw resolution (0, 2, 5 blocks) matches full 5-block prefix identically
    expect(resolvePartialSequentialBlockLottery(entrants, [])).toEqual([]);
    expect(resolvePartialSequentialBlockLottery(entrants, blocks.slice(0, 2))).toEqual(results.slice(0, 2));
    expect(resolvePartialSequentialBlockLottery(entrants, blocks)).toEqual(results);

    // Canonical entrant sorting & deterministic JSON serialization
    const canon = canonicalizeLotteryEntrants(entrants);
    expect(canon.map((e) => e.id)).toEqual([100, 200, 300, 400, 500, 600]);
    expect(serializeCanonicalEntrantsJson(canon).endsWith("\n")).toBe(true);

    // Lottery cycle enumeration before, during, and after Week 2
    expect(lotteryCyclesAsOf(Date.parse("2026-12-20T00:00:00Z"))).toEqual([]);
    expect(lotteryCyclesAsOf(Date.parse("2026-12-25T00:00:00Z")).map((c) => c.week)).toEqual([2]);
    expect(lotteryCyclesAsOf(Date.parse("2026-12-25T00:00:00Z"), { completedOnly: true })).toEqual([]);
    expect(lotteryCyclesAsOf(Date.parse("2026-12-29T14:00:00Z"), { completedOnly: true }).map((c) => c.week)).toEqual([2]);
  });
});

describe("prizeStandings() first-paid attribution across reconcile-adjust, reversals, and re-posts (#50833)", () => {
  it("keeps prior-week clawbacks and re-posts out of the current week while reflecting same-week net adjustments", async () => {
    const dir = mkdtempSync(join(tmpdir(), "prize-attribution-"));
    try {
      const week1 = prizeCycleFor(Date.parse("2026-12-18T12:00:00.000Z")); // Tue Dec 15 14:00Z -> Tue Dec 22 14:00Z
      const week2 = prizeCycleFor(Date.parse("2026-12-25T12:00:00.000Z")); // Tue Dec 22 14:00Z -> Tue Dec 29 14:00Z
      const nowIso = "2026-12-26T12:00:00.000Z";
      const s = emptySnapshot(nowIso);

      const alice = 20101;
      const bob = 20102;
      const carol = 20103;
      const dave = 20104;

      const row = (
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

      s.people = [
        { id: alice, tier: "T2", login: "alice-prize" } as never,
        { id: bob, tier: "T2", login: "bob-prize" } as never,
        { id: carol, tier: "T2", login: "carol-prize" } as never,
        { id: dave, tier: "T2", login: "dave-prize" } as never,
      ];

      s.ledger = [
        // (a) Alice: earned 2000 cp in Week 1, fully clawed back by reconcile-adjust in Week 2 (like #116830),
        //     plus legitimate +350 cp first-time award in Week 2. Week 2 MUST show +350 cp (not -1650 / excluded).
        row(1, alice, 2000, "null-result-accepted", "GRV-100001", "2026-12-16T15:00:00Z"),
        row(2, alice, -2000, "reconcile-adjust", "GRV-100001", "2026-12-23T16:00:00Z", 1),
        row(3, alice, 350, "finding-accepted", "FND-200001", "2026-12-24T10:00:00Z"),

        // (b) Bob: earned 1000 cp in Week 2, then repriced in Week 2 via reconcile-adjust (-1000) + fresh entry (+600).
        //     Week 2 MUST reflect net +600 cp.
        row(4, bob, 1000, "finding-accepted", "FND-200002", "2026-12-23T10:00:00Z"),
        row(5, bob, -1000, "reconcile-adjust", "FND-200002", "2026-12-24T12:00:00Z", 4),
        row(6, bob, 600, "finding-accepted", "FND-200002", "2026-12-24T12:00:00Z"),

        // (c) Carol: earned 500 cp in Week 1, reversed in Week 1, and re-posted in Week 2 (+500 cp).
        //     Must attribute to Week 1 (+500 cp), NOT grant phantom points in Week 2.
        row(7, carol, 500, "review-matched", "FND-100003", "2026-12-16T18:00:00Z"),
        row(8, carol, -500, "reversal", "FND-100003", "2026-12-17T18:00:00Z", 7),
        row(9, carol, 500, "review-matched", "FND-100003", "2026-12-23T18:00:00Z"),

        // (d) Dave: earned 400 cp in Week 2, fully clawed back in Week 2 -> totalCp === 0 -> excluded from Week 2.
        row(10, dave, 400, "finding-accepted", "FND-200004", "2026-12-23T09:00:00Z"),
        row(11, dave, -400, "reconcile-adjust", "FND-200004", "2026-12-24T09:00:00Z", 10),
      ];

      const snapshotPath = join(dir, "snapshot.json");
      const repoPath = join(dir, "repo.json");
      writeFileSync(snapshotPath, JSON.stringify(s));
      writePreloadedRepo(repoPath, emptyRepo());

      vi.resetModules();
      vi.stubEnv("API_SNAPSHOT", snapshotPath);
      vi.stubEnv("SHRINCS_PRELOADED_REPO_JSON", repoPath);
      const data = await import("../src/lib/data.ts");

      // Week 2 standings: Bob (+600) first, Alice (+350) second; Carol (0 in Week 2) and Dave (0 net) excluded.
      const w2 = data.prizeStandings(week2.startMs, week2.endMs);
      expect(w2.map((r) => ({ id: r.id, cp: r.centipoints }))).toEqual([
        { id: bob, cp: 600 },
        { id: alice, cp: 350 },
      ]);

      // Week 1 standings: Carol (+500 from re-posted Week 1 review) only; Alice's Week 1 work netted to 0.
      const w1 = data.prizeStandings(week1.startMs, week1.endMs);
      expect(w1.map((r) => ({ id: r.id, cp: r.centipoints }))).toEqual([
        { id: carol, cp: 500 },
      ]);

      // Rolling 7d /leaderboards/ windows retain posting-time (`e.at`) semantics (separate from weekly BTC prizes).
      const rolling7d = data.leaderboard("overall", "7d");
      expect(rolling7d.map((r) => ({ id: r.id, cp: r.centipoints }))).toEqual([
        { id: bob, cp: 600 },
        { id: carol, cp: 500 },
        { id: dave, cp: 0 },
        { id: alice, cp: -1650 },
      ]);
    } finally {
      vi.unstubAllEnvs();
      vi.resetModules();
      rmSync(dir, { recursive: true, force: true });
    }
  });
});

describe("prize-timer.js snapshot-locked /prizes/ vs rolling / countdown", () => {
  const timerSource = readFileSync(join(__dirname, "../public/js/prize-timer.js"), "utf8");
  const prizesPage = readFileSync(join(__dirname, "../src/pages/prizes/index.astro"), "utf8");
  const homePage = readFileSync(join(__dirname, "../src/pages/index.astro"), "utf8");

  interface FakeNode {
    attrs: Map<string, string>;
    textContent: string;
    hidden: boolean;
    getAttribute: (name: string) => string | null;
    setAttribute: (name: string, value: string) => void;
    removeAttribute: (name: string) => void;
    hasAttribute: (name: string) => boolean;
    querySelector?: (sel: string) => FakeNode | null;
  }

  function makeNode(attrs: Record<string, string> = {}, hidden = false): FakeNode {
    const map = new Map(Object.entries(attrs));
    return {
      attrs: map,
      textContent: "",
      hidden,
      getAttribute: (n) => (map.has(n) ? map.get(n)! : null),
      setAttribute: (n, v) => { map.set(n, v); },
      removeAttribute: (n) => { map.delete(n); },
      hasAttribute: (n) => map.has(n),
    };
  }

  function runTimer(opts: {
    nowMs: number;
    startMs: number;
    endMs: number;
    snapshotLocked: boolean;
    suffix?: string;
    disableIntl?: boolean;
  }) {
    let currentNow = opts.nowMs;
    const remEl = makeNode(opts.suffix ? { "data-prize-suffix": opts.suffix } : {});
    const barEl = makeNode({ width: "2" });
    const stateEl = makeNode();
    const staleEl = makeNode({}, true);
    const progressSvg = makeNode();
    const rootAttrs: Record<string, string> = {
      "data-cycle-start": String(opts.startMs),
      "data-cycle-end": String(opts.endMs),
    };
    if (opts.snapshotLocked) rootAttrs["data-prize-snapshot-locked"] = "";
    const root = makeNode(rootAttrs);
    const map: Record<string, FakeNode | null> = {
      "[data-prize-remaining]": remEl,
      "[data-prize-progress]": opts.snapshotLocked ? barEl : null,
      "[data-prize-cycle-label]": opts.snapshotLocked ? stateEl : null,
      "[data-prize-stale-notice]": opts.snapshotLocked ? staleEl : null,
      "svg.pz-progress-svg": opts.snapshotLocked ? progressSvg : null,
    };
    root.querySelector = (sel: string) => map[sel] ?? null;

    let tickFn: (() => void) | null = null;
    const MockDate = Object.assign(
      function MockDate(...args: unknown[]) {
        return args.length === 0 ? new Date(currentNow) : new Date(...(args as [number]));
      },
      {
        now: () => currentNow,
        UTC: Date.UTC,
        parse: Date.parse,
      },
    );

    const sandbox: Record<string, unknown> = {
      document: { querySelector: (sel: string) => (sel === "[data-prize-cycle]" ? root : null) },
      Date: MockDate,
      Intl: opts.disableIntl
        ? { DateTimeFormat() { throw new Error("no tz data"); } }
        : Intl,
      setInterval: (fn: () => void) => { tickFn = fn; return 1; },
    };
    runInNewContext(timerSource, sandbox);
    return {
      root,
      remEl,
      barEl,
      stateEl,
      staleEl,
      progressSvg,
      advanceTo(nextMs: number) {
        currentNow = nextMs;
        tickFn?.();
      },
    };
  }

  it("marks /prizes/ cycle banner as snapshot-locked with stale notice and final prior-cycle subtitle, while leaving / rolling", () => {
    expect(prizesPage).toContain("data-prize-snapshot-locked");
    expect(prizesPage).toContain("data-prize-stale-notice");
    expect(prizesPage).toContain("Final Top 5 standings");
    expect(homePage).toContain("data-home-prizes data-prize-cycle");
    expect(homePage).not.toContain("data-prize-snapshot-locked");
  });

  it("stops advancing past cutoff on snapshot-locked /prizes/, pins progress bar at 168, and reveals stale notice", () => {
    const startMs = Date.parse("2026-12-22T14:00:00Z"); // Tue Dec 22 9:00 AM EST
    const endMs = Date.parse("2026-12-29T14:00:00Z"); // Tue Dec 29 9:00 AM EST

    // Pre-cutoff: 3.5 days in (50% elapsed)
    const run = runTimer({
      nowMs: Date.parse("2026-12-26T02:00:00Z"),
      startMs,
      endMs,
      snapshotLocked: true,
    });
    expect(run.stateEl.textContent).toBe("Current prize week:");
    expect(run.remEl.textContent).toBe("3d 12h remaining");
    expect(run.barEl.getAttribute("width")).toBe("84");
    expect(run.staleEl.hidden).toBe(true);
    expect(run.root.getAttribute("data-prize-stale")).toBeNull();

    // Post-cutoff (+10 minutes after Tue Dec 29 9:00 AM EST): does NOT roll to Jan 5!
    run.advanceTo(Date.parse("2026-12-29T14:10:00Z"));
    expect(run.stateEl.textContent).toBe("Ended prize week:");
    expect(run.remEl.textContent).toBe("Cycle ended · reload for next week");
    expect(run.barEl.getAttribute("width")).toBe("168");
    expect(run.progressSvg.getAttribute("aria-label")).toContain("100%");
    expect(run.staleEl.hidden).toBe(false);
    expect(run.root.getAttribute("data-prize-stale")).toBe("true");
  });

  it("keeps rolling America/New_York weekly countdown (including DST and 168h fallback) on / without data-prize-snapshot-locked", () => {
    // Across US spring-forward DST (Sun Mar 14, 2027): Tue Mar 9 9:00 AM EST (14:00Z) -> Tue Mar 16 9:00 AM EDT (13:00Z)
    const startMs = Date.parse("2027-03-02T14:00:00Z");
    const endMs = Date.parse("2027-03-09T14:00:00Z");

    // 1 hour after Tue Mar 9 9:00 AM EST -> rolled into Mar 9..Mar 16 (167h DST week, 166h = 6d 22h left)
    const ny = runTimer({
      nowMs: Date.parse("2027-03-09T15:00:00Z"),
      startMs,
      endMs,
      snapshotLocked: false,
      suffix: "left in this round",
    });
    expect(ny.remEl.textContent).toBe("6d 22h left in this round");

    // Without Intl time zone data, falls back cleanly to fixed 168h weeks (167h = 6d 23h left)
    const fallback = runTimer({
      nowMs: Date.parse("2027-03-09T15:00:00Z"),
      startMs,
      endMs,
      snapshotLocked: false,
      suffix: "left in this round",
      disableIntl: true,
    });
    expect(fallback.remEl.textContent).toBe("6d 23h left in this round");
  });
});
