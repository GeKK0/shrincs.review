// Regression for issue 56691: a populated site-current release without site-current.json is a partial upload,
// not a first publish. Run the real workflow step with a fake gh so both asset lists are exercised.
import { spawnSync } from "node:child_process";
import { chmodSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { parse } from "yaml";

const ROOT = resolve(import.meta.dirname, "..", "..");
const WF = parse(readFileSync(join(ROOT, ".github", "workflows", "site.yml"), "utf8")) as {
  jobs?: Record<string, { steps?: Array<{ name?: string; run?: string }> }>;
};
const releaseStep = WF.jobs?.["site-publish"]?.steps?.find((step) => step.name === "update the site-current release")?.run;
if (!releaseStep) throw new Error("site-publish release step not found");
const SCRIPT = releaseStep;

const SHA = "b".repeat(40);
const PREV_SHA = "c".repeat(40);
const DIGEST = "d".repeat(64);

const GH_STUB = `#!/usr/bin/env bash
set -euo pipefail
printf '%s\\n' "$*" >> "$GH_LOG"
cmd="$1"
sub="\${2:-}"
if [ "$cmd" = "release" ] && [ "$sub" = "view" ]; then
  if [ "\${GH_VIEW_FAIL:-0}" = 1 ]; then
    echo "release not found" >&2
    exit 1
  fi
  expr=""
  while [ "$#" -gt 0 ]; do
    if [ "$1" = "--jq" ]; then shift; expr="$1"; fi
    shift
  done
  printf '%s\\n' "$GH_ASSETS_JSON" | jq -r "$expr"
  exit 0
fi
if [ "$cmd" = "release" ] && [ "$sub" = "download" ]; then
  pattern=""
  while [ "$#" -gt 0 ]; do
    if [ "$1" = "--pattern" ]; then shift; pattern="$1"; fi
    shift
  done
  if [ -n "\${GH_POINTER_JSON:-}" ] && [ "$pattern" = "site-current.json" ]; then
    printf '%s\\n' "$GH_POINTER_JSON" > previous.json
    exit 0
  fi
  echo "no assets match the file pattern" >&2
  exit 1
fi
if [ "$cmd" = "api" ]; then
  # GH_COMPARE_SEQ: one answer per call, space-separated; "fail" is GitHub's HTTP 500 with an empty body, "empty"
  # is a success with no output.
  if [ -n "\${GH_COMPARE_SEQ:-}" ]; then
    read -r -a answers <<< "$GH_COMPARE_SEQ"
    n="$(cat "$GH_LOG.api" 2>/dev/null || echo 0)"
    echo $((n + 1)) > "$GH_LOG.api"
    answer="\${answers[$n]:-fail}"
    if [ "$answer" = fail ]; then
      echo "unexpected end of JSON input" >&2
      exit 1
    fi
    [ "$answer" = empty ] && exit 0
    printf '%s\\n' "$answer"
    exit 0
  fi
  printf '%s\\n' "\${GH_COMPARE_STATUS:-ahead}"
  exit 0
fi
exit 0
`;

// The retry waits between compare attempts; the stub logs them instead of sleeping.
const SLEEP_STUB = `#!/usr/bin/env bash
printf 'sleep %s\\n' "$*" >> "$GH_LOG"
`;

function run(overrides: Record<string, string> = {}) {
  const dir = mkdtempSync(join(tmpdir(), "pointer-diagnostic-"));
  const bin = join(dir, "bin");
  const log = join(dir, "gh.log");
  try {
    const gh = join(bin, "gh");
    spawnSync("mkdir", ["-p", bin]);
    writeFileSync(gh, GH_STUB);
    chmodSync(gh, 0o755);
    writeFileSync(join(bin, "sleep"), SLEEP_STUB);
    chmodSync(join(bin, "sleep"), 0o755);
    writeFileSync(join(dir, "bundle"), "bundle");
    writeFileSync(join(dir, "step.sh"), SCRIPT);
    const env = {
      PATH: `${bin}:${process.env.PATH}`,
      HOME: dir,
      REPO: "shrincsnet/shrincs.review",
      BUNDLE: join(dir, "bundle"),
      GH_TOKEN: "x",
      DIGEST,
      GITHUB_SHA: SHA,
      GITHUB_RUN_ID: "500",
      GH_LOG: log,
      GH_ASSETS_JSON: JSON.stringify({ assets: [] }),
      ...overrides,
    };
    const result = spawnSync("bash", [join(dir, "step.sh")], { cwd: dir, env, encoding: "utf8" });
    let calls: string[] = [];
    try {
      calls = readFileSync(log, "utf8").trim().split("\n").filter(Boolean);
    } catch {
      // The failure can happen before gh is called.
    }
    return { ...result, calls };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

const pointer = (overrides: Record<string, unknown> = {}) =>
  JSON.stringify({ sha: PREV_SHA, run_id: 400, digest: `sha256:${"e".repeat(64)}`, ...overrides });

describe("site.yml pointer diagnostic", () => {
  it("reports a populated release with no pointer as a partial upload, not a first publish", () => {
    const r = run({ GH_ASSETS_JSON: JSON.stringify({ assets: [{ name: "site.tgz" }, { name: "site.tgz.sigstore.json" }] }) });
    expect(r.status).toBe(1);
    expect(r.stdout).toContain("::error::site-current release has assets (site.tgz,site.tgz.sigstore.json) but no site-current.json pointer");
    expect(r.stdout).toContain("restore the last verified pointer from the corresponding attested run");
    expect(r.stdout).toContain(".github/workflows/README.md");
    expect(`${r.stdout}\n${r.stderr}`).not.toContain("no assets match the file pattern");
    expect(r.calls.some((call) => call.startsWith("release download"))).toBe(false);
    expect(r.calls.some((call) => call.startsWith("release create"))).toBe(false);
    expect(r.calls.some((call) => call.startsWith("release upload"))).toBe(false);
  });

  it("treats an empty release asset list as bootstrap and uploads the pointer last", () => {
    const r = run({ GH_ASSETS_JSON: JSON.stringify({ assets: [] }) });
    expect(r.status, r.stderr).toBe(0);
    expect(r.calls.some((call) => call.startsWith("release view site-current"))).toBe(true);
    expect(r.calls.some((call) => call.startsWith("release delete") || call.startsWith("release create"))).toBe(false);
    expect(r.calls.filter((call) => call.startsWith("release upload"))).toEqual([
      "release upload site-current site.tgz site.tgz.sigstore.json --repo shrincsnet/shrincs.review --clobber",
      "release upload site-current site-current.json --repo shrincsnet/shrincs.review --clobber",
    ]);
  });

  it("keeps release creation for the missing-release first publish", () => {
    const r = run({ GH_VIEW_FAIL: "1" });
    expect(r.status, r.stderr).toBe(0);
    expect(r.calls.some((call) => call.startsWith("release create site-current"))).toBe(true);
    expect(r.calls.filter((call) => call.startsWith("release upload"))).toHaveLength(2);
  });

  it("keeps the pointer validation and monotonic run and commit checks", () => {
    const populated = JSON.stringify({ assets: [{ name: "site-current.json" }, { name: "site.tgz" }] });
    const invalid = run({ GH_ASSETS_JSON: populated, GH_POINTER_JSON: "[]" });
    expect(invalid.status).toBe(1);
    expect(invalid.stdout).toContain("::error::site-current pointer is invalid");

    const older = run({ GH_ASSETS_JSON: populated, GH_POINTER_JSON: pointer({ run_id: 500 }) });
    expect(older.status, older.stderr).toBe(0);
    expect(older.stdout).toContain("run 500 is not newer than published run 500");
    expect(older.calls.some((call) => call.startsWith("release upload"))).toBe(false);

    const behind = run({ GH_ASSETS_JSON: populated, GH_POINTER_JSON: pointer(), GH_COMPARE_STATUS: "behind" });
    expect(behind.status, behind.stderr).toBe(0);
    expect(behind.stdout).toContain(`${SHA} is behind relative to published ${PREV_SHA}`);
    expect(behind.calls.some((call) => call.startsWith("release upload"))).toBe(false);

    const same = run({ GH_ASSETS_JSON: populated, GH_POINTER_JSON: pointer({ sha: SHA, digest: `sha256:${DIGEST}` }) });
    expect(same.status, same.stderr).toBe(0);
    expect(same.stdout).toContain("is unchanged; not publishing");
    expect(same.calls.some((call) => call.startsWith("release upload"))).toBe(false);
  });

  describe("compare API retry", () => {
    const populated = JSON.stringify({ assets: [{ name: "site-current.json" }, { name: "site.tgz" }] });
    const retry = (seq: string) => run({ GH_ASSETS_JSON: populated, GH_POINTER_JSON: pointer(), GH_COMPARE_SEQ: seq });
    const compares = (calls: string[]) => calls.filter((call) => call.startsWith("api "));
    const sleeps = (calls: string[]) => calls.filter((call) => call.startsWith("sleep "));
    const uploads = (calls: string[]) => calls.filter((call) => call.startsWith("release upload"));

    it("publishes when the compare API answers ahead after failing (HTTP 500 with an empty body, as seen on 2026-12-28)", () => {
      const r = retry("fail fail ahead");
      expect(r.status, r.stderr).toBe(0);
      expect(compares(r.calls)).toEqual(Array(3).fill(`api repos/shrincsnet/shrincs.review/compare/${PREV_SHA}...${SHA} --jq .status`));
      expect(sleeps(r.calls)).toEqual(["sleep 15", "sleep 30"]);
      expect(r.stdout).toContain("::warning::GitHub compare API attempt 1 for");
      expect(r.stdout).toContain("failed (gh api exited 1); retrying in 15s");
      // The pointer still goes last.
      expect(uploads(r.calls)).toEqual([
        "release upload site-current site.tgz site.tgz.sigstore.json --repo shrincsnet/shrincs.review --clobber",
        "release upload site-current site-current.json --repo shrincsnet/shrincs.review --clobber",
      ]);
    });

    it("does not publish when a retry answers behind, diverged or identical", () => {
      for (const status of ["behind", "diverged", "identical"]) {
        const r = retry(`fail ${status}`);
        expect(r.status, r.stderr).toBe(0);
        expect(r.stdout).toContain(`${SHA} is ${status} relative to published ${PREV_SHA}; not publishing`);
        expect(compares(r.calls)).toHaveLength(2);
        expect(uploads(r.calls)).toEqual([]);
      }
    });

    it("fails without publishing after 5 attempts with no answer", () => {
      const r = retry("fail fail fail fail fail");
      expect(r.status).toBe(1);
      expect(compares(r.calls)).toHaveLength(5);
      expect(sleeps(r.calls)).toEqual(["sleep 15", "sleep 30", "sleep 60", "sleep 90"]);
      expect(r.stdout).toContain(`::error::cannot tell whether ${SHA} is ahead of published ${PREV_SHA}: the GitHub compare API gave no answer in 5 attempts (last: gh api exited 1); not publishing`);
      expect(uploads(r.calls)).toEqual([]);
    });

    it("counts a status GitHub does not document as no answer", () => {
      const r = retry("empty weird null null null");
      expect(r.status).toBe(1);
      expect(compares(r.calls)).toHaveLength(5);
      expect(r.stdout).toContain("failed (unexpected status ''); retrying in 15s");
      expect(r.stdout).toContain("failed (unexpected status 'weird'); retrying in 30s");
      expect(r.stdout).toContain("(last: unexpected status 'null'); not publishing");
      expect(uploads(r.calls)).toEqual([]);
      const late = retry("null ahead");
      expect(late.status, late.stderr).toBe(0);
      expect(uploads(late.calls)).toHaveLength(2);
    });
  });

  it("publishes a newer run whose commit is ahead", () => {
    const r = run({
      GH_ASSETS_JSON: JSON.stringify({ assets: [{ name: "site-current.json" }, { name: "site.tgz" }] }),
      GH_POINTER_JSON: pointer(),
      GH_COMPARE_STATUS: "ahead",
    });
    expect(r.status, r.stderr).toBe(0);
    expect(r.calls.some((call) => call.startsWith("release download site-current"))).toBe(true);
    expect(r.calls.filter((call) => call.startsWith("release upload"))).toHaveLength(2);
  });
});
