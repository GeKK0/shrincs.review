// The reconciler's two flow metrics (swarm-efficiency audit of 2026-12-28, action T08-A5): content-sync import age
// from the public audit log, and whether automatic review has queued work it may dispatch. Both must be published
// when the Task API cannot be read, as far as they can be known, and the probe must never fail the run.
import { describe, expect, it } from "vitest";
import { HEADER_SIGNATURE } from "../../../checker/src/internal-hmac.ts";
import { FakeInvoker, MemoryObjectStore, StaticSecrets, fakeFetch, jsonResponse } from "../lib/fakes.ts";
import { silentLogger } from "../lib/env.ts";
import {
  AUDIT_PAGE_LIMIT,
  FLOW_NAMESPACE,
  FLOW_STATE_KEY,
  IMPORT_AGE_METRIC,
  REVIEW_WAITING_METRIC,
  probeFlow,
  reviewWaiting,
  type FlowProbeDeps,
} from "../reconciler/flow-metrics.ts";
import { makeReconcilerHandler } from "../reconciler/main.ts";

const NOW = new Date("2026-12-28T18:00:00.000Z");
const at = (minutesAgo: number) => new Date(NOW.getTime() - minutesAgo * 60_000).toISOString();
const row = (seq: number, state: "imported" | "failed", minutesAgo: number) => ({ seq, at: at(minutesAgo), op: "content.sync", new_state: state });
const status = (o: { enabled?: boolean; capped?: string; queued?: number; total?: number } = {}) => ({
  service: { audit: { total_entries: o.total ?? 10_000_000 } },
  throughput: { budgets: { auto_review: { enabled: o.enabled ?? true, day_usd: 1, ...(o.capped ? { capped: o.capped } : {}) } } },
  queues: { auto_review: { queued: o.queued ?? 3, dispatched: 0 } },
});

/** An audit log of `content.sync` rows served the way `/api/v1/audit` pages it (ascending seq, `next_after` on a full page). */
function setup(rows: ReturnType<typeof row>[], o: { status?: unknown; down?: boolean; limit?: number; state?: string } = {}) {
  let stored = o.state;
  const lines: string[] = [];
  const warns: string[] = [];
  const paths: string[] = [];
  const limit = o.limit ?? AUDIT_PAGE_LIMIT;
  const deps: FlowProbeDeps = {
    getJson: async (path) => {
      paths.push(path);
      if (o.down) throw new Error("fetch failed");
      const url = new URL(path, "https://api.test");
      if (url.pathname === "/api/v1/status/live") return o.status ?? status();
      expect(url.searchParams.get("op")).toBe("content.sync");
      const after = Number(url.searchParams.get("after"));
      const page = rows.filter((r) => r.seq > after).slice(0, limit);
      return { entries: page, next_after: page.length === limit ? page[page.length - 1]!.seq : null };
    },
    loadState: async () => stored,
    saveState: async (b) => void (stored = b),
    now: () => NOW,
    emit: (l) => void lines.push(l),
    warn: (m) => void warns.push(m),
    info: () => {},
  };
  const metrics = () => lines.map((l) => JSON.parse(l) as Record<string, unknown>);
  return { deps, lines, warns, paths, metrics, stored: () => (stored ? JSON.parse(stored) as { after: number; last_import_at?: string } : undefined) };
}

describe("content-sync import age", () => {
  it("walks the audit log from the start, keeps the newest import, and publishes its age as one EMF line", async () => {
    const rows = [row(10, "imported", 200), row(20, "failed", 60), row(30, "imported", 47), row(40, "failed", 12), row(50, "failed", 6)];
    const s = setup(rows, { limit: 2 });
    const r = await probeFlow({ ...s.deps, maxPages: 5 });
    expect(r).toMatchObject({ caught_up: true, audit_pages: 3, import_age_seconds: 47 * 60, review_waiting: 1 });
    expect(s.stored()).toEqual({ version: 1, after: 50, last_import_at: at(47) });
    expect(s.metrics()).toEqual([{
      _aws: {
        Timestamp: NOW.getTime(),
        CloudWatchMetrics: [{ Namespace: FLOW_NAMESPACE, Dimensions: [[]], Metrics: [{ Name: IMPORT_AGE_METRIC, Unit: "Seconds" }, { Name: REVIEW_WAITING_METRIC, Unit: "Count" }] }],
      },
      [IMPORT_AGE_METRIC]: 47 * 60,
      [REVIEW_WAITING_METRIC]: 1,
    }]);
    // Failed attempts do not count: the newest attempt (6 minutes ago) is what `content_sync.age_seconds` shows.
    expect(s.warns).toEqual([]);
  });

  it("reads only rows after its cursor on the next run", async () => {
    const s = setup([row(10, "imported", 30), row(11, "imported", 3)], { state: JSON.stringify({ version: 1, after: 10, last_import_at: at(30) }) });
    const r = await probeFlow(s.deps);
    expect(s.paths.filter((p) => p.startsWith("/api/v1/audit"))).toEqual([`/api/v1/audit?op=content.sync&after=10&limit=${AUDIT_PAGE_LIMIT}`]);
    expect(r.import_age_seconds).toBe(180);
    expect(s.stored()).toEqual({ version: 1, after: 11, last_import_at: at(3) });
  });

  it("keeps the age growing from the last import seen when the Task API cannot be read", async () => {
    const s = setup([], { down: true, state: JSON.stringify({ version: 1, after: 99, last_import_at: at(41) }) });
    const r = await probeFlow(s.deps);
    expect(r.import_age_seconds).toBe(41 * 60);
    expect(r.review_waiting).toBeUndefined();
    expect(s.metrics()).toHaveLength(1);
    expect(s.metrics()[0]).toEqual(expect.objectContaining({ [IMPORT_AGE_METRIC]: 41 * 60 }));
    expect(s.metrics()[0]).not.toHaveProperty(REVIEW_WAITING_METRIC);
    expect(s.warns).toEqual(["reconciler.flow-status-unreadable", "reconciler.flow-audit-unreadable"]);
  });

  it("publishes nothing when it has never seen an import and cannot read the API (missing data: the alarm treats it as breaching)", async () => {
    const s = setup([], { down: true });
    const r = await probeFlow(s.deps);
    expect(r.import_age_seconds).toBeUndefined();
    expect(s.lines).toEqual([]);
    expect(s.stored()).toBeUndefined();
  });

  it("leaves the age out while the first walk is still catching up, and finishes it on the next run", async () => {
    const rows = Array.from({ length: 7 }, (_, i) => row(i + 1, i === 1 ? "imported" : "failed", 300 - i));
    rows.push(row(8, "imported", 4));
    const s = setup(rows, { limit: 2 });
    const first = await probeFlow({ ...s.deps, maxPages: 2 });
    expect(first).toMatchObject({ caught_up: false, audit_pages: 2 });
    expect(first.import_age_seconds).toBeUndefined();
    expect(s.metrics()[0]).not.toHaveProperty(IMPORT_AGE_METRIC);
    expect(s.stored()?.after).toBe(4);
    const second = await probeFlow({ ...s.deps, maxPages: 3 });
    expect(second).toMatchObject({ caught_up: true, import_age_seconds: 240 });
  });

  it("stops walking when its time budget is spent", async () => {
    let t = 0;
    const s = setup(Array.from({ length: 10 }, (_, i) => row(i + 1, "imported", 10 - i)), { limit: 1 });
    const r = await probeFlow({ ...s.deps, elapsedMs: () => (t += 10_000) });
    expect(r.caught_up).toBe(false);
    expect(r.audit_pages).toBeLessThan(4);
    expect(r.import_age_seconds).toBeUndefined();
  });

  it("starts again from 0 when the cursor is unreadable, or ahead of the audit log (a database restored from backup)", async () => {
    const corrupt = setup([row(5, "imported", 20)], { state: "{not json" });
    expect((await probeFlow(corrupt.deps)).import_age_seconds).toBe(1200);
    expect(corrupt.warns).toEqual(["reconciler.flow-state-unreadable"]);

    const restored = setup([row(5, "imported", 20)], { status: status({ total: 6 }), state: JSON.stringify({ version: 1, after: 900, last_import_at: at(2) }) });
    expect((await probeFlow(restored.deps)).import_age_seconds).toBe(1200);
    expect(restored.stored()).toEqual({ version: 1, after: 5, last_import_at: at(20) });
  });

  it("still publishes when the cursor cannot be saved, and never throws on a malformed page", async () => {
    const s = setup([row(1, "imported", 2)]);
    s.deps.saveState = async () => { throw new Error("s3 down"); };
    expect((await probeFlow(s.deps)).import_age_seconds).toBe(120);
    expect(s.warns).toEqual(["reconciler.flow-state-unsaved"]);

    const bad = setup([], { state: JSON.stringify({ version: 1, after: 3, last_import_at: at(5) }) });
    bad.deps.getJson = async (path) => (path.startsWith("/api/v1/status") ? status() : { entries: [{ seq: 2, at: at(1) }] });
    const r = await probeFlow(bad.deps);
    expect(r.audit_error).toBe("malformed audit entry");
    expect(r.import_age_seconds).toBe(300);
  });
});

describe("auto-review waiting", () => {
  it("is 1 only when review is on, no cap is active and jobs are queued", () => {
    expect(reviewWaiting(status())).toBe(1);
    expect(reviewWaiting(status({ queued: 0 }))).toBe(0);
    expect(reviewWaiting(status({ capped: "day-cap" }))).toBe(0);
    expect(reviewWaiting(status({ capped: "month-cap" }))).toBe(0);
    expect(reviewWaiting(status({ enabled: false }))).toBe(0);
    expect(reviewWaiting({ queues: {} })).toBeUndefined();
    expect(reviewWaiting(undefined)).toBeUndefined();
  });

  it("matches the field names of the live status document (rust-api/src/live_status.rs)", async () => {
    const { readFileSync } = await import("node:fs");
    const src = readFileSync(new URL("../../../rust-api/src/live_status.rs", import.meta.url), "utf8");
    expect(src).toMatch(/"budgets": \{\s*"auto_review": auto_review_budget/);
    expect(src).toMatch(/auto_review_budget\["capped"\] = reason\.into\(\)/);
    expect(src).toMatch(/"enabled": auto_review\.is_some\(\)/);
    expect(src).toMatch(/"auto_review": \{\s*"queued": of\(&jobs, "queued"\)/);
    expect(src).toMatch(/"audit": \{\s*"total_entries": last_audit/);
  });
});

describe("reconciler main", () => {
  const env = {
    AWS_REGION: "us-east-1",
    CONTENT_REPO: "shrincsnet/shrincs.review",
    TASK_API_BASE: "https://api.test",
    INTERNAL_HMAC_SECRET_ARN: "arn:hmac",
    BROKER_FUNCTION_NAME: "broker-reconciler",
    HYGIENE_FUNCTION_NAME: "hygiene",
    CHECKPOINT_BUCKET: "audit",
  };

  it("publishes the flow metrics before its own work, even when that work fails, and keeps its cursor apart", async () => {
    const lines: string[] = [];
    const store = new MemoryObjectStore();
    const f = fakeFetch((req) => {
      if (req.url.pathname === "/api/v1/status/live") return jsonResponse(status({ queued: 0 }));
      if (req.url.pathname === "/api/v1/audit") return jsonResponse({ entries: [row(7, "imported", 9)], next_after: null });
      return undefined;
    });
    const h = makeReconcilerHandler(env, {
      secrets: new StaticSecrets({ "arn:hmac": "k" }),
      invoker: new FakeInvoker(), // no broker: the delivery scan fails and the run ends in ReconcilerRunError
      store,
      fetch: f,
      sleep: async () => {},
      now: () => NOW,
      logger: silentLogger,
      emit: (l) => void lines.push(l),
    });
    await expect(h()).rejects.toThrow();
    expect(lines.map((l) => JSON.parse(l) as Record<string, unknown>)).toEqual([
      expect.objectContaining({ [IMPORT_AGE_METRIC]: 540, [REVIEW_WAITING_METRIC]: 0 }),
    ]);
    expect(JSON.parse((await store.get("audit", FLOW_STATE_KEY))!.toString("utf8"))).toEqual({ version: 1, after: 7, last_import_at: at(9) });
    // Unsigned public reads only.
    const flowReqs = f.requests.filter((r) => r.url.pathname.startsWith("/api/v1/"));
    expect(flowReqs.map((r) => r.url.pathname)).toEqual(["/api/v1/status/live", "/api/v1/audit"]);
    expect(flowReqs.every((r) => r.method === "GET" && r.headers[HEADER_SIGNATURE] === undefined)).toBe(true);
  });
});
