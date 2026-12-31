// Pure unit coverage for CopyButton accessible name across states, /about/ TOC DOM order & CSS grid placement,
// /about/ table accessible names, and /status/ + /status/live/ unmeasured triage state before live telemetry arrives.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { runInNewContext } from "node:vm";
import { describe, expect, it } from "vitest";

const siteDir = join(__dirname, "..");
const readSite = (rel: string) => readFileSync(join(siteDir, rel), "utf8");

describe("CopyButton accessible name across idle, failed, retry, copied, and reset states", () => {
  it("sets aria-label={label} in CopyButton.astro while preserving icon/label swap markup", () => {
    const tpl = readSite("src/components/CopyButton.astro");
    expect(tpl).toContain("aria-label={label}");
    expect(tpl).toContain('class="label-idle"');
    expect(tpl).toContain('class="label-done" aria-hidden="true"');
    expect(tpl).toContain('class="label-fail" aria-hidden="true"');
  });

  it("retains non-empty aria-label through idle -> failed (persists >2s) -> retry -> copied -> reset", async () => {
    const copyJs = readSite("public/js/copy.js");
    const attrs = new Map<string, string>([
      ["data-copy-target", "join-line"],
      ["data-copy-status", "join-copy-status"],
      ["aria-label", "Copy the join line"],
    ]);
    const listeners = new Map<string, Array<() => void>>();
    const idleSpan = { textContent: "Copy the join line" };
    const btn = {
      hidden: true,
      _copyTimer: 0,
      getAttribute: (k: string) => (attrs.has(k) ? attrs.get(k)! : null),
      setAttribute: (k: string, v: string) => { attrs.set(k, v); },
      removeAttribute: (k: string) => { attrs.delete(k); },
      querySelector: (sel: string) => (sel === ".label-idle" ? idleSpan : null),
      addEventListener: (ev: string, fn: () => void) => {
        const list = listeners.get(ev) ?? [];
        list.push(fn);
        listeners.set(ev, list);
      },
    };
    const target = { textContent: "  Get https://shrincs.review/protocol.txt and tell me the next steps.  " };
    const status = { textContent: "" };

    let shouldSucceed = false;
    const timers = new Map<number, { fn: () => void; ms: number }>();
    let nextTimerId = 1;
    const document = {
      readyState: "complete",
      querySelectorAll: (sel: string) => (sel === "button[data-copy-target]" ? [btn] : []),
      getElementById: (id: string) => (id === "join-line" ? target : id === "join-copy-status" ? status : null),
      createRange: () => ({ selectNodeContents() {} }),
      execCommand: () => false,
    };
    const window = {
      getSelection: () => ({ removeAllRanges() {}, addRange() {} }),
    };
    const navigator = {
      clipboard: {
        writeText: () => (shouldSucceed ? Promise.resolve() : Promise.reject(new Error("denied"))),
      },
    };

    runInNewContext(copyJs, {
      document,
      window,
      navigator,
      setTimeout: (fn: () => void, ms: number) => {
        const id = nextTimerId++;
        timers.set(id, { fn, ms });
        return id;
      },
      clearTimeout: (id: number) => { timers.delete(id); },
    });

    const flush = () => new Promise<void>((resolve) => setTimeout(resolve, 0));
    const click = async () => {
      for (const fn of listeners.get("click") ?? []) fn();
      await flush();
    };

    // Idle
    expect(btn.hidden).toBe(false);
    expect(btn.getAttribute("aria-label")).toBe("Copy the join line");
    expect(btn.getAttribute("data-copy-state")).toBeNull();

    // Failed: keeps accessible name and persists (no auto-reset timer)
    await click();
    expect(btn.getAttribute("data-copy-state")).toBe("failed");
    expect(btn.getAttribute("aria-label")).toBe("Copy the join line");
    expect(status.textContent).toBe("Copy failed: select the text and copy it by hand.");
    expect(timers.size).toBe(0);

    // Retry succeeds: transitions to copied, keeps accessible name, schedules 2000ms reset
    shouldSucceed = true;
    await click();
    expect(btn.getAttribute("data-copy-state")).toBe("copied");
    expect(btn.getAttribute("aria-label")).toBe("Copy the join line");
    expect(status.textContent).toBe("Copied to clipboard.");
    expect(timers.size).toBe(1);
    const [resetTimer] = [...timers.values()];
    expect(resetTimer!.ms).toBe(2000);

    // Auto-reset after 2s: clears data-copy-state, keeps accessible name
    resetTimer!.fn();
    expect(btn.getAttribute("data-copy-state")).toBeNull();
    expect(btn.getAttribute("aria-label")).toBe("Copy the join line");
  });
});

describe("/about/ TOC DOM order, CSS grid placement, and table accessible names", () => {
  it("places nav.pi-otp before .pi-long-main on /about/ with zero positive tabindex and explicit desktop grid placement", () => {
    const about = readSite("src/pages/about/index.astro");
    const join = readSite("src/pages/join.astro");
    const css = readSite("src/styles/pages-info.css");

    const navIdx = about.indexOf('data-on-this-page="side"');
    const mainIdx = about.indexOf('class="pi-long-main pi-about-main"');
    const projectIdx = about.indexOf("<Project />");
    expect(navIdx).toBeGreaterThan(-1);
    expect(mainIdx).toBeGreaterThan(navIdx);
    expect(projectIdx).toBeGreaterThan(mainIdx);
    expect(about).not.toMatch(/tabindex\s*=\s*["']?[1-9]/i);

    // Join keeps its layout using the same shared classes
    expect(join).toContain('class="pi-long pi-join"');
    expect(join).toContain('class="pi-long-main"');
    expect(join).toContain('data-on-this-page="side"');

    // Explicit desktop grid placement pins .pi-long-main to col 1 and .pi-otp to col 2
    const desktopBlock = css.slice(css.indexOf("@media (min-width: 1100px)"));
    expect(desktopBlock).toContain(".pi-long-main { grid-column: 1; grid-row: 1; }");
    expect(desktopBlock).toMatch(/\.pi-otp\s*\{[^}]*grid-column:\s*2;\s*grid-row:\s*1;/);
  });

  it("assigns a concise, distinct accessible name to every <table> in the About section components", () => {
    const components = [
      "src/components/about/Project.astro",
      "src/components/about/Independence.astro",
      "src/components/about/Governance.astro",
      "src/components/about/Licenses.astro",
    ];
    const names: string[] = [];
    for (const rel of components) {
      const src = readSite(rel);
      const tables = [...src.matchAll(/<table\b([^>]*)>/g)];
      expect(tables.length, rel).toBeGreaterThan(0);
      for (const m of tables) {
        const attrs = m[1]!;
        const label = /aria-label="([^"]+)"/.exec(attrs)?.[1];
        const labelledBy = /aria-labelledby="([^"]+)"/.exec(attrs)?.[1];
        expect(Boolean(label || labelledBy), `${rel}: <table${attrs}> must have aria-label or aria-labelledby`).toBe(true);
        if (labelledBy) {
          expect(src, `${rel}: heading id="${labelledBy}" must exist`).toContain(`id="${labelledBy}"`);
          names.push(`#${labelledBy}`);
        } else {
          names.push(label!);
        }
      }
    }
    expect(names.length).toBe(7);
    expect(new Set(names).size).toBe(names.length);
  });
});

describe("/status/ and /status/live/ unmeasured triage state before live telemetry arrives", () => {
  it("renders unmeasured placeholder instead of hardcoded '0 stuck' and omits initial data-alert='clear' on triage KPI", () => {
    const statusIndex = readSite("src/pages/status/index.astro");
    const statusLive = readSite("src/pages/status/live.astro");

    expect(statusIndex).not.toContain("data-live-triage-total>0 stuck<");
    expect(statusIndex).toContain("data-live-triage-total>--<");
    expect(statusLive).not.toContain("data-live-triage-total>0 stuck<");
    expect(statusLive).toContain("data-live-triage-total>--<");
    expect(statusLive).toContain('<div class="lv-kpi" data-kpi="triage">');
    expect(statusLive).not.toContain('<div class="lv-kpi" data-kpi="triage" data-alert="clear">');
  });

  it("keeps unmeasured triage placeholder on HTTP 204 and poll failures, and populates measured clear/attention/blocking on 200", async () => {
    const script = readSite("public/js/status-live.js");

    type NodeLike = {
      attrs: Map<string, string>;
      textContent: string;
      className: string;
      dateTime: string;
      hidden: boolean;
      children: unknown[];
      setAttribute: (k: string, v: string) => void;
      getAttribute: (k: string) => string | null;
      removeAttribute: (k: string) => void;
      replaceChildren: (...nodes: unknown[]) => void;
      append: (...nodes: unknown[]) => void;
      addEventListener: () => void;
      querySelector: (sel: string) => NodeLike | null;
      querySelectorAll: (sel: string) => NodeLike[];
    };

    const mk = (initialText = ""): NodeLike => {
      const node: NodeLike = {
        attrs: new Map(),
        textContent: initialText,
        className: "",
        dateTime: "",
        hidden: false,
        children: [],
        setAttribute(k, v) { node.attrs.set(k, v); },
        getAttribute(k) { return node.attrs.has(k) ? node.attrs.get(k)! : null; },
        removeAttribute(k) { node.attrs.delete(k); },
        replaceChildren(...nodes) { node.children = nodes; },
        append(...nodes) { node.children.push(...nodes); },
        addEventListener() {},
        querySelector() { return null; },
        querySelectorAll() { return []; },
      };
      return node;
    };

    const makePayload = (att: number, blk: number) => ({
      schema: "shrincs-live-status/1",
      generated_at: "2026-12-26T12:00:00.000Z",
      service: {
        mode: "normal",
        components: [{ name: "task-api", state: "ok" }],
        pauses: [],
        uptime_seconds: 120,
        release: "abc1234",
        protocol_version: "0.3.11",
        memory: { rss_mb: 100, heap_used_mb: 50, heap_total_mb: 80 },
        content_sync: { latest_sha: "abcdef0123456789", age_seconds: 10, last_outcome: "imported" },
        audit: { total_entries: 42 },
      },
      throughput: {
        windows: {
          "5m": { prs_merged: 1, submissions: 1, leases_claimed: 1, leases_fulfilled: 1, leases_released: 0, leases_expired: 0, ledger_entries: 1, points_awarded: 10, webhook_deliveries: 2, auto_reviews_done: 1 },
          "15m": { prs_merged: 2, submissions: 2, leases_claimed: 2, leases_fulfilled: 2, leases_released: 0, leases_expired: 0, ledger_entries: 2, points_awarded: 20, webhook_deliveries: 4, auto_reviews_done: 2 },
          "1h": { prs_merged: 5, submissions: 5, leases_claimed: 5, leases_fulfilled: 5, leases_released: 0, leases_expired: 0, ledger_entries: 5, points_awarded: 50, webhook_deliveries: 10, auto_reviews_done: 5 },
          "24h": { prs_merged: 20, submissions: 20, leases_claimed: 20, leases_fulfilled: 20, leases_released: 0, leases_expired: 0, ledger_entries: 20, points_awarded: 200, webhook_deliveries: 40, auto_reviews_done: 20 },
        },
        buckets_5m: [],
        budgets: { auto_review: { day_usd: 1, day_cap_usd: 100 }, bug_reports_today: { new_issues: 0, new_issue_cap: 60 } },
      },
      queues: {
        tasks: { active_leases: 2, open_slots: 5, open_tasks: 3, kinds: [] },
        prs: { open_total: 1, open_failing: 0 },
        intake: { pending: 0 },
        auto_review: { dispatched: 0, max_in_flight: 10, queued: 0, done: 1, failed: 0 },
      },
      stuck: {
        summary: { total_attention: att, blocking_count: blk, categories_flagged: att > 0 ? 1 : 0 },
        failing_prs: { count: blk, blocking_count: blk, items: [] },
        stale_leases: { count: Math.max(0, att - blk), overdue_count: 0, items: [] },
        auto_review: { failed_count: 0, stalled_dispatched_count: 0, provisional_unconfirmed_count: 0, prover_unverified_count: 0, failed_jobs: [], awaiting_confirmation: [], awaiting_prover: [] },
        pending_questions: { count: 0, items: [] },
        aging_intake: { total_in_intake: 0, aging_count: 0, items: [] },
        open_reports: { count: 0, items: [] },
      },
      recent_events: [],
    });

    async function runPoll(response: { ok: boolean; status: number; json?: () => Promise<unknown> }) {
      const kpiTriage = mk();
      const kpiTag = mk("checking");
      kpiTriage.querySelector = (sel) => (sel === "[data-kpi-tag]" ? kpiTag : null);
      const triageTotal = mk("--");
      const triageSub = mk("Scanning PR checks, active leases, reviews and queues");
      const conn = mk();
      const updated = mk();
      const countdown = mk();
      const root = mk();
      root.setAttribute("data-live-mode", "full");
      root.setAttribute("data-default-interval", "5000");
      const map: Record<string, NodeLike> = {
        "[data-kpi='triage']": kpiTriage,
        "[data-live-triage-total]": triageTotal,
        "[data-live-triage-sub]": triageSub,
        "[data-live-conn]": conn,
        "[data-live-updated]": updated,
        "[data-live-countdown]": countdown,
      };
      root.querySelector = (sel) => map[sel] ?? null;
      root.querySelectorAll = (sel) => (map[sel] ? [map[sel]] : []);

      const document = {
        hidden: false,
        querySelector: (sel: string) => (sel === "[data-live-root]" ? root : null),
        querySelectorAll: (sel: string) => root.querySelectorAll(sel),
        createElement: () => mk(),
        createElementNS: () => mk(),
        createDocumentFragment: () => mk(),
        addEventListener() {},
      };
      const fetch = async (url: string) => {
        if (url.includes("api-manifest.json")) return { ok: false, status: 404, json: async () => ({}) };
        return response;
      };

      runInNewContext(script, {
        document,
        window: { addEventListener() {} },
        location: { hostname: "shrincs.test" },
        performance: { now: () => 100 },
        AbortSignal: { timeout: () => undefined },
        fetch,
        setTimeout: () => 1,
        clearTimeout: () => undefined,
        setInterval: () => 1,
        clearInterval: () => undefined,
      });

      await new Promise<void>((resolve) => setTimeout(resolve, 0));
      return { kpiTriage, triageTotal };
    }

    // 1. HTTP 204 standby keeps unmeasured placeholder and absent data-alert
    const r204 = await runPoll({ ok: true, status: 204 });
    expect(r204.triageTotal.textContent).toBe("--");
    expect(r204.kpiTriage.getAttribute("data-alert")).toBeNull();

    // 2. HTTP 503 failure keeps unmeasured placeholder and absent data-alert
    const r503 = await runPoll({ ok: false, status: 503 });
    expect(r503.triageTotal.textContent).toBe("--");
    expect(r503.kpiTriage.getAttribute("data-alert")).toBeNull();

    // 3. Valid live payload with 0 attention sets "0 stuck" and data-alert="clear"
    const rClear = await runPoll({ ok: true, status: 200, json: async () => makePayload(0, 0) });
    expect(rClear.triageTotal.textContent).toBe("0 stuck");
    expect(rClear.kpiTriage.getAttribute("data-alert")).toBe("clear");

    // 4. Valid live payload with attention sets count and data-alert="attention"
    const rAttn = await runPoll({ ok: true, status: 200, json: async () => makePayload(2, 0) });
    expect(rAttn.triageTotal.textContent).toBe("2 items");
    expect(rAttn.kpiTriage.getAttribute("data-alert")).toBe("attention");

    // 5. Valid live payload with blocking count sets count and data-alert="blocking"
    const rBlk = await runPoll({ ok: true, status: 200, json: async () => makePayload(6, 1) });
    expect(rBlk.triageTotal.textContent).toBe("6 items");
    expect(rBlk.kpiTriage.getAttribute("data-alert")).toBe("blocking");
  });
});
