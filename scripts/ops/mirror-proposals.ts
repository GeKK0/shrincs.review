#!/usr/bin/env bun
/**
 * End-to-end curated mirror proposal & Draft PR consolidation runner (`scripts/ops/mirror-proposals.ts`).
 *
 * Implements the full `Rob1Ham/shrincs-bip` workflow automatically for any mirror in `config/mirrors.yaml`:
 *  1. Strictly screens live `accepted` findings (`findingBelongsToMirror()`), skipping findings already covered
 *     by an open curated Draft PR or grouped Decision Issue.
 *  2. Runs Bedrock 3-bucket consolidation triage (`draft_pr` | `decision_issue` | `dossier_only`).
 *  3. Synthesizes minimal patches in a zero-secret disposable sandbox, runs the repo's real `test_command`,
 *     gates via ADR 0048 `checkPatchCandidate()` + Protocol F5 `lintMirrorText()`, and runs a 3-way combined
 *     compatibility check across verified proposals.
 *  4. Pushes `proposal/<slug>` branches, opens color-labeled Draft PRs and grouped Decision Issues, consolidates
 *     (closes with backlink) superseded raw 1-to-1 issues, publishes the per-proposal evidence bundle at a pinned
 *     `review-evidence` commit, publishes the `review-dossier` branch (`review/README.md`, `review/decisions.md`,
 *     `review/screening.tsv`, `review/validation.md`), and updates DynamoDB tracking.
 *  5. Before publishing, verifies every mirror link against the publish-time tree index (main, `review-dossier`,
 *     pinned evidence commit, and only pushed proposal branches); unavailable links are omitted from rendered
 *     bodies instead of dropping the proposal. Already-published PR/issue bodies with dead mirror links are repaired
 *     the same way on each run.
 *
 * Usage:
 *   bun scripts/ops/mirror-proposals.ts --only ext-bdk-hashcover [--max-prs 8] [--max-decisions 5] [--dry-run]
 *   bun scripts/ops/mirror-proposals.ts --all [--max-prs 6] [--consolidate]
 */
import { execFileSync, spawnSync } from "node:child_process";
import { randomUUID } from "node:crypto";
import { chmodSync, existsSync, lstatSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { homedir, tmpdir } from "node:os";
import { dirname, isAbsolute, join, resolve, sep } from "node:path";
import { signInternal } from "../../checker/src/internal-hmac.ts";
import {
  MIRROR_LABELS,
  createMirrorLinkTargetExists,
  extractMirrorFindingIds,
  lintMirrorText,
  sanitizeMirrorOutbound,
  mirrorLabelsForFinding,
} from "../../checker/src/mirror-docs.ts";
import {
  loadMirrorsConfig,
  routeFindingToStackedPr,
  type MirrorEntryConfig,
  type MirrorStackedPrConfig,
} from "../../checker/src/mirrors.ts";
import { makeLogger } from "../../infra/lambdas/lib/env.ts";
import { makeBedrockConverseComplete } from "../../infra/lambdas/mirror-sync/bedrock.ts";
import { makeDefaultAwsDdbStateClient } from "../../infra/lambdas/mirror-sync/ddb.ts";
import { fetchMirrorSnapshot } from "../../infra/lambdas/mirror-sync/snapshot-source.ts";
import {
  renderCuratedDraftPrBody,
  renderGroupedDecisionIssue,
  renderReviewDossierFiles,
  renderReviewEvidenceBundle,
  type PublishedDecisionLink,
  type PublishedPrLink,
} from "../../infra/mirror-patcher/src/render-proposal.ts";
import {
  REVIEW_DOSSIER_FILES,
  buildPublishLinkTrees,
  collectMirrorLinkRefs,
  planExistingBodyRemediation,
  preparePublishedBody,
} from "../../infra/mirror-patcher/src/publish-links.ts";
import {
  buildZeroSecretSandboxEnv,
  checkCombinedCompatibility,
  synthesizeAndVerifyProposal,
  verifyBaselineTestCommand,
} from "../../infra/mirror-patcher/src/sandbox.ts";
import { enrichFindingsWithPaths, runMirrorTriage } from "../../infra/mirror-patcher/src/triage.ts";
import type { ProposalPlan, ScreenedFindingEntry, TriageBucket, VerifiedProposal } from "../../infra/mirror-patcher/src/types.ts";
import {
  collectAcceptedFindingsFromSnapshot,
  isMirrorBotAuthor,
  loadActivePins,
  type PublicSnapshotData,
} from "../../infra/mirror-worker/src/runtime.ts";
import { persistMirrorSyncState } from "../../infra/mirror-worker/src/state.ts";
import type { MirrorRunReport, MirrorSyncSummary } from "../../infra/mirror-worker/src/sync.ts";

const DEFAULT_REGION = process.env.AWS_REGION ?? "us-east-1";
const DEFAULT_SITE_ORIGIN = process.env.SITE_ORIGIN ?? "https://shrincs.review";
const DEFAULT_API_BASE = process.env.TASK_API_BASE ?? "https://shrincs.review";
const DEFAULT_BROKER_FN = process.env.BROKER_FUNCTION_NAME ?? "shrincs-review-broker-mirror-sync";
const DEFAULT_STATE_TABLE = process.env.STATE_TABLE ?? "shrincs-review-mirror-state";
const DEFAULT_HMAC_SECRET_ID = process.env.INTERNAL_HMAC_SECRET_ARN ?? "shrincs-review/internal-hmac";
const DEFAULT_MIRROR_BOT_LOGINS = ["shrincs-mirror-bot[bot]"] as const;

/** True when `stacked_prs` declares multiple independent leaf PR branches (e.g. parallel upstream PRs off `main`). */
export function hasSiblingStackedPrs(mirror: MirrorEntryConfig): boolean {
  const stack = mirror.stacked_prs ?? [];
  if (stack.length <= 1) return false;
  const parentBranches = new Set(stack.map((sp) => sp.base_branch));
  const leaves = stack.filter((sp) => !parentBranches.has(sp.head_branch));
  return leaves.length > 1;
}

/** Base branch targeted by proposals/dossiers: top stacked PR branch for linear stacks, `main` for sibling-PR mirrors or non-stacked mirrors. */
export function resolveMirrorBaseBranch(mirror: MirrorEntryConfig): string {
  const stack = mirror.stacked_prs ?? [];
  if (stack.length === 0 || hasSiblingStackedPrs(mirror)) return "main";
  return stack[stack.length - 1]!.head_branch;
}

/** Resolve the owning `MirrorStackedPrConfig` for a set of findings on a `stacked_prs` mirror. */
export function resolveProposalTargetPr(
  mirror: MirrorEntryConfig,
  findings: ReadonlyArray<{ findingId: string; pinKey: string; pinnedPaths?: ReadonlyArray<{ path: string; lines?: string }> }>,
): MirrorStackedPrConfig | null {
  const stack = mirror.stacked_prs ?? [];
  if (stack.length === 0) return null;
  if (!hasSiblingStackedPrs(mirror)) return stack[stack.length - 1]!;
  const counts = new Map<string, { pr: MirrorStackedPrConfig; count: number }>();
  for (const f of findings) {
    const pins =
      f.pinnedPaths && f.pinnedPaths.length > 0
        ? f.pinnedPaths.map((p) => ({ pin: f.pinKey, path: p.path, lines: p.lines }))
        : [{ pin: f.pinKey }];
    const decision = routeFindingToStackedPr({ findingId: f.findingId, pins }, mirror);
    if (decision) {
      const cur = counts.get(decision.stackedPr.id);
      counts.set(decision.stackedPr.id, { pr: decision.stackedPr, count: (cur?.count ?? 0) + 1 });
    }
  }
  let best: { pr: MirrorStackedPrConfig; count: number } | null = null;
  for (const entry of counts.values()) {
    if (!best || entry.count > best.count) best = entry;
  }
  return best?.pr ?? stack[0]!;
}

const HARDENED_GIT_ARGS = [
  "-c",
  "core.hooksPath=/dev/null",
  "-c",
  "core.fsmonitor=false",
  "-c",
  "core.symlinks=false",
  "-c",
  "core.quotePath=false",
] as const;

export function resolveMirrorCacheBase(env: NodeJS.ProcessEnv = process.env): string {
  const xdg = env.XDG_CACHE_HOME?.trim();
  const base = xdg ? join(xdg, "shrincs-mirror") : join(homedir(), ".cache", "shrincs-mirror");
  mkdirSync(base, { recursive: true, mode: 0o700 });
  chmodSync(base, 0o700);
  return base;
}

function resolveCacheRoot(): string {
  const root = process.env.MIRROR_CACHE_ROOT?.trim() || join(resolveMirrorCacheBase(), "caches");
  mkdirSync(root, { recursive: true, mode: 0o700 });
  chmodSync(root, 0o700);
  return root;
}

export function gitHubAuthEnv(token: string): Record<string, string> {
  const basic = Buffer.from(`x-access-token:${token}`).toString("base64");
  return {
    GIT_CONFIG_COUNT: "1",
    GIT_CONFIG_KEY_0: "http.https://github.com/.extraheader",
    GIT_CONFIG_VALUE_0: `AUTHORIZATION: basic ${basic}`,
  };
}

interface CliArgs {
  repoRoot: string;
  only?: string[];
  all: boolean;
  maxPrsPerMirror: number;
  maxDecisionsPerMirror: number;
  modelId: string;
  consolidate: boolean;
  skipDossier: boolean;
  triageOnly: boolean;
  verifyToolchains: boolean;
  skipPreflight: boolean;
  includeReviewNeeded: boolean;
  dryRun: boolean;
  testTimeoutSec: number;
}

function parseArgs(argv: string[]): CliArgs {
  const out: CliArgs = {
    repoRoot: resolve(import.meta.dirname, "..", ".."),
    all: false,
    maxPrsPerMirror: 8,
    maxDecisionsPerMirror: 5,
    modelId: process.env.MIRROR_PROPOSAL_MODEL ?? "us.anthropic.claude-sonnet-5-5",
    consolidate: true,
    skipDossier: false,
    triageOnly: false,
    verifyToolchains: false,
    skipPreflight: false,
    includeReviewNeeded: false,
    dryRun: false,
    testTimeoutSec: 300,
  };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i]!;
    const val = (): string => {
      const v = argv[++i];
      if (!v) throw new Error(`${a} requires a value`);
      return v;
    };
    switch (a) {
      case "--repo-root": out.repoRoot = resolve(val()); break;
      case "--only": out.only = val().split(",").map((s) => s.trim()).filter(Boolean); break;
      case "--all": out.all = true; break;
      case "--max-prs": out.maxPrsPerMirror = Number.parseInt(val(), 10); break;
      case "--max-decisions": out.maxDecisionsPerMirror = Number.parseInt(val(), 10); break;
      case "--model": out.modelId = val(); break;
      case "--no-consolidate": out.consolidate = false; break;
      case "--consolidate": out.consolidate = true; break;
      case "--skip-dossier": out.skipDossier = true; break;
      case "--triage-only": out.triageOnly = true; break;
      case "--verify-toolchains": out.verifyToolchains = true; break;
      case "--skip-preflight": out.skipPreflight = true; break;
      case "--include-review-needed": out.includeReviewNeeded = true; break;
      case "--dry-run": out.dryRun = true; break;
      case "--test-timeout": out.testTimeoutSec = Number.parseInt(val(), 10); break;
      default: throw new Error(`Unknown flag: ${a}`);
    }
  }
  return out;
}

const tokenCache = new Map<string, string>();
function getMirrorToken(mirrorRepo: string): string {
  const hit = tokenCache.get(mirrorRepo);
  if (hit) return hit;
  const shmBase = existsSync("/dev/shm") ? "/dev/shm" : tmpdir();
  const secretDir = mkdtempSync(join(shmBase, "shrincs-prop-broker-"));
  chmodSync(secretDir, 0o700);
  const p = join(secretDir, "response.json");
  try {
    execFileSync(
      "aws",
      [
        "lambda",
        "invoke",
        "--region",
        DEFAULT_REGION,
        "--function-name",
        DEFAULT_BROKER_FN,
        "--cli-binary-format",
        "raw-in-base64-out",
        "--payload",
        JSON.stringify({ action: "token", repo: mirrorRepo }),
        p,
      ],
      { stdio: "ignore" },
    );
    const parsed = JSON.parse(readFileSync(p, "utf8")) as { token?: string; errorMessage?: string };
    if (!parsed.token) throw new Error(`Broker minted no token for ${mirrorRepo}: ${parsed.errorMessage ?? "unknown"}`);
    tokenCache.set(mirrorRepo, parsed.token);
    return parsed.token;
  } finally {
    rmSync(secretDir, { recursive: true, force: true });
  }
}

function getInternalHmacSecret(): string {
  return execFileSync(
    "aws",
    [
      "secretsmanager",
      "get-secret-value",
      "--region",
      DEFAULT_REGION,
      "--secret-id",
      DEFAULT_HMAC_SECRET_ID,
      "--query",
      "SecretString",
      "--output",
      "text",
    ],
    { encoding: "utf8" },
  ).trim();
}

async function ghApi<T>(mirrorRepo: string, method: string, path: string, body?: unknown): Promise<T> {
  const tok = getMirrorToken(mirrorRepo);
  const res = await fetch(`https://api.github.com${path}`, {
    method,
    headers: {
      Authorization: `Bearer ${tok}`,
      Accept: "application/vnd.github+json",
      "X-GitHub-Api-Version": "2022-11-28",
      "User-Agent": "shrincs-mirror-proposals",
      ...(body !== undefined ? { "Content-Type": "application/json" } : {}),
    },
    ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
  });
  if (!res.ok) {
    throw new Error(`GitHub ${method} ${path} failed (${res.status}): ${(await res.text()).slice(0, 300)}`);
  }
  if (res.status === 204) return undefined as T;
  return (await res.json()) as T;
}

async function ensureMirrorLabels(mirrorRepo: string, mirror?: MirrorEntryConfig): Promise<void> {
  const existing = await ghApi<Array<{ name: string; color?: string; description?: string | null }>>(
    mirrorRepo,
    "GET",
    `/repos/${mirrorRepo}/labels?per_page=100`,
  );
  const byLower = new Map(existing.map((l) => [l.name.toLowerCase(), l]));
  const prLabels = (mirror?.stacked_prs ?? [])
    .filter((s) => s.label)
    .map((s) => ({
      name: s.label!,
      color: "1d76db",
      description: `Commentary and proposals isolated strictly to Upstream PR ${s.upstream_pr}`,
    }));
  for (const l of [...MIRROR_LABELS, ...prLabels]) {
    const cur = byLower.get(l.name.toLowerCase());
    if (!cur) {
      await ghApi(mirrorRepo, "POST", `/repos/${mirrorRepo}/labels`, { name: l.name, color: l.color, description: l.description });
    } else if (cur.color?.toLowerCase() !== l.color.toLowerCase() || (cur.description ?? "") !== l.description) {
      await ghApi(mirrorRepo, "PATCH", `/repos/${mirrorRepo}/labels/${encodeURIComponent(cur.name)}`, {
        new_name: l.name,
        color: l.color,
        description: l.description,
      });
    }
  }
}

export interface MirrorGitHubItem {
  number: number;
  title: string;
  state: "open" | "closed";
  html_url: string;
  body: string;
  isPr: boolean;
  headRef?: string;
  labels: string[];
  findingIds: string[];
  proposalSlug: string | null;
  authoredByMirrorBot: boolean;
}

export interface RawMirrorIssueItem {
  number: number;
  title: string;
  state: "open" | "closed";
  html_url: string;
  body?: string;
  user?: { login?: string } | null;
  pull_request?: unknown;
  head?: { ref?: string; repo?: { full_name?: string } | null } | null;
  labels?: Array<{ name?: string } | string>;
}

export interface RawMirrorPullItem {
  number: number;
  user?: { login?: string } | null;
  head?: { ref?: string; repo?: { full_name?: string } | null } | null;
}

/**
 * SEC-13: Filter mirror issues/PRs strictly to items authored by the mirror bot
 * (`shrincs-mirror-bot[bot]` by default) and, for PRs, originating from `mirrorRepo` itself.
 */
export function filterTrustedOpenMirrorItems(
  mirrorRepo: string,
  issues: readonly RawMirrorIssueItem[],
  pullsByNumber?: ReadonlyMap<number, RawMirrorPullItem>,
  botLogins: readonly string[] = DEFAULT_MIRROR_BOT_LOGINS,
): MirrorGitHubItem[] {
  const allowedBots = new Set(botLogins.map((b) => b.trim().toLowerCase()));
  const expectedRepo = mirrorRepo.trim().toLowerCase();
  const out: MirrorGitHubItem[] = [];
  for (const i of issues) {
    const author = i.user?.login?.trim().toLowerCase() ?? "";
    if (!author || !allowedBots.has(author)) continue;

    const isPr = Boolean(i.pull_request);
    let headRef: string | undefined;
    if (isPr) {
      const prMeta = pullsByNumber?.get(i.number);
      const headRepo = i.head?.repo?.full_name ?? prMeta?.head?.repo?.full_name ?? "";
      if (!headRepo || headRepo.trim().toLowerCase() !== expectedRepo) continue;
      if (prMeta) {
        const prAuthor = prMeta.user?.login?.trim().toLowerCase() ?? "";
        if (!prAuthor || !allowedBots.has(prAuthor)) continue;
      }
      headRef = i.head?.ref ?? prMeta?.head?.ref;
    }

    const body = i.body ?? "";
    const findingIds = extractMirrorFindingIds(body);
    const slugMatch = /<!--\s*shrincs-proposal-slug:\s*([^\s]+)\s*-->/i.exec(body);
    const labels = (i.labels ?? []).map((l) => (typeof l === "string" ? l : l.name ?? "")).filter(Boolean);
    const authoredByMirrorBot = allowedBots.has(author) || isMirrorBotAuthor(i.user?.login);
    out.push({
      number: i.number,
      title: i.title,
      state: i.state,
      html_url: i.html_url,
      body,
      isPr,
      ...(headRef ? { headRef } : {}),
      labels,
      findingIds,
      proposalSlug: slugMatch ? slugMatch[1]! : null,
      authoredByMirrorBot,
    });
  }
  return out;
}

async function listOpenMirrorItems(mirrorRepo: string): Promise<MirrorGitHubItem[]> {
  const rawIssues: RawMirrorIssueItem[] = [];
  for (let page = 1; page <= 20; page++) {
    const batch = await ghApi<RawMirrorIssueItem[]>(
      mirrorRepo,
      "GET",
      `/repos/${mirrorRepo}/issues?state=open&per_page=100&page=${page}`,
    );
    rawIssues.push(...batch);
    if (batch.length < 100) break;
  }

  const botLogins = process.env.MIRROR_BOT_LOGINS
    ? process.env.MIRROR_BOT_LOGINS.split(",").map((s) => s.trim()).filter(Boolean)
    : DEFAULT_MIRROR_BOT_LOGINS;
  const allowedBots = new Set(botLogins.map((b) => b.toLowerCase()));
  const needsPullMetadata = rawIssues.some(
    (i) => Boolean(i.pull_request) && allowedBots.has(i.user?.login?.trim().toLowerCase() ?? "") && !i.head?.repo?.full_name,
  );
  const pullsByNumber = new Map<number, RawMirrorPullItem>();
  if (needsPullMetadata) {
    for (let page = 1; page <= 20; page++) {
      const batch = await ghApi<RawMirrorPullItem[]>(
        mirrorRepo,
        "GET",
        `/repos/${mirrorRepo}/pulls?state=open&per_page=100&page=${page}`,
      );
      for (const pr of batch) pullsByNumber.set(pr.number, pr);
      if (batch.length < 100) break;
    }
  }

  return filterTrustedOpenMirrorItems(mirrorRepo, rawIssues, pullsByNumber, botLogins);
}

async function fetchExistingScreeningRows(mirrorRepo: string): Promise<ScreenedFindingEntry[]> {
  const out: ScreenedFindingEntry[] = [];
  try {
    const file = await ghApi<{ content?: string }>(
      mirrorRepo,
      "GET",
      `/repos/${mirrorRepo}/contents/review/screening.tsv?ref=review-dossier`,
    );
    const tsv = Buffer.from(file.content ?? "", "base64").toString("utf8");
    for (const line of tsv.split(/\r?\n/).slice(1)) {
      const cols = line.split("\t");
      const fid = cols[0]?.trim().toUpperCase();
      const bucket = cols[3]?.trim() as TriageBucket | undefined;
      if (!fid || (bucket !== "draft_pr" && bucket !== "decision_issue" && bucket !== "dossier_only")) continue;
      out.push({
        findingId: fid,
        severity: cols[1]?.trim() || "informational",
        findingType: cols[2]?.trim() || "doc-issue",
        bucket,
        proposalSlug: cols[4]?.trim() || null,
        reason: cols[5]?.trim() || "",
      });
    }
  } catch {
    // review-dossier branch may not exist yet
  }
  return out;
}

async function notifyApiPublished(
  internalHmacSecret: string,
  entry: {
    finding_id: string;
    mirror_key: string;
    mirror_repo: string;
    kind: "issue" | "draft-pr" | "fix-pr";
    github_number: number;
    github_url: string;
    branch: string | null;
    pinned_commit: string;
    state?: "open" | "closed";
  },
): Promise<void> {
  const payload = { type: "mirror.published", state: entry.state ?? "open", ...entry };
  const body = JSON.stringify(payload);
  const path = "/internal/events";
  for (let attempt = 0; attempt < 3; attempt++) {
    const ts = String(Math.floor(Date.now() / 1000));
    const delivery = `mirror-prop-${entry.finding_id}-${entry.mirror_key}-${entry.github_number}-${payload.state}-${ts}-${randomUUID().slice(0, 8)}`;
    const headers = signInternal(internalHmacSecret, ts, delivery, body, { method: "POST", pathWithQuery: path });
    const res = await fetch(`${DEFAULT_API_BASE.replace(/\/$/, "")}${path}`, {
      method: "POST",
      headers: { "Content-Type": "application/json", ...headers },
      body,
    });
    if (res.ok) return;
    if ((res.status === 502 || res.status === 503 || res.status === 504) && attempt < 2) {
      await new Promise((r) => setTimeout(r, 800 * (attempt + 1)));
      continue;
    }
    console.warn(`[mirror-proposals] WARN POST /internal/events for ${entry.finding_id} returned ${res.status}`);
    return;
  }
}

function runGit(args: string[], cwd: string, input?: string, extraEnv?: Record<string, string>): string {
  const env = {
    ...buildZeroSecretSandboxEnv(),
    GIT_AUTHOR_NAME: "shrincs-mirror-bot",
    GIT_AUTHOR_EMAIL: "ops+mirror@shrincs.review",
    GIT_COMMITTER_NAME: "shrincs-mirror-bot",
    GIT_COMMITTER_EMAIL: "ops+mirror@shrincs.review",
    ...(extraEnv ?? {}),
  };
  const r = spawnSync("git", [...HARDENED_GIT_ARGS, ...args], { cwd, input, encoding: "utf8", maxBuffer: 10 * 1024 * 1024, env });
  if (r.status !== 0) {
    const cleanErr = (r.stderr || r.stdout || "")
      .replace(/x-access-token:[^@]+@/g, "x-access-token:***@")
      .replace(/AUTHORIZATION:\s*basic\s+\S+/gi, "AUTHORIZATION: basic ***");
    throw new Error(`git ${args[0]} failed: ${cleanErr.slice(0, 400)}`);
  }
  return (r.stdout ?? "").trim();
}

function prepareMirrorClone(mirrorRepo: string, baseBranch = "main"): string {
  const root = join(resolveMirrorCacheBase(), "clones");
  mkdirSync(root, { recursive: true, mode: 0o700 });
  chmodSync(root, 0o700);
  const suffix = baseBranch === "main" ? "" : `--${baseBranch.replace(/[^A-Za-z0-9._-]+/g, "_")}`;
  const dir = join(root, `${mirrorRepo.split("/")[1]!}${suffix}`);
  const url = `https://github.com/${mirrorRepo}.git`;
  if (!existsSync(join(dir, ".git"))) {
    rmSync(dir, { recursive: true, force: true });
    runGit(["clone", "--quiet", "--depth=1", "--branch", baseBranch, url, dir], root);
  } else {
    runGit(["fetch", "--quiet", "--depth=1", "origin", `${baseBranch}:refs/remotes/origin/${baseBranch}`], dir);
    runGit(["checkout", "--quiet", "-B", baseBranch, `origin/${baseBranch}`], dir);
    runGit(["clean", "--quiet", "-fd"], dir);
  }
  return dir;
}

function pushProposalBranch(mirrorRepo: string, mirrorCloneDir: string, verified: VerifiedProposal, baseBranch = "main"): void {
  const scratch = mkdtempSync(join(tmpdir(), "shrincs-push-"));
  chmodSync(scratch, 0o700);
  try {
    runGit(["clone", "--quiet", "--no-hardlinks", mirrorCloneDir, scratch], tmpdir());
    runGit(["checkout", "--quiet", "-B", verified.branch, baseBranch], scratch);
    runGit(["apply", "-"], scratch, verified.unifiedDiff);
    runGit(["add", "-A"], scratch);
    runGit(["commit", "--quiet", "-m", verified.commitMessage], scratch);
    const tok = getMirrorToken(mirrorRepo);
    const dstUrl = `https://github.com/${mirrorRepo}.git`;
    runGit(["push", "--quiet", "-f", dstUrl, `HEAD:refs/heads/${verified.branch}`], scratch, undefined, gitHubAuthEnv(tok));
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
}

function listGitTreeFiles(cwd: string, ref: string): string[] | null {
  const r = spawnSync("git", [...HARDENED_GIT_ARGS, "ls-tree", "-r", "--name-only", ref], {
    cwd,
    encoding: "utf8",
    maxBuffer: 10 * 1024 * 1024,
    env: buildZeroSecretSandboxEnv(),
  });
  if (r.status !== 0) return null;
  return (r.stdout ?? "")
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);
}

function listProposalBranchFiles(mirrorCloneDir: string, verified: VerifiedProposal, baseBranch = "main"): string[] | null {
  const scratch = mkdtempSync(join(tmpdir(), "shrincs-linkcheck-"));
  try {
    runGit(["clone", "--quiet", "--no-hardlinks", mirrorCloneDir, scratch], tmpdir());
    runGit(["checkout", "--quiet", "-B", verified.branch, baseBranch], scratch);
    runGit(["apply", "-"], scratch, verified.unifiedDiff);
    runGit(["add", "-A"], scratch);
    const r = spawnSync("git", [...HARDENED_GIT_ARGS, "ls-files"], {
      cwd: scratch,
      encoding: "utf8",
      maxBuffer: 10 * 1024 * 1024,
      env: buildZeroSecretSandboxEnv(),
    });
    if (r.status !== 0) return null;
    return (r.stdout ?? "")
      .split(/\r?\n/)
      .map((line) => line.trim())
      .filter(Boolean);
  } catch {
    return null;
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
}

/** Write a file inside a clone only after confirming every path component is a non-symlink within rootDir. */
export function writeSafeCloneFile(rootDir: string, relPath: string, content: string): void {
  if (typeof relPath !== "string" || relPath.length === 0) {
    throw new Error("mirror file path must be non-empty");
  }
  if (relPath.includes("\0")) {
    throw new Error("mirror file path must not contain NUL bytes");
  }
  if (isAbsolute(relPath)) {
    throw new Error(`mirror file path must be relative: ${relPath}`);
  }
  const parts = relPath.split("/");
  if (parts.length === 0 || parts.some((p) => p === "" || p === "." || p === "..")) {
    throw new Error(`mirror file path contains an unsafe segment: ${relPath}`);
  }
  const root = resolve(rootDir);
  let current = root;
  for (const part of parts) {
    current = join(current, part);
    let st;
    try {
      st = lstatSync(current);
    } catch (err) {
      if ((err as NodeJS.ErrnoException).code === "ENOENT") continue;
      throw err;
    }
    if (st.isSymbolicLink()) {
      throw new Error(`mirror file path traverses a symlink: ${relPath}`);
    }
  }
  if (current !== root && !current.startsWith(root + sep)) {
    throw new Error(`mirror file path escapes clone root: ${relPath}`);
  }
  mkdirSync(dirname(current), { recursive: true });
  writeFileSync(current, content, "utf8");
}

function pushDossierBranch(mirrorRepo: string, mirrorCloneDir: string, files: Record<string, string>, baseBranch = "main"): void {
  const scratch = mkdtempSync(join(tmpdir(), "shrincs-dossier-"));
  chmodSync(scratch, 0o700);
  try {
    runGit(["clone", "--quiet", "--no-hardlinks", mirrorCloneDir, scratch], tmpdir());
    runGit(["checkout", "--quiet", "-B", "review-dossier", baseBranch], scratch);
    for (const [rel, content] of Object.entries(files)) {
      writeSafeCloneFile(scratch, rel, content);
    }
    runGit(["add", "review"], scratch);
    runGit(["commit", "--quiet", "-m", "Update review-dossier screening index, decisions, and validation"], scratch);
    const tok = getMirrorToken(mirrorRepo);
    const dstUrl = `https://github.com/${mirrorRepo}.git`;
    runGit(["push", "--quiet", "-f", dstUrl, "HEAD:refs/heads/review-dossier"], scratch, undefined, gitHubAuthEnv(tok));
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
}

function pushEvidenceBundle(
  mirrorRepo: string,
  mirrorCloneDir: string,
  files: Record<string, string>,
  baseBranch = "main",
): { ref: string; files: string[] } {
  const scratch = mkdtempSync(join(tmpdir(), "shrincs-evidence-"));
  chmodSync(scratch, 0o700);
  try {
    runGit(["clone", "--quiet", "--no-hardlinks", mirrorCloneDir, scratch], tmpdir());
    const tok = getMirrorToken(mirrorRepo);
    const dstUrl = `https://github.com/${mirrorRepo}.git`;
    const authEnv = gitHubAuthEnv(tok);
    // Keep the stable branch fast-forward-only: resume from origin/review-evidence when present.
    const fetchExisting = spawnSync("git", [...HARDENED_GIT_ARGS, "fetch", "--quiet", "--depth=1", dstUrl, "refs/heads/review-evidence"], {
      cwd: scratch,
      encoding: "utf8",
      env: { ...buildZeroSecretSandboxEnv(), ...authEnv },
    });
    if (fetchExisting.status === 0) {
      runGit(["checkout", "--quiet", "-B", "review-evidence", "FETCH_HEAD"], scratch);
    } else {
      runGit(["checkout", "--quiet", "-B", "review-evidence", baseBranch], scratch);
    }
    for (const [rel, content] of Object.entries(files)) {
      writeSafeCloneFile(scratch, rel, content);
    }
    runGit(["add", "review"], scratch);
    runGit(["commit", "--quiet", "--allow-empty", "-m", "Publish review evidence bundle"], scratch);
    const commit = runGit(["rev-parse", "HEAD"], scratch);
    runGit(["push", "--quiet", dstUrl, "HEAD:refs/heads/review-evidence"], scratch, undefined, authEnv);
    return { ref: commit, files: Object.keys(files).sort() };
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
}

async function remediateExistingBodies(opts: {
  mirrorRepo: string;
  items: readonly MirrorGitHubItem[];
  baseTrees: ReadonlyMap<string, readonly string[]>;
}): Promise<{ repaired: number; omitted: number }> {
  if (opts.items.length === 0) return { repaired: 0, omitted: 0 };
  const trees = new Map(opts.baseTrees);
  const refs = collectMirrorLinkRefs(
    opts.items.map((item) => item.body),
    opts.mirrorRepo,
  );
  for (const ref of refs) {
    if (trees.has(ref)) continue;
    try {
      const tree = await ghApi<{ tree?: Array<{ path?: string; type?: string }> }>(
        opts.mirrorRepo,
        "GET",
        `/repos/${opts.mirrorRepo}/git/trees/${encodeURIComponent(ref)}?recursive=1`,
      );
      const files = (tree.tree ?? [])
        .filter((entry) => entry.type === "blob" && typeof entry.path === "string")
        .map((entry) => entry.path!);
      trees.set(ref, files);
    } catch {
      // Unknown/unavailable ref stays absent so the link fails closed and is omitted.
    }
  }
  const targetExists = createMirrorLinkTargetExists(trees);
  const updates = planExistingBodyRemediation(opts.items, { mirrorRepo: opts.mirrorRepo, targetExists });
  let repaired = 0;
  let omitted = 0;
  for (const update of updates) {
    await ghApi(opts.mirrorRepo, "PATCH", `/repos/${opts.mirrorRepo}/issues/${update.number}`, {
      body: update.body,
    });
    repaired++;
    omitted += update.omitted.length;
    console.log(
      `  REPAIRED #${update.number}${update.isPr ? " (PR)" : ""}: omitted ${update.omitted.length} unavailable mirror link(s)`,
    );
    await new Promise((r) => setTimeout(r, 300));
  }
  return { repaired, omitted };
}

async function processMirror(opts: {
  args: CliArgs;
  mirror: MirrorEntryConfig;
  pinnedCommit: string;
  allMirrorFindings: ReturnType<typeof collectAcceptedFindingsFromSnapshot>;
  llmComplete: ReturnType<typeof makeBedrockConverseComplete>;
  internalHmacSecret: string;
}): Promise<{ report: MirrorRunReport; prsOpened: number; decisionsOpened: number; consolidatedClosed: number }> {
  const { args, mirror, pinnedCommit, allMirrorFindings, llmComplete, internalHmacSecret } = opts;
  const enrichedAll = enrichFindingsWithPaths(args.repoRoot, allMirrorFindings, mirror.key);
  const enrichedById = new Map(enrichedAll.map((f) => [f.findingId, f]));

  const reviewNeededCount = enrichedAll.filter((f) => f.reviewNeeded).length;
  console.log(
    `\n=== [${mirror.key}] ${mirror.mirror_repo} (${enrichedAll.length} clean findings${reviewNeededCount > 0 ? `, incl. ${reviewNeededCount} review-needed` : ""}) ===`,
  );
  if (!args.dryRun) await ensureMirrorLabels(mirror.mirror_repo, mirror);

  const baseBranch = resolveMirrorBaseBranch(mirror);
  const stackedHeadRefs = new Set((mirror.stacked_prs ?? []).map((sp) => sp.head_branch));
  const openItems = (await listOpenMirrorItems(mirror.mirror_repo)).filter(
    (item) => !(item.isPr && item.headRef && stackedHeadRefs.has(item.headRef)),
  );
  const curatedCoveredIds = new Set<string>();
  const existingSlugs = new Set<string>();
  const existingPrs: PublishedPrLink[] = [];
  const existingDecisions: PublishedDecisionLink[] = [];
  const rawIssuesByFindingId = new Map<string, MirrorGitHubItem>();

  for (const item of openItems) {
    if (!item.authoredByMirrorBot) continue;
    if (item.proposalSlug) existingSlugs.add(item.proposalSlug.replace(/^(?:proposal|decision)\//, ""));
    const isCuratedDecision = !item.isPr && (item.labels.includes("type: design-decision") || item.proposalSlug?.startsWith("decision/"));
    if (item.isPr) {
      for (const id of item.findingIds) curatedCoveredIds.add(id);
      existingPrs.push({
        slug: item.proposalSlug?.replace(/^proposal\//, "") ?? `pr-${item.number}`,
        branch: item.proposalSlug ?? `pr-${item.number}`,
        number: item.number,
        url: item.html_url,
        title: item.title,
        severity: item.labels.find((l) => l.startsWith("severity: "))?.replace(/^severity:\s*/, "") ?? "informational",
        findingIds: item.findingIds,
        testSummary: "Verified on existing proposal branch",
      });
    } else if (isCuratedDecision) {
      for (const id of item.findingIds) curatedCoveredIds.add(id);
      existingDecisions.push({
        slug: item.proposalSlug?.replace(/^decision\//, "") ?? `decision-${item.number}`,
        number: item.number,
        url: item.html_url,
        title: item.title,
        question: item.title,
        severity: item.labels.find((l) => l.startsWith("severity: "))?.replace(/^severity:\s*/, "") ?? "informational",
        findingIds: item.findingIds,
      });
    } else if (item.findingIds.length === 1) {
      rawIssuesByFindingId.set(item.findingIds[0]!, item);
    }
  }

  const priorScreened = await fetchExistingScreeningRows(mirror.mirror_repo);
  const dossierOnlyIds = new Set(priorScreened.filter((r) => r.bucket === "dossier_only").map((r) => r.findingId));
  const dossierUrl = `https://github.com/${mirror.mirror_repo}/tree/review-dossier/review`;
  const supersededByTarget = new Map<string, { kind: "pr" | "decision" | "dossier"; number?: number; url: string; slug: string }>();
  for (const pr of existingPrs) {
    for (const fid of pr.findingIds) {
      supersededByTarget.set(fid, { kind: "pr", number: pr.number, url: pr.url, slug: pr.branch });
    }
  }
  for (const dec of existingDecisions) {
    for (const fid of dec.findingIds) {
      if (!supersededByTarget.has(fid)) {
        supersededByTarget.set(fid, { kind: "decision", number: dec.number, url: dec.url, slug: `decision/${dec.slug}` });
      }
    }
  }
  for (const fid of dossierOnlyIds) {
    if (!supersededByTarget.has(fid)) {
      supersededByTarget.set(fid, { kind: "dossier", url: dossierUrl, slug: "review-dossier" });
    }
  }

  const unscreened = enrichedAll.filter((f) => !curatedCoveredIds.has(f.findingId) && !dossierOnlyIds.has(f.findingId));
  console.log(
    `[${mirror.key}] already covered by curated PRs/Decisions: ${curatedCoveredIds.size} (${existingPrs.length} PRs, ${existingDecisions.length} decisions), dossier_only: ${dossierOnlyIds.size}; unscreened: ${unscreened.length}; legacy raw 1:1 issues: ${rawIssuesByFindingId.size}`,
  );

  if (unscreened.length === 0) {
    let consolidatedClosed = 0;
    if (args.consolidate && !args.dryRun && rawIssuesByFindingId.size > 0) {
      for (const [fid, rawIssue] of rawIssuesByFindingId) {
        const target = supersededByTarget.get(fid);
        if (!target) continue;
        const note =
          target.kind === "pr"
            ? `Consolidated into verified Draft PR #${target.number} (\`${target.slug}\`): ${target.url}`
            : target.kind === "decision"
              ? `Consolidated into grouped Design-Decision Issue #${target.number}: ${target.url}`
              : `Recorded in the consolidated review dossier (\`review-dossier\` branch): ${target.url}`;
        await ghApi(mirror.mirror_repo, "POST", `/repos/${mirror.mirror_repo}/issues/${rawIssue.number}/comments`, { body: note });
        await ghApi(mirror.mirror_repo, "PATCH", `/repos/${mirror.mirror_repo}/issues/${rawIssue.number}`, {
          state: "closed",
          state_reason: "completed",
        });
        consolidatedClosed++;
        await new Promise((r) => setTimeout(r, 250));
      }
      if (consolidatedClosed > 0) {
        console.log(`[${mirror.key}] consolidated & closed ${consolidatedClosed} superseded raw 1:1 issues`);
      }
    }
    if (!args.dryRun && openItems.length > 0) {
      const remediation = await remediateExistingBodies({
        mirrorRepo: mirror.mirror_repo,
        items: openItems,
        baseTrees: new Map(),
      });
      if (remediation.repaired > 0) {
        console.log(`[${mirror.key}] remediated ${remediation.repaired} existing item(s), omitted ${remediation.omitted} broken link(s)`);
      }
    }
    return {
      prsOpened: 0,
      decisionsOpened: 0,
      consolidatedClosed,
      report: {
        mirrorKey: mirror.key,
        mirrorRepo: mirror.mirror_repo,
        sourceRepo: mirror.source_repo,
        pinKeys: [mirror.pin_key, ...(mirror.extra_pin_keys ?? [])],
        pinnedCommit,
        baseBranchUpdated: false,
        totalAccepted: enrichedAll.length,
        syncedOpen: curatedCoveredIds.size,
        publishedCount: 0,
        reconciledClosedCount: consolidatedClosed,
        reconciledReopenedCount: 0,
        reconciledUpdatedCount: 0,
        pendingCount: 0,
        pendingIds: [],
        blockedByLintCount: 0,
        blockedByLint: [],
        findingRecords: enrichedAll.map((f) => {
          const t = supersededByTarget.get(f.findingId);
          return {
            findingId: f.findingId,
            mirrorKey: mirror.key,
            mirrorRepo: mirror.mirror_repo,
            pinKey: f.pinKey,
            status: "synced" as const,
            kind: t?.kind === "pr" ? ("fix-pr" as const) : ("issue" as const),
            githubNumber: t?.number,
            githubUrl: t?.url,
            severity: f.severity,
          };
        }),
        rateLimited: false,
      },
    };
  }

  // Stage 1: 3-bucket consolidation triage via Bedrock
  console.log(`[${mirror.key}] running Bedrock 3-bucket triage (${args.modelId}) on ${unscreened.length} findings...`);
  const manifest = await runMirrorTriage({
    mirror,
    pinnedCommit,
    findings: unscreened,
    llmComplete,
    existingSlugs,
  });

  const prPlans = manifest.proposals.filter((p) => p.bucket === "draft_pr");
  const decisionPlans = manifest.proposals.filter((p) => p.bucket === "decision_issue");
  const dossierPlans = manifest.proposals.filter((p) => p.bucket === "dossier_only");
  console.log(
    `[${mirror.key}] triage complete: ${prPlans.length} draft_pr plans, ${decisionPlans.length} decision_issue plans, ${dossierPlans.length} dossier_only groups`,
  );

  if (args.triageOnly) {
    console.log(JSON.stringify(manifest, null, 2));
    return {
      prsOpened: 0,
      decisionsOpened: 0,
      consolidatedClosed: 0,
      report: {
        mirrorKey: mirror.key,
        mirrorRepo: mirror.mirror_repo,
        sourceRepo: mirror.source_repo,
        pinKeys: [mirror.pin_key, ...(mirror.extra_pin_keys ?? [])],
        pinnedCommit,
        baseBranchUpdated: false,
        totalAccepted: enrichedAll.length,
        syncedOpen: curatedCoveredIds.size,
        publishedCount: 0,
        reconciledClosedCount: 0,
        reconciledReopenedCount: 0,
        reconciledUpdatedCount: 0,
        pendingCount: unscreened.length,
        pendingIds: unscreened.map((f) => f.findingId),
        blockedByLintCount: 0,
        blockedByLint: [],
        findingRecords: [],
        rateLimited: false,
      },
    };
  }

  // Stage 2: Sandboxed patch synthesis & real test execution for Draft PR plans
  const mirrorCloneDir = prepareMirrorClone(mirror.mirror_repo, baseBranch);
  const cacheDir = join(resolveCacheRoot(), mirror.key);
  mkdirSync(cacheDir, { recursive: true, mode: 0o700 });
  chmodSync(cacheDir, 0o700);
  const testCommand = mirror.patch_writer?.test_command ?? "true";
  const docsTestCommand = mirror.patch_writer?.docs_test_command;
  const effectiveTimeoutSec = mirror.patch_writer?.test_timeout_sec ?? args.testTimeoutSec;
  const maxFiles = mirror.patch_writer?.max_files ?? 12;
  const maxChangedLines = mirror.patch_writer?.max_changed_lines ?? 400;

  const verifiedProposals: VerifiedProposal[] = [];
  const proposalTargetBySlug = new Map<string, { baseBranch: string; pinnedCommit: string; label?: string; cloneDir: string }>();
  const cloneByBranch = new Map<string, string>([[baseBranch, mirrorCloneDir]]);
  const getCloneForBranch = (branch: string): string => {
    const hit = cloneByBranch.get(branch);
    if (hit) return hit;
    const dir = prepareMirrorClone(mirror.mirror_repo, branch);
    cloneByBranch.set(branch, dir);
    return dir;
  };
  const fallbackDecisionPlans: ProposalPlan[] = [];
  const selectedPrPlans = prPlans.slice(0, args.maxPrsPerMirror);

  // Systemic baseline preflight: verify `test_command` compiles & passes on unmodified pinned `main` once per pinned commit.
  if (selectedPrPlans.length > 0 && !args.skipPreflight && !args.dryRun && testCommand !== "true") {
    const stampPath = join(cacheDir, `baseline-ok-${pinnedCommit.slice(0, 12)}.stamp`);
    if (!existsSync(stampPath)) {
      console.log(`[${mirror.key}] running baseline toolchain preflight on pinned main (${pinnedCommit.slice(0, 12)})...`);
      const pre = verifyBaselineTestCommand({
        mirrorCloneDir,
        testCommand,
        cacheDir,
        timeoutMs: effectiveTimeoutSec * 1000,
      });
      if (!pre.passed) {
        throw new Error(
          `Baseline preflight failed for ${mirror.key} (\`${testCommand}\`, exit ${pre.exitCode}) — fix the repo's test_command or host toolchain before synthesizing PRs:\n${pre.output.slice(-800)}`,
        );
      }
      writeFileSync(stampPath, `${new Date().toISOString()} exit=0 durationMs=${pre.durationMs}\n`, "utf8");
      console.log(`[${mirror.key}] baseline preflight PASSED in ${(pre.durationMs / 1000).toFixed(1)}s`);
    }
  }

  for (const plan of selectedPrPlans) {
    const planFindings = plan.findingIds.map((id) => enrichedById.get(id)!).filter(Boolean);
    const targetPr = resolveProposalTargetPr(mirror, planFindings);
    const planBaseBranch = targetPr ? targetPr.head_branch : baseBranch;
    const planPinnedCommit = targetPr ? targetPr.commit : pinnedCommit;
    const planCloneDir = getCloneForBranch(planBaseBranch);
    console.log(`[${mirror.key}] synthesizing & testing proposal/${plan.slug} -> ${planBaseBranch} (${plan.findingIds.join(", ")})...`);
    const res = await synthesizeAndVerifyProposal({
      sourceRepo: mirror.source_repo,
      mirrorRepo: mirror.mirror_repo,
      pinnedCommit: planPinnedCommit,
      mirrorCloneDir: planCloneDir,
      plan,
      findings: planFindings,
      testCommand,
      docsTestCommand,
      cacheDir,
      limits: { maxFiles, maxChangedLines },
      llmComplete,
      testTimeoutMs: effectiveTimeoutSec * 1000,
      renderPrBody: (rArgs) =>
        renderCuratedDraftPrBody({
          siteOrigin: DEFAULT_SITE_ORIGIN,
          mirrorRepo: mirror.mirror_repo,
          sourceRepo: mirror.source_repo,
          pinnedCommit: planPinnedCommit,
          ...rArgs,
        }),
    });
    if (res.ok) {
      verifiedProposals.push(res.verified);
      proposalTargetBySlug.set(plan.slug, {
        baseBranch: planBaseBranch,
        pinnedCommit: planPinnedCommit,
        label: targetPr?.label,
        cloneDir: planCloneDir,
      });
      console.log(
        `  PASS proposal/${plan.slug} (+${res.verified.addedLines}/-${res.verified.removedLines} across ${res.verified.filesChanged.length} files)`,
      );
    } else {
      console.log(`  FALLBACK proposal/${plan.slug} -> decision_issue (${res.reason.slice(0, 180)})`);
      fallbackDecisionPlans.push({
        ...plan,
        bucket: "decision_issue",
        rationale: `${plan.rationale} (Automated sandbox verification did not produce a green self-contained diff yet; opened as a grouped issue for maintainer direction.)`,
      });
    }
  }

  // 3-way combined compatibility check across newly verified proposals (checked on proposals targeting the shared baseBranch)
  const sharedBaseProposals = verifiedProposals.filter(
    (v) => (proposalTargetBySlug.get(v.plan.slug)?.baseBranch ?? baseBranch) === baseBranch,
  );
  const combinedCheck = checkCombinedCompatibility(mirrorCloneDir, sharedBaseProposals);
  console.log(`[${mirror.key}] combined 3-way check: ${combinedCheck.detail}`);

  // Stage 3: Publish verified Draft PRs & grouped Decision Issues + consolidate superseded raw issues
  const newlyPublishedPrs: PublishedPrLink[] = [];
  const newlyPublishedDecisions: PublishedDecisionLink[] = [];

  // Pre-lint every verified proposal before building the tree index so any skipped branch is absent from it.
  const publishableProposals: VerifiedProposal[] = [];
  const skippedProposalSlugs = new Set<string>();
  for (const v of verifiedProposals) {
    const planFindings = v.plan.findingIds.map((id) => enrichedById.get(id)!).filter(Boolean);
    const previewBody = renderCuratedDraftPrBody({
      siteOrigin: DEFAULT_SITE_ORIGIN,
      mirrorRepo: mirror.mirror_repo,
      sourceRepo: mirror.source_repo,
      pinnedCommit,
      plan: v.plan,
      findings: planFindings,
      changeNotes: v.changeNotes,
      testCommand: v.testCommand,
      testSummary: v.testSummary,
      evidence: { ref: "review-evidence" },
    });
    const sanitizedTitle = sanitizeMirrorOutbound(v.plan.title);
    const lint = [...lintMirrorText(sanitizedTitle), ...lintMirrorText(previewBody)];
    if (lint.length > 0) {
      console.warn(`  SKIP PR proposal/${v.plan.slug} due to F5/jargon lint:`, lint.map((i) => i.rule));
      skippedProposalSlugs.add(v.plan.slug);
      continue;
    }
    publishableProposals.push(v);
  }

  // Publish the per-proposal evidence bundle at a stable, pinned commit before linking to it.
  const evidenceFiles = renderReviewEvidenceBundle({
    siteOrigin: DEFAULT_SITE_ORIGIN,
    sourceRepo: mirror.source_repo,
    pinnedCommit,
    generatedAt: new Date().toISOString(),
    proposals: publishableProposals.map((v) => ({
      plan: v.plan,
      findings: v.plan.findingIds.map((id) => enrichedById.get(id)!).filter(Boolean),
      changeNotes: v.changeNotes,
      filesChanged: v.filesChanged,
      testCommand: v.testCommand,
      testSummary: v.testSummary,
    })),
  });
  let evidenceBase: { ref: string; files: readonly string[] } | null = null;
  if (publishableProposals.length > 0) {
    if (args.dryRun) {
      evidenceBase = { ref: "review-evidence", files: Object.keys(evidenceFiles) };
    } else {
      evidenceBase = pushEvidenceBundle(mirror.mirror_repo, mirrorCloneDir, evidenceFiles, baseBranch);
      console.log(
        `[${mirror.key}] published evidence bundle at pinned commit ${evidenceBase.ref.slice(0, 12)} (${evidenceBase.files.length} files)`,
      );
    }
  }

  // Build fail-closed tree index: frozen base branch, review-dossier, pinned evidence, and only pushed proposal branches.
  const baseTreeFiles = listGitTreeFiles(mirrorCloneDir, baseBranch) ?? listGitTreeFiles(mirrorCloneDir, "HEAD");
  const extraTrees = new Map<string, readonly string[]>();
  if (baseBranch !== "main" && baseTreeFiles) extraTrees.set(baseBranch, baseTreeFiles);
  for (const [br, cloneDir] of cloneByBranch) {
    if (!extraTrees.has(br)) {
      const files = listGitTreeFiles(cloneDir, br) ?? listGitTreeFiles(cloneDir, "HEAD");
      if (files) extraTrees.set(br, files);
    }
  }
  const dossierFilesForRun: readonly string[] | null = args.skipDossier
    ? null
    : [...REVIEW_DOSSIER_FILES, ...Object.keys(evidenceFiles)];
  const publishLinkTrees = buildPublishLinkTrees({
    mainFiles: baseTreeFiles,
    dossierFiles: dossierFilesForRun,
    evidence: evidenceBase,
    proposals: verifiedProposals.map((v) => {
      const t = proposalTargetBySlug.get(v.plan.slug);
      return {
        branch: v.branch,
        files: skippedProposalSlugs.has(v.plan.slug)
          ? null
          : listProposalBranchFiles(t?.cloneDir ?? mirrorCloneDir, v, t?.baseBranch ?? baseBranch),
        skipped: skippedProposalSlugs.has(v.plan.slug),
      };
    }),
    ...(extraTrees.size > 0 ? { extraTrees } : {}),
  });
  const publishLinkTargetExists = createMirrorLinkTargetExists(publishLinkTrees);

  // Push every publishable proposal branch before any PR body can link to another proposal branch.
  if (!args.dryRun) {
    for (const v of publishableProposals) {
      const t = proposalTargetBySlug.get(v.plan.slug);
      pushProposalBranch(mirror.mirror_repo, t?.cloneDir ?? mirrorCloneDir, v, t?.baseBranch ?? baseBranch);
    }
  }

  for (const v of publishableProposals) {
    const planFindings = v.plan.findingIds.map((id) => enrichedById.get(id)!).filter(Boolean);
    const t = proposalTargetBySlug.get(v.plan.slug);
    const vBaseBranch = t?.baseBranch ?? baseBranch;
    const vPinnedCommit = t?.pinnedCommit ?? pinnedCommit;
    const prBody = renderCuratedDraftPrBody({
      siteOrigin: DEFAULT_SITE_ORIGIN,
      mirrorRepo: mirror.mirror_repo,
      sourceRepo: mirror.source_repo,
      pinnedCommit: vPinnedCommit,
      plan: v.plan,
      findings: planFindings,
      changeNotes: v.changeNotes,
      testCommand: v.testCommand,
      testSummary: v.testSummary,
      evidence: evidenceBase,
    });
    const sanitizedTitle = sanitizeMirrorOutbound(v.plan.title);
    const finalLint = [...lintMirrorText(sanitizedTitle), ...lintMirrorText(prBody)];
    if (finalLint.length > 0) {
      throw new Error(
        `Pre-linted proposal/${v.plan.slug} unexpectedly failed F5/jargon lint: ${finalLint.map((i) => i.rule).join(",")}`,
      );
    }
    const preparedBody = preparePublishedBody(prBody, {
      mirrorRepo: mirror.mirror_repo,
      targetExists: publishLinkTargetExists,
    });
    if (!preparedBody.ok) {
      throw new Error(
        `proposal/${v.plan.slug} still has broken mirror links after omission: ${preparedBody.brokenBefore
          .map((b) => `${b.link.url} (${b.reason})`)
          .join(", ")}`,
      );
    }
    const preparedTitle = preparePublishedBody(sanitizedTitle, {
      mirrorRepo: mirror.mirror_repo,
      targetExists: publishLinkTargetExists,
    });
    if (!preparedTitle.ok) {
      throw new Error(`proposal/${v.plan.slug} title still has broken mirror links after omission`);
    }
    if (preparedBody.omitted.length > 0 || preparedTitle.omitted.length > 0) {
      console.warn(
        `  OMIT unavailable link(s) in proposal/${v.plan.slug}:`,
        [...preparedTitle.omitted, ...preparedBody.omitted].map((b) => `${b.link.url} (${b.reason})`),
      );
    }

    const labels = [
      ...mirrorLabelsForFinding({
        severity: v.plan.severity,
        findingType: v.plan.findingType,
        kind: "fix-pr",
        reviewNeeded: planFindings.some((f) => f.reviewNeeded),
      }),
      ...(t?.label ? [t.label] : []),
    ];
    if (args.dryRun) {
      console.log(`  [dry-run] would push ${v.branch} -> ${vBaseBranch} and open Draft PR "${preparedTitle.body}" [${labels.join(", ")}]`);
      continue;
    }

    const created = await ghApi<{ number: number; html_url: string }>(mirror.mirror_repo, "POST", `/repos/${mirror.mirror_repo}/pulls`, {
      title: preparedTitle.body,
      body: preparedBody.body,
      head: v.branch,
      base: vBaseBranch,
      draft: true,
    });
    await ghApi(mirror.mirror_repo, "POST", `/repos/${mirror.mirror_repo}/issues/${created.number}/labels`, { labels });
    console.log(`  OPENED Draft PR #${created.number} (${v.branch} -> ${vBaseBranch}) [${labels.join(", ")}]`);

    newlyPublishedPrs.push({
      slug: v.plan.slug,
      branch: v.branch,
      number: created.number,
      url: created.html_url,
      title: v.plan.title,
      severity: v.plan.severity,
      findingIds: v.plan.findingIds,
      testSummary: v.testSummary,
    });

    for (const fid of v.plan.findingIds) {
      curatedCoveredIds.add(fid);
      supersededByTarget.set(fid, { kind: "pr", number: created.number, url: created.html_url, slug: v.branch });
      await notifyApiPublished(internalHmacSecret, {
        finding_id: fid,
        mirror_key: mirror.key,
        mirror_repo: mirror.mirror_repo,
        kind: "fix-pr",
        github_number: created.number,
        github_url: created.html_url,
        branch: v.branch,
        pinned_commit: vPinnedCommit,
      });
    }
    await new Promise((r) => setTimeout(r, 400));
  }

  const allDecisionPlans = [...decisionPlans, ...fallbackDecisionPlans].slice(0, args.maxDecisionsPerMirror);
  for (const plan of allDecisionPlans) {
    const planFindings = plan.findingIds.map((id) => enrichedById.get(id)!).filter(Boolean);
    const rendered = renderGroupedDecisionIssue({
      siteOrigin: DEFAULT_SITE_ORIGIN,
      sourceRepo: mirror.source_repo,
      pinnedCommit,
      plan,
      findings: planFindings,
    });
    const preparedDecisionBody = preparePublishedBody(rendered.body, {
      mirrorRepo: mirror.mirror_repo,
      targetExists: publishLinkTargetExists,
    });
    const preparedDecisionTitle = preparePublishedBody(rendered.title, {
      mirrorRepo: mirror.mirror_repo,
      targetExists: publishLinkTargetExists,
    });
    if (!preparedDecisionBody.ok || !preparedDecisionTitle.ok) {
      throw new Error(`Decision Issue ${plan.slug} still has broken mirror links after omission`);
    }
    if (preparedDecisionBody.omitted.length > 0 || preparedDecisionTitle.omitted.length > 0) {
      console.warn(
        `  OMIT unavailable link(s) in Decision Issue ${plan.slug}:`,
        [...preparedDecisionTitle.omitted, ...preparedDecisionBody.omitted].map((b) => `${b.link.url} (${b.reason})`),
      );
    }
    if (args.dryRun) {
      console.log(`  [dry-run] would open grouped Decision Issue "${preparedDecisionTitle.body}" [${rendered.labels.join(", ")}]`);
      continue;
    }
    const created = await ghApi<{ number: number; html_url: string }>(mirror.mirror_repo, "POST", `/repos/${mirror.mirror_repo}/issues`, {
      title: preparedDecisionTitle.body,
      body: preparedDecisionBody.body,
      labels: rendered.labels,
    });
    console.log(`  OPENED Decision Issue #${created.number} (decision/${plan.slug}) [${rendered.labels.join(", ")}]`);

    newlyPublishedDecisions.push({
      slug: plan.slug,
      number: created.number,
      url: created.html_url,
      title: rendered.title,
      question: plan.question,
      severity: plan.severity,
      findingIds: plan.findingIds,
    });
    for (const fid of plan.findingIds) {
      curatedCoveredIds.add(fid);
      supersededByTarget.set(fid, { kind: "decision", number: created.number, url: created.html_url, slug: `decision/${plan.slug}` });
      await notifyApiPublished(internalHmacSecret, {
        finding_id: fid,
        mirror_key: mirror.key,
        mirror_repo: mirror.mirror_repo,
        kind: "issue",
        github_number: created.number,
        github_url: created.html_url,
        branch: null,
        pinned_commit: pinnedCommit,
      });
    }
    await new Promise((r) => setTimeout(r, 400));
  }

  // Mark dossier_only findings so any legacy raw 1:1 issue for them is also cleanly consolidated into the dossier.
  for (const plan of dossierPlans) {
    for (const fid of plan.findingIds) {
      if (!supersededByTarget.has(fid)) {
        supersededByTarget.set(fid, { kind: "dossier", url: dossierUrl, slug: "review-dossier" });
      }
    }
  }

  // Merge cumulative screening rows across passes so `review/screening.tsv` never drops prior `dossier_only` or PR/decision entries.
  const mergedScreenedById = new Map<string, ScreenedFindingEntry>();
  for (const row of priorScreened) mergedScreenedById.set(row.findingId, row);
  for (const pr of existingPrs) {
    for (const fid of pr.findingIds) {
      if (!mergedScreenedById.has(fid)) {
        const meta = enrichedById.get(fid);
        mergedScreenedById.set(fid, {
          findingId: fid,
          severity: meta?.severity ?? pr.severity,
          findingType: meta?.findingType ?? "spec-bug",
          bucket: "draft_pr",
          proposalSlug: pr.slug,
          reason: `Covered by Draft PR #${pr.number}`,
        });
      }
    }
  }
  for (const dec of existingDecisions) {
    for (const fid of dec.findingIds) {
      if (!mergedScreenedById.has(fid)) {
        const meta = enrichedById.get(fid);
        mergedScreenedById.set(fid, {
          findingId: fid,
          severity: meta?.severity ?? dec.severity,
          findingType: meta?.findingType ?? "spec-bug",
          bucket: "decision_issue",
          proposalSlug: dec.slug,
          reason: `Covered by Decision Issue #${dec.number}`,
        });
      }
    }
  }
  for (const row of manifest.screened) mergedScreenedById.set(row.findingId, row);
  const cumulativeManifest = {
    ...manifest,
    screened: [...mergedScreenedById.values()].sort((a, b) => a.findingId.localeCompare(b.findingId)),
  };

  // Stage 4a: Publish `review-dossier` branch (leaving `main` completely untouched!)
  if (!args.skipDossier && !args.dryRun) {
    const dossierFiles = {
      ...evidenceFiles,
      ...renderReviewDossierFiles({
        siteOrigin: DEFAULT_SITE_ORIGIN,
        manifest: cumulativeManifest,
        publishedPrs: [...existingPrs, ...newlyPublishedPrs],
        publishedDecisions: [...existingDecisions, ...newlyPublishedDecisions],
        verifiedProposals,
        combinedCheck,
      }),
    };
    pushDossierBranch(mirror.mirror_repo, mirrorCloneDir, dossierFiles, baseBranch);
    console.log(`[${mirror.key}] updated review-dossier branch (${Object.keys(dossierFiles).length} files)`);
  }

  // Stage 4b: Consolidate superseded raw 1:1 issues cleanly with a 1-line link to the new PR / Decision Issue / Dossier
  let consolidatedClosed = 0;
  if (args.consolidate && !args.dryRun) {
    for (const [fid, rawIssue] of rawIssuesByFindingId) {
      const target = supersededByTarget.get(fid);
      if (!target) continue;
      const note =
        target.kind === "pr"
          ? `Consolidated into verified Draft PR #${target.number} (\`${target.slug}\`): ${target.url}`
          : target.kind === "decision"
            ? `Consolidated into grouped Design-Decision Issue #${target.number}: ${target.url}`
            : `Recorded in the consolidated review dossier (\`review-dossier\` branch): ${target.url}`;
      await ghApi(mirror.mirror_repo, "POST", `/repos/${mirror.mirror_repo}/issues/${rawIssue.number}/comments`, { body: note });
      await ghApi(mirror.mirror_repo, "PATCH", `/repos/${mirror.mirror_repo}/issues/${rawIssue.number}`, {
        state: "closed",
        state_reason: "completed",
      });
      consolidatedClosed++;
      await new Promise((r) => setTimeout(r, 250));
    }
    if (consolidatedClosed > 0) {
      console.log(`[${mirror.key}] consolidated & closed ${consolidatedClosed} superseded raw 1:1 issues`);
    }
  }

  // Stage 4c: Repair already-published mirror items whose links no longer resolve by omitting unavailable links.
  if (!args.dryRun && openItems.length > 0) {
    const remediation = await remediateExistingBodies({
      mirrorRepo: mirror.mirror_repo,
      items: openItems,
      baseTrees: publishLinkTrees,
    });
    if (remediation.repaired > 0) {
      console.log(
        `[${mirror.key}] remediated ${remediation.repaired} existing item(s), omitted ${remediation.omitted} broken link(s)`,
      );
    }
  }

  const remainingPending = enrichedAll.filter((f) => !curatedCoveredIds.has(f.findingId) && !supersededByTarget.has(f.findingId));
  const report: MirrorRunReport = {
    mirrorKey: mirror.key,
    mirrorRepo: mirror.mirror_repo,
    sourceRepo: mirror.source_repo,
    pinKeys: [mirror.pin_key, ...(mirror.extra_pin_keys ?? [])],
    pinnedCommit,
    baseBranchUpdated: false,
    totalAccepted: enrichedAll.length,
    syncedOpen: curatedCoveredIds.size,
    publishedCount: newlyPublishedPrs.length + newlyPublishedDecisions.length,
    reconciledClosedCount: consolidatedClosed,
    reconciledReopenedCount: 0,
    reconciledUpdatedCount: 0,
    pendingCount: remainingPending.length,
    pendingIds: remainingPending.map((f) => f.findingId),
    blockedByLintCount: 0,
    blockedByLint: [],
    findingRecords: enrichedAll.map((f) => {
      const t = supersededByTarget.get(f.findingId);
      const isCovered = curatedCoveredIds.has(f.findingId);
      return {
        findingId: f.findingId,
        mirrorKey: mirror.key,
        mirrorRepo: mirror.mirror_repo,
        pinKey: f.pinKey,
        status: isCovered || t?.kind === "dossier" ? "synced" : "pending",
        kind: t?.kind === "pr" ? "fix-pr" : "issue",
        githubNumber: t?.number,
        githubUrl: t?.url,
        severity: f.severity,
      };
    }),
    rateLimited: false,
  };

  return {
    report,
    prsOpened: newlyPublishedPrs.length,
    decisionsOpened: newlyPublishedDecisions.length,
    consolidatedClosed,
  };
}

async function main(): Promise<void> {
  const args = parseArgs(process.argv.slice(2));
  if (!args.all && (!args.only || args.only.length === 0)) {
    throw new Error("Pass --only <key1,key2> or --all");
  }
  const cfg = loadMirrorsConfig(args.repoRoot);
  if (!cfg) throw new Error(`Missing config/mirrors.yaml in ${args.repoRoot}`);
  const pinsByKey = loadActivePins(args.repoRoot);
  const onlySet = args.only ? new Set(args.only) : null;

  if (args.verifyToolchains) {
    let failures = 0;
    for (const mirror of cfg.mirrors) {
      if (!mirror.enabled) continue;
      if (onlySet && !onlySet.has(mirror.key)) continue;
      const pin = pinsByKey.get(mirror.pin_key);
      if (!pin) continue;
      const testCommand = mirror.patch_writer?.test_command ?? "true";
      const timeoutSec = mirror.patch_writer?.test_timeout_sec ?? args.testTimeoutSec;
      const cloneDir = prepareMirrorClone(mirror.mirror_repo, resolveMirrorBaseBranch(mirror));
      const cacheDir = join(resolveCacheRoot(), mirror.key);
      mkdirSync(cacheDir, { recursive: true, mode: 0o700 });
      chmodSync(cacheDir, 0o700);
      process.stdout.write(`[preflight] ${mirror.key} (${mirror.mirror_repo}) ... `);
      const res = verifyBaselineTestCommand({
        mirrorCloneDir: cloneDir,
        testCommand,
        cacheDir,
        timeoutMs: timeoutSec * 1000,
      });
      if (res.passed) {
        writeFileSync(
          join(cacheDir, `baseline-ok-${pin.commit.slice(0, 12)}.stamp`),
          `${new Date().toISOString()} exit=0 durationMs=${res.durationMs}\n`,
          "utf8",
        );
        console.log(`PASS (${(res.durationMs / 1000).toFixed(1)}s)`);
      } else {
        failures++;
        console.log(`FAIL (exit ${res.exitCode}, ${(res.durationMs / 1000).toFixed(1)}s)\n${res.output.slice(-600)}`);
      }
    }
    if (failures > 0) process.exit(1);
    return;
  }

  const internalHmacSecret = args.dryRun || args.triageOnly ? (() => { try { return getInternalHmacSecret(); } catch { return "dry-run"; } })() : getInternalHmacSecret();
  let snapshot: PublicSnapshotData;
  if (internalHmacSecret !== "dry-run") {
    console.log(`[mirror-proposals] fetching lightweight snapshot from ${DEFAULT_API_BASE}...`);
    const fetched = await fetchMirrorSnapshot(
      { taskApiBase: DEFAULT_API_BASE, internalHmacSecretArn: DEFAULT_HMAC_SECRET_ID },
      { fetchFn: fetch, secrets: { getString: async () => internalHmacSecret }, log: makeLogger({ lambda: "mirror-proposals" }) },
      `proposals-${Date.now().toString(36)}`,
    );
    snapshot = fetched.snapshot;
    console.log(
      `[mirror-proposals] loaded ${fetched.source} snapshot (${fetched.counts.designations} designations, ${fetched.counts.people} people, ${fetched.counts.leases} leases)`,
    );
  } else {
    const snapUrl = `${DEFAULT_API_BASE.replace(/\/$/, "")}/api/v1/snapshot`;
    console.log(`[mirror-proposals] fetching live snapshot from ${snapUrl}...`);
    const snapRes = await fetch(snapUrl, { headers: { "User-Agent": "shrincs-mirror-proposals" } });
    if (!snapRes.ok) throw new Error(`GET ${snapUrl} failed (${snapRes.status})`);
    snapshot = (await snapRes.json()) as PublicSnapshotData;
  }

  const allAccepted = collectAcceptedFindingsFromSnapshot(args.repoRoot, cfg, snapshot, {
    includeReviewNeeded: args.includeReviewNeeded,
  });
  const llmComplete = makeBedrockConverseComplete({ region: DEFAULT_REGION, modelId: args.modelId });

  const runId = randomUUID().slice(0, 12);
  const startedAt = new Date().toISOString();

  const summary: MirrorSyncSummary = {
    mirrorsProcessed: 0,
    baseBranchesUpdated: 0,
    published: [],
    reconciledClosed: [],
    reconciledReopened: [],
    reconciledUpdated: [],
    pending: [],
    skippedExisting: 0,
    blockedByLint: [],
    rateLimited: false,
    errors: [],
    mirrorReports: [],
  };

  const orderedMirrors = args.only
    ? args.only
        .map((key) => cfg.mirrors.find((m) => m.key === key))
        .filter((m): m is MirrorEntryConfig => Boolean(m && m.enabled))
    : cfg.mirrors.filter((m) => m.enabled);

  for (const mirror of orderedMirrors) {
    const pin = pinsByKey.get(mirror.pin_key);
    if (!pin) continue;

    const mirrorFindings = allAccepted.filter((f) => f.mirrorKey === mirror.key);
    try {
      const res = await processMirror({
        args,
        mirror,
        pinnedCommit: pin.commit,
        allMirrorFindings: mirrorFindings,
        llmComplete,
        internalHmacSecret,
      });
      summary.mirrorsProcessed++;
      summary.mirrorReports.push(res.report);
      for (let i = 0; i < res.prsOpened; i++) {
        summary.published.push({ mirrorRepo: mirror.mirror_repo, findingId: `${mirror.key}-pr-${i + 1}`, kind: "fix-pr", number: 0, url: "" });
      }
      for (let i = 0; i < res.decisionsOpened; i++) {
        summary.published.push({ mirrorRepo: mirror.mirror_repo, findingId: `${mirror.key}-dec-${i + 1}`, kind: "issue", number: 0, url: "" });
      }
      for (let i = 0; i < res.consolidatedClosed; i++) {
        summary.reconciledClosed.push({ mirrorRepo: mirror.mirror_repo, findingId: `${mirror.key}-closed-${i + 1}`, number: 0, url: "" });
      }
      console.log(
        `[${mirror.key}] done: prsOpened=${res.prsOpened}, decisionsOpened=${res.decisionsOpened}, consolidatedClosed=${res.consolidatedClosed}, remainingPending=${res.report.pendingCount}`,
      );
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      console.error(`[${mirror.key}] ERROR: ${message}`);
      summary.errors.push({ mirrorKey: mirror.key, mirrorRepo: mirror.mirror_repo, message });
    }
  }

  const finishedAt = new Date().toISOString();
  if (!args.dryRun && !args.triageOnly && summary.mirrorReports.length > 0) {
    const ddb = makeDefaultAwsDdbStateClient(DEFAULT_REGION);
    const { findingItemsWritten } = await persistMirrorSyncState(ddb, DEFAULT_STATE_TABLE, {
      runId,
      trigger: "proposal-pipeline",
      startedAt,
      finishedAt,
      summary,
    });
    console.log(`\n[mirror-proposals] persisted state to ${DEFAULT_STATE_TABLE} (${findingItemsWritten} finding records)`);
  }
}

if (
  import.meta.main ||
  (process.argv[1] !== undefined && resolve(process.argv[1]) === resolve(import.meta.filename))
) {
  main().catch((err) => {
    console.error(err);
    process.exit(1);
  });
}
