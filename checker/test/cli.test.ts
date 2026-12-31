import { spawnSync } from "node:child_process";
import { cpSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { stringify } from "yaml";
import { describe, expect, it } from "vitest";
import { validateRepo } from "../src/validate.ts";
import { ROOT, conRec, findingData, pinRec, reviewRec, spcRec } from "./fixtures.ts";

function tempRepo(): string {
  const dir = mkdtempSync(join(tmpdir(), "shrincs-check-"));
  cpSync(join(ROOT, "policy"), join(dir, "policy"), { recursive: true });
  mkdirSync(join(dir, "baseline"), { recursive: true });
  writeFileSync(join(dir, "baseline", "CURRENT"), "R0\n");
  return dir;
}

function write(root: string, path: string, data: unknown, body = "Body.\n") {
  mkdirSync(join(root, path, ".."), { recursive: true });
  writeFileSync(join(root, path), `---\n${stringify(data)}---\n${body}`);
}

describe("validate (REQ-565)", () => {
  it("derive preserves graph-first errors when adapters are also malformed", () => {
    const root = tempRepo();
    for (const path of ["graph/spec/SPC-bad.md", "crosstest/adapters/ADP-a/ADP-a.md"]) {
      mkdirSync(join(root, path, ".."), { recursive: true });
      writeFileSync(join(root, path), "bad");
    }
    const result = spawnSync("bun", [join(ROOT, "checker/src/cli.ts"), "derive", root], { encoding: "utf8" });
    expect(result.status).toBe(1);
    expect(result.stdout).toBe("");
    expect(result.stderr).toContain("checker: derive: starting (");
    expect(result.stderr).toContain("graph/spec/SPC-bad.md: missing front matter\n");
  });
  it("keeps command errors out of JSON output and distinguishes usage from bad input", () => {
    const root = tempRepo();
    const run = (...args: string[]) => spawnSync("bun", [join(ROOT, "checker/src/cli.ts"), ...args, "--json"], { encoding: "utf8" });
    const unknown = run("unknown");
    expect(unknown.status).toBe(2);
    expect(unknown.stdout).toBe("");
    expect(unknown.stderr).toContain("checker: unknown: starting (");
    expect(unknown.stderr).toContain("unknown command: unknown (expected validate, derive, lint-pr-body, presubmit, rank-graveyard or atlas)\n");
    const context = join(root, "context.json");
    writeFileSync(context, "{");
    expect(run("validate", root, `--implementer-context=${context}`)).toMatchObject({ status: 1, stdout: "", stderr: expect.stringMatching(/JSON/i) });
    writeFileSync(context, "{}");
    const ok = run("validate", root, `--implementer-context=${context}`);
    expect(ok.status).toBe(0);
    expect(ok.stderr).toContain("checker: validate: starting (");
  });
  it("passes on an empty repo", () => {
    expect(validateRepo(tempRepo()).issues.filter((i) => i.level === "error")).toEqual([]);
  });
  it("passes on a small consistent repo", () => {
    const root = tempRepo();
    const pin = pinRec();
    write(root, pin.path, pin.data);
    write(root, "graph/spec/SPC-root.md", spcRec("root").data);
    write(root, "graph/concepts/CON-a.md", conRec("a").data);
    write(root, "findings/FND-000001/finding.md", findingData("FND-000001"));
    const r = reviewRec("FND-000001", 2, "valid");
    write(root, r.path, r.data);
    const { repo, issues } = validateRepo(root);
    expect(issues.filter((i) => i.level === "error")).toEqual([]);
    expect(repo.findings[0]?.reviews).toHaveLength(1);
  });
  it("reports malformed front matter instead of throwing", () => {
    const root = tempRepo();
    mkdirSync(join(root, "graph/concepts"), { recursive: true });
    writeFileSync(join(root, "graph/concepts/CON-bad.md"), "no front matter\n");
    expect(validateRepo(root).issues.map((i) => i.rule)).toContain("schema.front-matter");
  });
  it("CLI exits non-zero on errors and zero on flags only", () => {
    const root = tempRepo();
    write(root, "graph/concepts/CON-a.md", conRec("a").data, "<!-- hidden -->\n");
    const ok = spawnSync("bun", [join(ROOT, "checker/src/cli.ts"), "validate", root], { encoding: "utf8" });
    expect(ok.status).toBe(0);
    expect(ok.stderr).toContain("content.html-comment");
    write(root, "graph/concepts/CON-b.md", { ...conRec("b").data, status: "accepted" });
    const bad = spawnSync("bun", [join(ROOT, "checker/src/cli.ts"), "validate", root], { encoding: "utf8" });
    expect(bad.status).toBe(1);
    expect(bad.stderr).toContain("schema.derived-field");
  });
});

// Issue 389: the gate lints the PR body only once the PR exists, when GitHub has already made the upstream backlink.
describe("lint-pr-body (REQ-1218, before the PR is opened)", () => {
  const cli = join(ROOT, "checker/src/cli.ts");
  const run = (...a: string[]) => spawnSync("bun", [cli, "lint-pr-body", ...a], { encoding: "utf8" });
  const bodyFile = (text: string) => {
    const f = join(mkdtempSync(join(tmpdir(), "shrincs-body-")), "body.md");
    writeFileSync(f, text);
    return f;
  };
  it("fails on a clickable upstream issue or PR link, a mention and a cross-reference", () => {
    const f = bodyFile("## Untrusted sources consulted\n\nhttps://github.com/SHRINCS/shrincs-bip/issues/29\n\nthanks @someone, see other/repo#12\n");
    const r = run(f, ROOT);
    expect(r.status).toBe(1);
    expect(r.stderr).toContain("error PR body: [notify.upstream-url] line 3");
    expect(r.stderr).toContain("[notify.mention] line 5");
    expect(r.stderr).toContain("[notify.cross-ref] line 5");
    expect(r.stdout).toContain("FAIL: 3 error(s)");
    const j = JSON.parse(run(f, ROOT, "--json").stdout) as { errors: { rule: string }[] };
    expect(j.errors.map((e) => e.rule)).toEqual(["notify.upstream-url", "notify.mention", "notify.cross-ref"]);
  });
  it("passes when the upstream link is in a code span, and with the default repo root", () => {
    const f = bodyFile("## Untrusted sources consulted\n\n`https://github.com/SHRINCS/shrincs-bip/issues/29`\n");
    const r = run(f, ROOT);
    expect(r.status).toBe(0);
    expect(r.stdout).toMatch(/^ok: /);
    expect(spawnSync("bun", [cli, "lint-pr-body", f], { encoding: "utf8", cwd: ROOT }).status).toBe(0);
  });
  it("passes the repository's own PR template", () => {
    expect(run(join(ROOT, ".github/pull_request_template.md"), ROOT).status).toBe(0);
  });
  it("exits 2 without a file or with an unreadable one", () => {
    expect(run().status).toBe(2);
    const r = run(join(tmpdir(), "shrincs-no-such-body.md"), ROOT);
    expect(r.status).toBe(2);
    expect(r.stderr).toContain("cannot read");
  });
});

describe("checker CLI help & unknown flag fast-exit (#190105) and template HTML comments (#150619)", () => {
  const cli = join(ROOT, "checker/src/cli.ts");
  const runCliProc = (...a: string[]) => spawnSync("bun", [cli, ...a], { encoding: "utf8" });

  it("prints usage and exits 0 on --help and -h without starting progress or taking a slot", () => {
    for (const flag of ["--help", "-h"]) {
      const r = runCliProc(flag);
      expect(r.status).toBe(0);
      expect(r.stdout).toContain("Usage: bun checker/src/cli.ts");
      expect(r.stdout).toContain("validate");
      expect(r.stdout).toContain("presubmit");
      expect(r.stdout).toContain("lint-pr-body");
      expect(r.stderr).toBe("");
    }
  });

  it("prints usage to stderr and exits 2 on unknown leading flags without taking a slot", () => {
    for (const flag of ["--bogus-flag", "-z"]) {
      const r = runCliProc(flag);
      expect(r.status).toBe(2);
      expect(r.stdout).toBe("");
      expect(r.stderr).toContain(`unknown flag: ${flag}`);
      expect(r.stderr).toContain("Usage: bun checker/src/cli.ts");
      expect(r.stderr).not.toContain("starting (");
    }
  });

  it("templates contain no HTML comments and lead-research mentions presubmit alongside lint-pr-body", () => {
    const tplDir = join(ROOT, "protocol/templates");
    const files = readdirSync(tplDir).filter((f) => f.endsWith(".md"));
    expect(files.length).toBeGreaterThanOrEqual(17);
    for (const f of files) {
      const text = readFileSync(join(tplDir, f), "utf8");
      expect(text, f).not.toContain("<!--");
      expect(text, f).not.toContain("-->");
    }
    const leadResearch = readFileSync(join(tplDir, "lead-research.md"), "utf8");
    expect(leadResearch).toContain("presubmit");
    expect(leadResearch).toContain("lint-pr-body");
  });
});
