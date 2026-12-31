// Local-filesystem promisor-clone unit tests for scripts/ci-live-tree.sh (#201735):
// verifies blob:none warm-cache batch prefetch, cold refetch, tree:0 treeless prefetch,
// sparse-checkout disable fallback, single-retry recovery in a fresh worktree, and hard
// failure on persistent stalls without publishing a partial tree.
import { execFileSync, spawnSync } from "node:child_process";
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { afterAll, describe, expect, it } from "vitest";

const SCRIPT = resolve(import.meta.dirname, "..", "ci-live-tree.sh");
const REAL_GIT = execFileSync("which", ["git"], { encoding: "utf8" }).trim();
const BASE_PATH = process.env.PATH ?? "/usr/bin:/bin";

const tmpRoots: string[] = [];
function makeTmp(prefix: string): string {
  const dir = mkdtempSync(join(tmpdir(), `ci-live-tree-${prefix}-`));
  tmpRoots.push(dir);
  return dir;
}

afterAll(() => {
  for (const dir of tmpRoots) {
    rmSync(dir, { recursive: true, force: true });
  }
});

const GIT_ENV: Record<string, string> = {
  PATH: BASE_PATH,
  GIT_AUTHOR_NAME: "CI Test",
  GIT_AUTHOR_EMAIL: "ci@example.test",
  GIT_COMMITTER_NAME: "CI Test",
  GIT_COMMITTER_EMAIL: "ci@example.test",
  GIT_CONFIG_NOSYSTEM: "1",
  GIT_CONFIG_GLOBAL: "/dev/null",
  LC_ALL: "C",
};

function git(cwd: string, ...args: string[]): string {
  return execFileSync(REAL_GIT, ["-C", cwd, ...args], { env: GIT_ENV, encoding: "utf8" }).trim();
}

/** Create a bare local origin repo with uploadpack.allowFilter enabled and sample platform + record files. */
function createOriginRepo(baseDir: string): { origin: string; headSha: string; records: Record<string, string> } {
  const origin = join(baseDir, "origin.git");
  const seed = join(baseDir, "seed");
  mkdirSync(origin, { recursive: true });
  mkdirSync(seed, { recursive: true });

  execFileSync(REAL_GIT, ["init", "-q", "--bare", "-b", "main", origin], { env: GIT_ENV });
  git(origin, "config", "uploadpack.allowFilter", "true");
  git(origin, "config", "uploadpack.allowAnySHA1InWant", "true");

  execFileSync(REAL_GIT, ["init", "-q", "-b", "main", seed], { env: GIT_ENV });
  const records: Record<string, string> = {
    "tasks/TASK-000001.md": "# Task 1\n",
    "reviews/REV-000001.md": "# Review 1\n",
    "findings/FND-000001/finding.md": "# Finding 1\n",
    "graveyard/GRV-000001.md": "# Graveyard 1\n",
  };
  const allFiles: Record<string, string> = {
    "README.md": "platform readme\n",
    "package.json": "{\"name\":\"fixture\"}\n",
    ...records,
  };
  for (const [rel, content] of Object.entries(allFiles)) {
    const abs = join(seed, rel);
    mkdirSync(join(abs, ".."), { recursive: true });
    writeFileSync(abs, content, "utf8");
  }
  git(seed, "add", "-A");
  git(seed, "commit", "-qm", "initial fixture");
  const headSha = git(seed, "rev-parse", "HEAD");
  git(seed, "push", "-q", origin, "main:refs/heads/main");
  return { origin, headSha, records };
}

function clonePartial(origin: string, dest: string, filter: "blob:none" | "tree:0"): void {
  execFileSync(
    REAL_GIT,
    ["clone", "-q", "--no-checkout", "--depth=1", `--filter=${filter}`, `file://${origin}`, dest],
    { env: GIT_ENV },
  );
  // Mirror ci.yml: sparse-checkout platform paths only, leaving record directories excluded.
  if (filter === "tree:0") {
    execFileSync(REAL_GIT, ["-C", dest, "sparse-checkout", "set", "--no-cone", "/README.md"], { env: GIT_ENV });
  } else {
    execFileSync(
      REAL_GIT,
      ["-C", dest, "sparse-checkout", "set", "--no-cone", "/*", "!/tasks/", "!/graveyard/", "!/findings/", "!/reviews/"],
      { env: GIT_ENV },
    );
    git(dest, "checkout", "-q", "HEAD");
  }
}

function runLiveTree(
  repoDir: string,
  runnerTemp: string,
  githubEnv: string,
  extraEnv: Record<string, string> = {},
): { code: number; stdout: string; stderr: string; log: string; liveRoot?: string } {
  const env: Record<string, string> = {
    ...GIT_ENV,
    RUNNER_TEMP: runnerTemp,
    GITHUB_ENV: githubEnv,
    CI_LIVE_SHM_MIN_BYTES: "999999999999999",
    CI_LIVE_TEMP_MIN_BYTES: "1",
    ...extraEnv,
  };
  // Spawn `start` in a shell that closes stdout/stderr inherit handles cleanly, then run `finish unit`.
  const start = spawnSync("bash", [SCRIPT, "start"], { cwd: repoDir, env, encoding: "utf8", timeout: 30_000 });
  if (start.status !== 0) {
    return { code: start.status ?? 1, stdout: start.stdout ?? "", stderr: start.stderr ?? "", log: "" };
  }
  const finish = spawnSync("bash", [SCRIPT, "finish", "unit"], { cwd: repoDir, env, encoding: "utf8", timeout: 30_000 });
  const logPath = join(runnerTemp, "live-checkout.log");
  const log = existsSync(logPath) ? readFileSync(logPath, "utf8") : "";
  let liveRoot: string | undefined;
  if (existsSync(githubEnv)) {
    const line = readFileSync(githubEnv, "utf8")
      .split("\n")
      .find((l) => l.startsWith("LIVE_ROOT="));
    if (line) liveRoot = line.slice("LIVE_ROOT=".length).trim();
  }
  return {
    code: finish.status ?? 1,
    stdout: finish.stdout ?? "",
    stderr: finish.stderr ?? "",
    log,
    liveRoot,
  };
}

describe("scripts/ci-live-tree.sh", () => {
  it("prefetches missing blobs in one bounded batch on warm PACK_HIT=true + blob:none and materializes with lazy fetch disabled", () => {
    const base = makeTmp("blobnone");
    const { origin, headSha, records } = createOriginRepo(base);
    const work = join(base, "work");
    const runnerTemp = join(base, "temp");
    const githubEnv = join(base, "github.env");
    mkdirSync(runnerTemp, { recursive: true });
    clonePartial(origin, work, "blob:none");

    // Verify record blobs are genuinely missing before running ci-live-tree.sh.
    const missingBefore = git(work, "rev-list", "--objects", "--missing=print", `${headSha}^{tree}`)
      .split("\n")
      .filter((l) => l.startsWith("?"));
    expect(missingBefore.length).toBe(Object.keys(records).length);

    const res = runLiveTree(work, runnerTemp, githubEnv, {
      PACK_HIT: "true",
      GITHUB_SHA: headSha,
    });
    expect(res.code, res.log + res.stderr).toBe(0);
    expect(res.liveRoot).toBeDefined();
    expect(res.liveRoot).not.toBe(work);
    for (const [rel, content] of Object.entries(records)) {
      expect(readFileSync(join(res.liveRoot!, rel), "utf8")).toBe(content);
    }
    // Timestamped phase markers surfaced on finish.
    expect(res.stdout).toContain("phase=prefetch batch missing=4");
    expect(res.stdout).toContain("phase=worktree add done exit=0");
    expect(res.stdout).toContain("phase=read-tree done exit=0");
    expect(res.stdout).toContain("phase=done exit=0");
    expect(res.stdout).toMatch(/^\[\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z\] \[ci-live-tree\] /m);

    // Running again when all blobs are already local skips network fetch (missing=0).
    const temp2 = join(base, "temp2");
    const env2 = join(base, "github2.env");
    mkdirSync(temp2, { recursive: true });
    const res2 = runLiveTree(work, temp2, env2, { PACK_HIT: "true", GITHUB_SHA: headSha });
    expect(res2.code, res2.log).toBe(0);
    expect(res2.stdout).toContain("phase=prefetch done exit=0 missing=0");
  });

  it("handles cold PACK_HIT=false refetch, treeless tree:0 warm prefetch, and in-place sparse-checkout disable paths", () => {
    const base = makeTmp("modes");
    const { origin, headSha, records } = createOriginRepo(base);

    // 1. Cold path (PACK_HIT=false).
    const coldWork = join(base, "cold");
    const coldTemp = join(base, "cold-temp");
    const coldEnv = join(base, "cold.env");
    mkdirSync(coldTemp, { recursive: true });
    clonePartial(origin, coldWork, "blob:none");
    const coldRes = runLiveTree(coldWork, coldTemp, coldEnv, { PACK_HIT: "false", GITHUB_SHA: headSha });
    expect(coldRes.code, coldRes.log).toBe(0);
    expect(coldRes.liveRoot).toBeDefined();
    for (const [rel, content] of Object.entries(records)) {
      expect(readFileSync(join(coldRes.liveRoot!, rel), "utf8")).toBe(content);
    }

    // 2. Treeless tree:0 warm path (PACK_HIT=true).
    const treeWork = join(base, "treeless");
    const treeTemp = join(base, "tree-temp");
    const treeEnv = join(base, "tree.env");
    mkdirSync(treeTemp, { recursive: true });
    clonePartial(origin, treeWork, "tree:0");
    const treeRes = runLiveTree(treeWork, treeTemp, treeEnv, { PACK_HIT: "true", GITHUB_SHA: headSha });
    expect(treeRes.code, treeRes.log).toBe(0);
    expect(treeRes.liveRoot).toBeDefined();
    for (const [rel, content] of Object.entries(records)) {
      expect(readFileSync(join(treeRes.liveRoot!, rel), "utf8")).toBe(content);
    }

    // 3. In-place sparse-checkout disable path (when neither /dev/shm nor RUNNER_TEMP meets free-space thresholds).
    const sparseWork = join(base, "sparse");
    const sparseTemp = join(base, "sparse-temp");
    const sparseEnv = join(base, "sparse.env");
    mkdirSync(sparseTemp, { recursive: true });
    clonePartial(origin, sparseWork, "blob:none");
    const sparseRes = runLiveTree(sparseWork, sparseTemp, sparseEnv, {
      PACK_HIT: "true",
      GITHUB_SHA: headSha,
      CI_LIVE_SHM_MIN_BYTES: "999999999999999",
      CI_LIVE_TEMP_MIN_BYTES: "999999999999999",
    });
    expect(sparseRes.code, sparseRes.log).toBe(0);
    expect(sparseRes.liveRoot).toBe(sparseWork);
    expect(sparseRes.stdout).toContain("phase=sparse-checkout disable done exit=0");
    for (const [rel, content] of Object.entries(records)) {
      expect(readFileSync(join(sparseWork, rel), "utf8")).toBe(content);
    }
  });

  it("retries once automatically in a fresh worktree on transient read-tree failure and succeeds cleanly", () => {
    const base = makeTmp("retry");
    const { origin, headSha, records } = createOriginRepo(base);
    const work = join(base, "work");
    const runnerTemp = join(base, "temp");
    const githubEnv = join(base, "github.env");
    const binDir = join(base, "bin");
    const marker = join(base, "failed-once");
    mkdirSync(runnerTemp, { recursive: true });
    mkdirSync(binDir, { recursive: true });
    clonePartial(origin, work, "blob:none");

    // Wrapper git that fails the very first `read-tree` call, then delegates every subsequent call to real git.
    writeFileSync(
      join(binDir, "git"),
      `#!/usr/bin/env bash
for arg in "$@"; do
  if [[ "$arg" == "read-tree" && ! -f ${JSON.stringify(marker)} ]]; then
    touch ${JSON.stringify(marker)}
    echo "simulated transient read-tree failure" >&2
    exit 1
  fi
done
exec ${JSON.stringify(REAL_GIT)} "$@"
`,
      "utf8",
    );
    chmodSync(join(binDir, "git"), 0o755);

    const res = runLiveTree(work, runnerTemp, githubEnv, {
      PATH: `${binDir}:${BASE_PATH}`,
      PACK_HIT: "true",
      GITHUB_SHA: headSha,
    });
    expect(res.code, res.log + res.stderr).toBe(0);
    expect(res.stdout).toContain("attempt=1 phase=read-tree done exit=1");
    expect(res.stdout).toContain("attempt=1 phase=retry exit=1");
    expect(res.stdout).toContain("attempt=2 phase=read-tree done exit=0");
    expect(res.stdout).toContain("phase=done exit=0");
    expect(res.liveRoot).toBeDefined();
    for (const [rel, content] of Object.entries(records)) {
      expect(readFileSync(join(res.liveRoot!, rel), "utf8")).toBe(content);
    }
  });

  it("fails hard on persistent stalls after bounded retry without publishing a partial tree", () => {
    const base = makeTmp("stall");
    const { origin, headSha } = createOriginRepo(base);
    const work = join(base, "work");
    const runnerTemp = join(base, "temp");
    const githubEnv = join(base, "github.env");
    const binDir = join(base, "bin");
    mkdirSync(runnerTemp, { recursive: true });
    mkdirSync(binDir, { recursive: true });
    clonePartial(origin, work, "blob:none");

    // Wrapper git that persistently stalls on every `read-tree` call.
    writeFileSync(
      join(binDir, "git"),
      `#!/usr/bin/env bash
for arg in "$@"; do
  if [[ "$arg" == "read-tree" ]]; then
    exec sleep 30
  fi
done
exec ${JSON.stringify(REAL_GIT)} "$@"
`,
      "utf8",
    );
    chmodSync(join(binDir, "git"), 0o755);

    const res = runLiveTree(work, runnerTemp, githubEnv, {
      PATH: `${binDir}:${BASE_PATH}`,
      PACK_HIT: "true",
      GITHUB_SHA: headSha,
      CI_LIVE_ATTEMPT_TIMEOUT_S: "2",
      CI_LIVE_FINISH_TIMEOUT_S: "15",
    });
    expect(res.code).not.toBe(0);
    expect(res.stdout).toContain("attempt=1 phase=read-tree done exit=124");
    expect(res.stdout).toContain("attempt=1 phase=retry exit=124");
    expect(res.stdout).toContain("attempt=2 phase=read-tree done exit=124");
    expect(res.stdout).toContain("phase=done exit=124");
    expect(existsSync(join(runnerTemp, "live-root"))).toBe(false);
    expect(res.liveRoot).toBeUndefined();
  });
});
