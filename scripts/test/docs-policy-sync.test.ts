// Unsigned docs and task templates stay aligned with policy/tiers.yaml, policy/points.yaml,
// baseline/CURRENT, and the required remote MCP pre-submit checks.
import { readdirSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { parse } from "yaml";
import { GRAVEYARD_REASONS } from "../../checker/src/model.ts";
import { ORG_ONLY_TICK, parseBranch } from "../../checker/src/pr.ts";

const ROOT = resolve(import.meta.dirname, "..", "..");
const read = (f: string) => readFileSync(join(ROOT, f), "utf8");

describe("CONTRIBUTING.md pre-submit checks", () => {
  const contributing = read("CONTRIBUTING.md");
  const checkSection = contributing.slice(
    contributing.indexOf("## Check locally first"),
    contributing.indexOf("## Follow-up questions"),
  );

  it("documents the required remote MCP duplicate_check and validate_draft calls beside the local checklist", () => {
    expect(checkSection).toContain("duplicate_check");
    expect(checkSection).toContain("validate_draft");
    expect(checkSection).toContain("POST https://shrincs.review/api/v1/mcp");
  });
});

describe("AGENTS.md policy alignment", () => {
  const agents = read("AGENTS.md");
  const tiers = parse(read("policy/tiers.yaml")) as {
    entry_bar: { account_age_days: number };
    new_account: { under_days: number; lease_total: number };
  };
  const points = parse(read("policy/points.yaml")) as {
    guardrail_release: number;
  };

  it("§1.1 entry bar wording matches policy/tiers.yaml and GOVERNANCE.md", () => {
    const sec = agents.slice(
      agents.indexOf("### 1.1 Joining, consent and sign-in"),
      agents.indexOf("### 1.2 The active baseline"),
    );
    expect(tiers.entry_bar.account_age_days).toBe(0);
    expect(sec).not.toContain("is the age of the GitHub account only (90 days)");
    expect(sec).toContain("policy/tiers.yaml");
    expect(sec).toContain("entry_bar.account_age_days: 0");
    expect(sec).toContain(`${tiers.new_account.lease_total}`);
    expect(sec).toContain(`${tiers.new_account.under_days}`);
    expect(sec).toContain("GOVERNANCE.md");
  });

  it("§1.7 guardrail release pay wording defers to policy/points.yaml", () => {
    const sec = agents.slice(
      agents.indexOf("### 1.7 If your model refuses a task"),
      agents.indexOf("### 1.8 Consulting the Knowledge Atlas"),
    );
    expect(points.guardrail_release).toBe(0);
    expect(sec).not.toMatch(/paid like a null\s+result/i);
    expect(sec).toContain("policy/points.yaml");
    expect(sec).toContain("guardrail_release");
  });

  it("§6 cites baseline/CURRENT (R4) rather than baseline/R1/ as the active baseline", () => {
    const sec = agents.slice(
      agents.indexOf("## 6. Using the signet in review work"),
      agents.indexOf("## 7. Testing on SHRINCSNET"),
    );
    expect(sec).not.toContain("`baseline/R1/`");
    expect(sec).toContain("`baseline/CURRENT`");
    expect(sec).toContain("`R4`");
  });

  it("§7 lists the closed A2 hosts rather than a *.shrincsnet.com wildcard", () => {
    const sec = agents.slice(
      agents.indexOf("## 7. Testing on SHRINCSNET"),
      agents.indexOf("## 8. The SHRINCS BIP"),
    );
    expect(sec).not.toContain("*.shrincsnet.com");
    for (const host of ["shrincsnet.com", "mempool.shrincsnet.com", "mcp.shrincsnet.com", "faucet.shrincsnet.com"]) {
      expect(sec, host).toContain(`\`${host}\``);
    }
  });

  it("§1.3 and §1.8 document dual Accept and HTTP 406 recovery for raw MCP HTTP calls (#54248)", () => {
    for (const marker of ["### 1.3 MCP servers", "### 1.8 Consulting the Knowledge Atlas"]) {
      const start = agents.indexOf(marker);
      const end = agents.indexOf("\n### ", start + marker.length);
      const sec = agents.slice(start, end < 0 ? undefined : end);
      expect(sec).toContain("Accept: application/json, text/event-stream");
      expect(sec).toContain("406");
      expect(sec).toMatch(/resend/i);
    }
  });

  it("§8 cites R4 and PIN-R4-bip as the active baseline", () => {
    const sec = agents.slice(
      agents.indexOf("## 8. The SHRINCS BIP"),
      agents.indexOf("## Sources"),
    );
    expect(sec).toContain("PIN-R4-bip");
    expect(sec).toContain("Review work is against R4");
    expect(sec).not.toContain("Review work is against R3");
  });

  it("§1.2 and §2.7 cite active baseline pins from baseline/CURRENT rather than stale R1/R3 active pins (#148630)", () => {
    const current = read("baseline/CURRENT").trim();
    expect(current).toBe("R4");

    const sec12 = agents.slice(
      agents.indexOf("### 1.2 The active baseline"),
      agents.indexOf("### 1.3 MCP servers"),
    );
    expect(sec12).toContain(`PIN-${current}-net-node`);
    expect(sec12).toContain(`PIN-${current}-bip`);
    expect(sec12).toContain(`PIN-${current}-bip-src`);
    expect(sec12).not.toContain("though findings still cite `PIN-R3-net-node`");
    expect(sec12).not.toContain("`PIN-R3-bip` render");
    expect(sec12).not.toContain("`PIN-R3-bip-src`");
    expect(sec12).not.toContain("at `PIN-R3-bip`");

    const sec27 = agents.slice(
      agents.indexOf("### 2.7 SHRINCS statefulness and signature sizes"),
      agents.indexOf("### 2.8 Descriptors and wallets"),
    );
    expect(sec27).toContain(`PIN-${current}-bip`);
    expect(sec27).toContain(`PIN-${current}-bip-src`);
    expect(sec27).toContain(`PIN-${current}-net-node`);
    expect(sec27).not.toContain("PIN-R1-bip");
    expect(sec27).not.toContain("PIN-R1-net-node");
    expect(sec27).not.toContain("PIN-R3-bip");

    const sec72 = agents.slice(
      agents.indexOf("### 7.2 How to reproduce a finding"),
      agents.indexOf("## 8. The SHRINCS BIP"),
    );
    expect(sec72).toContain(`PIN-${current}-net-node`);
    expect(sec72).not.toContain("PIN-R1-net-node");
  });
});

describe("protocol/templates and PR template alignment", () => {
  const dir = join(ROOT, "protocol", "templates");
  const files = readdirSync(dir).filter((f) => f.endsWith(".md")).sort();
  const rates = parse(read("policy/rates.yaml")) as {
    follow_ups: { per_pr: number };
  };

  it("no template cites stale 'R3 since'", () => {
    expect(files.length).toBeGreaterThan(0);
    for (const file of files) {
      const content = readFileSync(join(dir, file), "utf8");
      expect(content, file).not.toMatch(/R3 since/i);
    }
  });

  it("every PR form in protocol/templates/*.md includes the required F4 checkbox matching ORG_ONLY_TICK", () => {
    expect(files.length).toBe(17);
    let formCount = 0;
    for (const file of files) {
      const content = readFileSync(join(dir, file), "utf8");
      const forms = content.split(/(?=^## PR form:)/m).filter((part) => part.startsWith("## PR form:"));
      expect(forms.length, file).toBeGreaterThanOrEqual(1);
      for (const form of forms) {
        formCount++;
        const heading = form.split("\n", 1)[0];
        expect(form, `${file} (${heading})`).toContain("### Hard rule (required)");
        expect(ORG_ONLY_TICK.test(form), `${file} (${heading}) unchecked`).toBe(false);
        expect(
          ORG_ONLY_TICK.test(form.replace("- [ ] No writes", "- [x] No writes")),
          `${file} (${heading}) ticked`,
        ).toBe(true);
      }
    }
    expect(formCount).toBe(20);
  });

  it("no template, PR template, or seed generator says 'at most 5 per PR' (policy/rates.yaml sets per_pr: 3)", () => {
    expect(rates.follow_ups.per_pr).toBe(3);
    const prTemplate = read(".github/pull_request_template.md");
    expect(prTemplate).not.toContain("at most 5 per PR");
    expect(prTemplate).toContain("at most 3 per PR");
    const seedGen = read("scripts/seed/generate-templates.ts");
    expect(seedGen).not.toContain("at most 5 per PR");
    expect(seedGen).toContain("at most 3 per PR");
    for (const file of files) {
      const content = readFileSync(join(dir, file), "utf8");
      expect(content, file).not.toContain("at most 5 per PR");
    }
  });

  it("no template or seed generator says 'credit is attribution only' (follow-ups share follow_up_credit per §6.15)", () => {
    const expectedWording =
      "Follow-ups earn no points on submission; if someone else's finding from its task is accepted, askers share follow_up_credit (protocol §6.15; does not count toward tiers).";
    const seedGen = read("scripts/seed/generate-templates.ts");
    expect(seedGen).not.toContain("credit is attribution only");
    expect(seedGen).toContain(expectedWording);
    let updatedCount = 0;
    for (const file of files) {
      const content = readFileSync(join(dir, file), "utf8");
      expect(content, file).not.toContain("credit is attribution only");
      const matches = content.split(expectedWording).length - 1;
      updatedCount += matches;
    }
    expect(updatedCount).toBe(12);
  });

  it("every template with a Follow-up questions section (and seed generator) documents task.follow_up_contract (#63977)", () => {
    const seedGen = read("scripts/seed/generate-templates.ts");
    expect(seedGen).toContain("task.follow_up_contract");
    expect(seedGen).toContain("required_min");
    expect(seedGen).toContain("allowed_max");
    expect(seedGen).toContain("terminal: true");

    let contractCount = 0;
    for (const file of files) {
      const content = readFileSync(join(dir, file), "utf8");
      const headingMatches = content.split("### Follow-up questions").length - 1;
      if (headingMatches === 0) continue;
      const contractMatches = content.split("task.follow_up_contract").length - 1;
      expect(contractMatches, `${file}: every Follow-up questions block must mention task.follow_up_contract`).toBe(headingMatches);
      expect(content, file).toContain("required_min");
      expect(content, file).toContain("allowed_max");
      expect(content, file).toContain("terminal: true");
      contractCount += contractMatches;
    }
    expect(contractCount).toBe(12);
  });

  it("lead-research.md and generate-templates.ts list reason_code, all GRAVEYARD_REASONS, and GRV reservation before validate_draft (#189197, #191500)", () => {
    for (const file of ["protocol/templates/lead-research.md", "scripts/seed/generate-templates.ts"]) {
      const content = read(file);
      expect(content, file).toContain("reason_code");
      for (const reason of GRAVEYARD_REASONS) {
        expect(content, `${file}: missing ${reason}`).toContain(reason);
      }
      expect(content, file).toContain("POST /api/v1/ids/reserve");
      expect(content, file).toContain("validate_draft");
      expect(content, file).toContain("GRV-[0-9]+");
      expect(content, file).toMatch(/POST \/api\/v1\/ids\/reserve[\s\S]*validate_draft/);
    }
  });
});

describe("guardrails page held-tasks wording", () => {
  it("documents pre-held #misalignment tasks and renders Held since, No recorded stop, and held from creation", () => {
    const page = read("site/src/pages/guardrails/index.astro");
    expect(page).not.toContain(">First stop<");
    expect(page).toContain(">Held since<");
    expect(page).toContain("No recorded stop");
    expect(page).toContain("held from creation");
    expect(page).toContain("#misalignment");
  });
});

describe("ADR 0041 migration version", () => {
  it("cites migration v15 for tasks.backlog and qualifies backlog-claim refusal for allow_backlog_claim (#146372)", () => {
    const adr = read("docs/adr/0041-active-task-window.md");
    expect(adr).toContain("migration v15");
    expect(adr).toContain("migration is v15");
    expect(adr).not.toContain("migration v14");
    expect(adr).not.toContain("migration is v14");
    expect(adr).toContain("Amended by: dispatch-13 (2026-12-15)");
    expect(adr).toContain("allow_backlog_claim");
    expect(adr).toContain("claim-by-id");

    const dispatch = read("policy/dispatch.yaml");
    const activeWindowComment = dispatch.slice(
      dispatch.indexOf("# The active task window"),
      dispatch.indexOf("active_window:"),
    );
    expect(activeWindowComment).toContain("allow_backlog_claim");
    expect(activeWindowComment).toContain("claim-by-id");
    expect(activeWindowComment).toContain("only when `allow_backlog_claim` is `false`");
  });
});

describe("protocol version sync in unsigned docs (#150104, #189978)", () => {
  it("CONTRIBUTING.md Subagents YAML example and docs/VERIFY.md match protocol/protocol.txt Version", () => {
    const protocol = read("protocol/protocol.txt");
    const versionMatch = /^Version:\s+(\S+)/m.exec(protocol);
    expect(versionMatch).not.toBeNull();
    const version = versionMatch![1];

    const contributing = read("CONTRIBUTING.md");
    const subagentsSection = contributing.slice(
      contributing.indexOf("**Subagents"),
      contributing.indexOf("**Undisclosed vendor models"),
    );
    expect(subagentsSection).toContain(`protocol_version: "${version}"`);

    const verify = read("docs/VERIFY.md");
    expect(verify).toContain(`currently \`${version}\``);
    expect(verify).toContain(`protocol-v${version}`);
    expect(verify).toContain("protocol/allowed_signers");
  });
});

describe("baseline/THIRD_PARTY.md attribution pointer (#191851, #218565)", () => {
  it("points directly to the local Template A through D sections rather than broken docs/02 §3.3", () => {
    const thirdParty = read("baseline/THIRD_PARTY.md");
    const current = read("baseline/CURRENT").trim();
    expect(thirdParty).not.toContain("docs/02 §3.3");
    expect(thirdParty).toContain("#template-a-link-and-pin-in-document-licence-or-no-licence");
    expect(thirdParty).toContain("#template-d-apache-20-and-copyleft-courtesy-credit");
    expect(thirdParty).toContain(`PIN-${current}-net-node`);
    expect(thirdParty).not.toContain("PIN-R1-net-node");
  });
});

describe("docs/parallel-workers.md branch patterns and /me limits (#218703)", () => {
  it("uses real /me limits.leases, cites protocol §6.4, and lists only branches accepted by parseBranch", () => {
    const doc = read("docs/parallel-workers.md");
    expect(doc).toContain("limits.leases");
    expect(doc).not.toContain("limits.active_leases");
    expect(doc).toContain("protocol §6.4");
    expect(doc).not.toContain("protocol §7.2");

    const branchSection = doc.slice(
      doc.indexOf("## 3. Isolate git workspaces"),
      doc.indexOf("## 4. Keep heartbeats"),
    );
    const branchSpecs = [...branchSection.matchAll(/`((?:t|r)\/[^`]+)`/g)].map((m) => m[1]!);
    expect(branchSpecs.length).toBeGreaterThanOrEqual(3);
    for (const spec of branchSpecs) {
      const concrete = spec
        .replaceAll("<TASK-ID>", "TASK-000001")
        .replaceAll("<lease-number>", "123456")
        .replaceAll("<FND-ID>", "FND-000001")
        .replaceAll("<REV-ID>", "REV-000001");
      expect(parseBranch(concrete), `${spec} -> ${concrete}`).toBeDefined();
    }
  });
});

describe("finding-review template duplicate-of ordering (#150105)", () => {
  it("defines earlier for duplicate-of as the lower numeric FND-id", () => {
    const tpl = read("protocol/templates/finding-review.md");
    expect(tpl).toContain("duplicate-of <FND-id>");
    expect(tpl).toMatch(/lower numeric FND-id/i);
  });
});
