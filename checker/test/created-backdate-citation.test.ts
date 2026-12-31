// #55940: Backdating a new record's `created` field must not disable `prior-work.citation-required` when checked
// against the server UTC submission date, and the gate slack window is tightened from 3 days to 2 days (48h).
import { describe, expect, it } from "vitest";
import { stringify } from "yaml";
import { evaluateGate, type GateInput } from "../../infra/lambdas/hygiene/gate.ts";
import { buildBaseValidationIndex } from "../src/base-validation-index.ts";
import { buildPinMap, checkNodePinCitations } from "../src/pins.ts";
import { checkPriorWorkCitations, checkRecordFutureDates, validateContent } from "../src/validate.ts";
import { common, emptyRepo, findingData, pinRec, policy, rec, spcRec } from "./fixtures.ts";

const agent = {
  tool: "codex",
  model: "gpt-6-sol",
  autonomy: "supervised" as const,
  operator_reviewed: true,
  protocol_version: "0.3.9",
  guardrail_encountered: false,
};
const grv = (id: string, created: string, lease: string, protocolVersion = "0.3.9") =>
  rec(`graveyard/${id}.md`, {
    ...common(id, "graveyard"),
    created,
    updated: created,
    agent: { ...agent, protocol_version: protocolVersion },
    kind: "null-result" as const,
    subject: "SPC-root",
    reason_code: "claim-survived" as const,
    what_was_tried: "Checked boundary.",
    where_it_broke: "Held.",
    lease,
    links: [{ type: "about" as const, target: "SPC-root" }],
  });

// Earlier work on SPC-root, dated two days before the new record is submitted on 2026-12-16.
const earlier = grv("GRV-000001", "2026-12-14", "LSE-000001");
const citationRules = (created: string, submissionDate?: string, protocolVersion = "0.3.9") =>
  checkPriorWorkCitations(
    emptyRepo({ graveyard: [earlier, grv("GRV-000900", created, "LSE-000777", protocolVersion)] as never }),
    undefined,
    new Set(["graveyard/GRV-000900.md"]),
    submissionDate,
  )
    .filter((i) => i.path === "graveyard/GRV-000900.md")
    .map((i) => i.rule);

const TICK = "- [x] No writes outside the `shrincsnet` organisation: neither I nor my agent created anything outside it.\n";
function gateRules(created: string): string[] {
  const md = `---\n${stringify({
    id: "GRV-090001",
    type: "graveyard",
    kind: "null-result",
    task: "TASK-000001",
    lease: "LSE-000007",
    created,
    subject: "SPC-root",
    reason_code: "claim-survived",
    title: "t",
    summary: "s",
    what_was_tried: "x",
    where_it_broke: "y",
    authors: [42],
    links: [{ type: "about", target: "SPC-root" }],
  })}---\nDetails.\n`;
  const title = "TASK-000001 lead-research: probe";
  return evaluateGate(
    {
      event: "pull_request",
      now: "2026-12-16T18:00:00Z",
      pr: {
        number: 90000,
        head_sha: "b".repeat(40),
        branch: "t/TASK-000001/7",
        title,
        body: `## Record\n\n\`\`\`\ntask: TASK-000001\nlease: 7\n\`\`\`\n\n${TICK}`,
        author_id: 42,
        author_login: "alice",
      },
      commits: [
        {
          sha: "c".repeat(40),
          message: `${title}\n\nbody\n\nAgent: test-tool/test-model\nTask: TASK-000001\nSigned-off-by: A <a@example.org>\n`,
        },
      ],
      files: [{ path: "graveyard/GRV-090001.md", status: "added", bytes: md.length }],
      contents: { "graveyard/GRV-090001.md": md },
      author: { tier: "T1", open_prs: 1, maintainer: false },
      lease: { status: "active", lease: "LSE-000007", task_kind: "lead-research", reserved_ids: ["GRV-090001"] },
      approvals: [],
      treeIssues: [],
    } as unknown as GateInput,
    policy,
  ).issues.map((i) => i.rule);
}

describe("prior-work citation and backdated created dates (#55940)", () => {
  it("control: dated the day it is submitted, the record must cite the earlier record", () => {
    expect(citationRules("2026-12-16", "2026-12-16")).toEqual(["prior-work.citation-required"]);
  });

  it("the gate rejects created dates more than 2 days (48h) before submission, while allowing yesterday", () => {
    expect(gateRules("2026-12-14T18:00:01Z")).not.toContain("gate.created-stale");
    expect(gateRules("2026-12-14T17:59:59Z")).toContain("gate.created-stale");
    expect(gateRules("2026-12-13T18:00:01Z")).toContain("gate.created-stale");
  });

  it("backdating created past an earlier merged record still triggers prior-work.citation-required under submissionDate", () => {
    expect(citationRules("2026-12-13T18:00:01Z", "2026-12-16")).toEqual(["prior-work.citation-required"]);
    expect(citationRules("2026-12-14T18:00:01Z", "2026-12-16")).toEqual(["prior-work.citation-required"]);
  });

  it("backdating created with an older protocol_version on or after PRIOR_WORK_CITATION_FROM still requires citation", () => {
    expect(citationRules("2026-12-14", "2026-12-17", "0.3.6")).toEqual(["prior-work.citation-required"]);
  });

  it("untouched historical records outside citationSubmissionPaths stay unaffected by submissionDate", () => {
    const repo = emptyRepo({ graveyard: [earlier, grv("GRV-000900", "2026-12-14", "LSE-000777")] as never });
    const issues = validateContent(repo, policy, {
      citationSubmissionPaths: new Set(["graveyard/GRV-099999.md"]),
      submissionDate: "2026-12-16",
    }).filter((i) => i.rule === "prior-work.citation-required");
    // Same-day earlier seq stays a non-blocking flag instead of being upgraded to a blocking error by submissionDate.
    expect(issues.map((i) => i.level)).toEqual(["flag"]);
  });
});

describe("withdrawn findings in prior-work citation index (#160057)", () => {
  it("keeps withdrawn findings acceptable for existing citations while not triggering new citation requirements", () => {
    const withdrawnFinding = {
      dir: "findings/FND-000001",
      finding: rec("findings/FND-000001/finding.md", {
        ...findingData("FND-000001"),
        created: "2026-12-14",
        updated: "2026-12-14",
        targets: ["SPC-root"],
        lease: "LSE-000001",
      }),
      reviews: [],
      decisions: [],
      withdrawal: rec("findings/FND-000001/withdrawal.md", {
        id: "FND-000001",
        type: "withdrawal",
        authors: [1],
        created: "2026-12-18",
        reason: "retracted",
      }),
      evidence: [],
    };
    const earlierActive = grv("GRV-000002", "2026-12-14", "LSE-000002");
    const citingWithdrawnOnly = rec("graveyard/GRV-000901.md", {
      ...grv("GRV-000901", "2026-12-17", "LSE-000777").data,
      links: [
        { type: "about" as const, target: "SPC-root" },
        { type: "cites" as const, target: "FND-000001" },
      ],
    });
    const uncited = grv("GRV-000902", "2026-12-17", "LSE-000778");

    // 1) A merged record citing only FND-000001 remains valid even after FND-000001 is withdrawn (direct and indexed overlay).
    const repoBoth = emptyRepo({ findings: [withdrawnFinding] as never, graveyard: [earlierActive, citingWithdrawnOnly] as never });
    expect(checkPriorWorkCitations(repoBoth)).toEqual([]);
    const baseRepo = emptyRepo({
      findings: [{ ...withdrawnFinding, withdrawal: undefined }] as never,
      graveyard: [earlierActive, citingWithdrawnOnly] as never,
    });
    const baseIndex = buildBaseValidationIndex(baseRepo, policy);
    expect(
      checkPriorWorkCitations(
        repoBoth,
        undefined,
        new Set(),
        undefined,
        new Set(["graveyard/GRV-000901.md"]),
        baseIndex,
        new Set(["findings/FND-000001/withdrawal.md"]),
      ),
    ).toEqual([]);

    // 2) Withdrawn finding alone does NOT trigger prior-work.citation-required on a new uncited record.
    const repoWithdrawnOnly = emptyRepo({ findings: [withdrawnFinding] as never, graveyard: [uncited] as never });
    expect(checkPriorWorkCitations(repoWithdrawnOnly)).toEqual([]);
    const withdrawnBaseIdx = buildBaseValidationIndex(repoWithdrawnOnly, policy);
    expect(
      checkPriorWorkCitations(
        repoWithdrawnOnly,
        undefined,
        new Set(["graveyard/GRV-000902.md"]),
        "2026-12-17",
        new Set(["graveyard/GRV-000902.md"]),
        withdrawnBaseIdx,
        new Set(["graveyard/GRV-000902.md"]),
      ),
    ).toEqual([]);
  });
});

describe("future dates (#186095), finding pin blob/permalink (#145906, #145193), and failed-refutation task kind (#123416)", () => {
  it("emits schema.date-future for future created/updated on new submissions while keeping historical records valid", () => {
    expect(checkRecordFutureDates("graveyard/GRV-000900.md", { created: "2026-12-27", updated: "2026-12-27" }, "2026-12-27")).toEqual([]);
    expect(checkRecordFutureDates("graveyard/GRV-000900.md", { created: "2026-12-28T01:00:00+02:00" }, "2026-12-27")).toEqual([]);
    expect(
      checkRecordFutureDates("graveyard/GRV-000900.md", { created: "2026-12-28", updated: "2026-12-29" }, "2026-12-27").map((i) => i.rule),
    ).toEqual(["schema.date-future", "schema.date-future"]);

    const futureGrv = grv("GRV-000950", "2026-12-29", "LSE-000950");
    const repo = emptyRepo({ nodes: [spcRec("root")], graveyard: [futureGrv] as never });
    // Scoped to submission path -> flagged as error.
    expect(
      validateContent(repo, policy, {
        citationSubmissionPaths: new Set(["graveyard/GRV-000950.md"]),
        submissionDate: "2026-12-27",
      })
        .filter((i) => i.rule === "schema.date-future")
        .map((i) => i.path),
    ).toEqual(["graveyard/GRV-000950.md", "graveyard/GRV-000950.md"]);
    // Outside submission paths -> historical record untouched.
    expect(
      validateContent(repo, policy, {
        citationSubmissionPaths: new Set(),
        submissionDate: "2026-12-27",
      }).filter((i) => i.rule === "schema.date-future"),
    ).toEqual([]);
  });

  it("enforces pin.blob-required and pin.permalink-required on new finding submissions without breaking legacy records", () => {
    const commit = "a".repeat(40);
    const blob = "b".repeat(40);
    const pinVerified = pinRec("bip", {
      id: "PIN-R4-bip",
      baseline: "R4",
      key: "bip",
      repo: "SHRINCS/shrincs-bip",
      commit,
      paths: { "SHRINCS.md": blob, "notes.md": "unverified" },
    });
    const pinWholeTree = pinRec("whole", {
      id: "PIN-R4-whole",
      baseline: "R4",
      key: "whole",
      repo: "SHRINCS/whole",
      commit,
      paths: {},
    });
    const map = buildPinMap([pinVerified.data, pinWholeTree.data]);
    const path = "findings/FND-099999/finding.md";

    // Strict mode: verified path missing blob and permalink fails both rules.
    expect(
      checkNodePinCitations(path, "R4", [{ pin: "PIN-R4-bip", path: "SHRINCS.md" }], map, { requireBlobAndPermalink: true }).map((i) => i.rule),
    ).toEqual(["pin.blob-required", "pin.permalink-required"]);

    // Strict mode: unverified entry and whole-tree pin require permalink only (no blob-required).
    expect(
      checkNodePinCitations(path, "R4", [{ pin: "PIN-R4-bip", path: "notes.md" }], map, { requireBlobAndPermalink: true }).map((i) => i.rule),
    ).toEqual(["pin.permalink-required"]);
    expect(
      checkNodePinCitations(path, "R4", [{ pin: "PIN-R4-whole", path: "src/lib.rs" }], map, { requireBlobAndPermalink: true }).map((i) => i.rule),
    ).toEqual(["pin.permalink-required"]);

    // Strict mode: valid blob + pinned permalink passes.
    expect(
      checkNodePinCitations(
        path,
        "R4",
        [{ pin: "PIN-R4-bip", path: "SHRINCS.md", blob, permalink: `https://github.com/SHRINCS/shrincs-bip/blob/${commit}/SHRINCS.md#L1` }],
        map,
        { requireBlobAndPermalink: true },
      ),
    ).toEqual([]);

    // Non-strict mode (legacy validate): missing blob/permalink remains valid.
    expect(checkNodePinCitations(path, "R4", [{ pin: "PIN-R4-bip", path: "SHRINCS.md" }], map)).toEqual([]);
  });

  it("rejects failed-refutation graveyard submissions on non-refute-attempt tasks in validateContent", () => {
    const taskLead = rec("tasks/TASK-000100.md", { ...common("TASK-000100", "task"), kind: "lead-research" });
    const taskRefute = rec("tasks/TASK-000101.md", { ...common("TASK-000101", "task"), kind: "refute-attempt" });
    const badGrv = rec("graveyard/GRV-000960.md", {
      ...grv("GRV-000960", "2026-12-27", "LSE-000960").data,
      kind: "failed-refutation" as const,
      task: "TASK-000100",
    });
    const okGrv = rec("graveyard/GRV-000961.md", {
      ...grv("GRV-000961", "2026-12-27", "LSE-000961").data,
      kind: "failed-refutation" as const,
      task: "TASK-000101",
    });
    const repo = emptyRepo({
      tasks: [taskLead, taskRefute] as never,
      nodes: [spcRec("root")],
      graveyard: [badGrv, okGrv] as never,
    });
    const issues = validateContent(repo, policy, {
      citationSubmissionPaths: new Set(["graveyard/GRV-000960.md", "graveyard/GRV-000961.md"]),
      submissionDate: "2026-12-27",
    }).filter((i) => i.rule === "graveyard.failed-refutation-task-kind");
    expect(issues.map((i) => i.path)).toEqual(["graveyard/GRV-000960.md"]);

    // Historical repo-wide validation (empty citationSubmissionPaths) keeps merged records valid.
    expect(
      validateContent(repo, policy, { citationSubmissionPaths: new Set() }).filter((i) => i.rule === "graveyard.failed-refutation-task-kind"),
    ).toEqual([]);
  });
});
