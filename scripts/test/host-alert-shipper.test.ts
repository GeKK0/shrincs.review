// infra/host: the alert shipper comes with the release. Its unit, what install.sh does with it (never in the way of a release),
// and the program itself with a journalctl and a CloudWatch Logs that are made up here: only fixed strings leave the host, a
// heartbeat goes the way of an ALERT line, and the request is signed as infra/host/src/sigv4.ts signs it.
import { execFileSync, spawnSync } from "node:child_process";
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { afterAll, describe, expect, it } from "vitest";
import { sign } from "../../infra/host/src/sigv4.ts";

const hostDir = resolve(import.meta.dirname, "../../infra/host");
const SHIPPER = join(hostDir, "shrincs-alert-shipper.py");
const unit = readFileSync(join(hostDir, "systemd/shrincs-alert-shipper.service"), "utf8");
const install = readFileSync(join(hostDir, "install.sh"), "utf8");
const source = readFileSync(SHIPPER, "utf8");

const PY = spawnSync("python3", ["-I", "-c", "pass"], { stdio: "ignore" }).status === 0;
if (!PY) console.warn("host-alert-shipper.test.ts: python3 not found; skipping the tests that run the shipper");

const tmp = mkdtempSync(join(tmpdir(), "alert-shipper-test-"));
afterAll(() => rmSync(tmp, { recursive: true, force: true }));

const MARKERS = ["api-worker-failed", "api-shutdown-failed", "content-sync-failed", "bug-report-record-failed", "auto-review-failed", "auto-review-budget-exhausted"];
const HEARTBEAT = "HEARTBEAT api-alert-shipper";
const ENV = { AWS_REGION: "us-east-1", ALERT_LOG_GROUP: "/shrincs-review/api-host" };

describe("shrincs-alert-shipper.service", () => {
  const line = (key: string) => [...unit.matchAll(new RegExp(`^${key}=(.*)$`, "gm"))].map((m) => m[1]);

  it("runs the program that install.sh installs, beside the release and not out of it", () => {
    expect(line("ExecStart")).toEqual(["/usr/local/sbin/shrincs-alert-shipper"]);
    expect(unit).not.toMatch(/^[A-Za-z]+=.*\/opt\/shrincs\/current/m);
    expect(install).toMatch(/^UNITS=\(.* shrincs-alert-shipper\.service\)$/m);
    expect(install).toContain('install -o root -g root -m 0755 "$DEST/host/shrincs-alert-shipper.py" "$SBIN_DIR/shrincs-alert-shipper"');
    expect(source.startsWith("#!/usr/bin/env python3\n")).toBe(true);
  });

  it("has a user of its own that reads the journal, and keeps trying", () => {
    expect(line("DynamicUser")).toEqual(["yes"]);
    expect(line("SupplementaryGroups")).toEqual(["systemd-journal"]);
    expect(line("StateDirectory")).toEqual(["shrincs-alert-shipper"]);
    expect(line("User")).toEqual([]);
    expect(line("ReadWritePaths")).toEqual([]);
    expect(line("Restart")).toEqual(["always"]);
    expect(line("StartLimitIntervalSec")).toEqual(["0"]);
    expect(line("WantedBy")).toEqual(["multi-user.target"]);
  });

  it("gets the region and the proxy from api.env, and names the log group of the host", () => {
    expect(line("EnvironmentFile")).toEqual(["/etc/shrincs/api.env"]);
    expect(line("Environment")).toEqual(["ALERT_LOG_GROUP=/shrincs-review/api-host", "CURSOR_FILE=/var/lib/shrincs-alert-shipper/cursor"]);
    // modules/web-host names the group "/<name_prefix>/api-host"; the default prefix is the one of production.
    expect(readFileSync(join(hostDir, "../modules/web-host/main.tf"), "utf8")).toMatch(/resource "aws_cloudwatch_log_group" "api" \{\n\s+name\s+= "\/\$\{var\.name_prefix\}\/api-host"/);
    expect(readFileSync(join(hostDir, "../envs/prod/variables.tf"), "utf8")).toMatch(/variable "name_prefix" \{\n\s+type\s+= string\n\s+default\s+= "shrincs-review"/);
  });

  it("is hardened like the units of the API", () => {
    const api = readFileSync(join(hostDir, "systemd/litestream.service"), "utf8");
    const hardening = (text: string) => text.slice(text.indexOf("# Hardening"), text.indexOf("[Install]")).trim().split("\n").slice(1).filter((l) => !l.startsWith("ReadWritePaths="));
    expect(hardening(unit).length).toBeGreaterThan(20);
    expect(hardening(unit)).toEqual(hardening(api));
    expect(line("MemoryMax")[0]).toMatch(/^\d+M$/);
  });
});

describe("install.sh and the alert shipper", () => {
  it("no systemctl step of the shipper can end or hold up an install", () => {
    const steps = install.split("\n").filter((l) => /^\s*systemctl .*shrincs-alert-shipper/.test(l));
    expect(steps.map((l) => l.trim().split(" || ")[0])).toEqual(["systemctl enable shrincs-alert-shipper.service", "systemctl --no-block restart shrincs-alert-shipper.service"]);
    for (const l of steps) expect(l).toMatch(/ \|\| log "WARNING: /);
    // Not in the list of units that must be enabled for the install to go on.
    expect(install).toContain("systemctl enable litestream.service shrincs-api.service shrincs-snapshot.timer shrincs-export.timer\n");
    // It runs before the API starts again, so the lines of that start are read.
    expect(install.indexOf("systemctl --no-block restart shrincs-alert-shipper.service")).toBeLessThan(install.indexOf("systemctl restart shrincs-api.service"));
    expect(install.indexOf("systemctl --no-block restart shrincs-alert-shipper.service")).toBeGreaterThan(install.indexOf('SHIPPER_SINCE="$(date +%s)"'));
  });

  it("a program that cannot be copied is a warning, and the install goes on", () => {
    const copy = install.split("\n").filter((l) => l.includes('"$SBIN_DIR/shrincs-alert-shipper"'));
    expect(copy).toHaveLength(1);
    expect(copy[0]).toMatch(/^install -o root -g root -m 0755 "\$DEST\/host\/shrincs-alert-shipper\.py" "\$SBIN_DIR\/shrincs-alert-shipper" \|\| log "WARNING: /);
    // The line itself, with a release that lacks the program: `install` fails as it does on a directory that it cannot write.
    const out = execFileSync("bash", ["-c", `set -euo pipefail
DEST='${join(tmp, "no-release")}' SBIN_DIR='${tmp}'
log() { echo "log: $1"; }
${copy[0]}
echo "the install goes on"`], { encoding: "utf8", stdio: ["ignore", "pipe", "ignore"], timeout: 30_000 });
    expect(out).toBe(`log: WARNING: ${tmp}/shrincs-alert-shipper could not be installed: the alert shipper runs an older program, or none\nthe install goes on\n`);
    expect(existsSync(join(tmp, "shrincs-alert-shipper"))).toBe(false);
  });

  // The part of install.sh that looks for the shipper's line, with a journalctl and a clock that are made up here. Only the made-up
  // `sleep` moves the clock, so no test waits and none depends on the second or the speed of its run: with the real clock a limit of one
  // second was over after one look whenever a second began between the start and that look (2 of 13 runs on 2026-12-28).
  const from = install.indexOf("# ---- the alert path shows that it delivers");
  const to = install.indexOf("# ---- keep the current release");
  const part = install.slice(from, to);
  const ACCEPTED = `shrincs-alert-shipper: CloudWatch Logs accepted "${HEARTBEAT}" in /shrincs-review/api-host journal-i-0abc`;
  const FAILED = "shrincs-alert-shipper: send attempt 1 failed: <urlopen error Tunnel connection failed: 403 Forbidden>";
  let n = 0;
  /** `journal` is the body of a shell function; $calls is the number of this call. `ago`: seconds since the shipper started. */
  const run = (journal: string, o: { ago?: number; seconds?: number | string; start?: number; skip?: number } = {}) => {
    const count = join(tmp, `calls-${n++}`);
    const out = execFileSync("bash", ["-c", `set -euo pipefail
START=${o.start ?? 1} SHRINCS_SKIP_SYSTEMCTL=${o.skip ?? 0} SHRINCS_ALERT_PROOF_SECONDS='${o.seconds ?? 30}'
now=$(date +%s); date() { echo "$now"; }; sleep() { now=$((now + $1)); }
${o.start === 0 ? "" : `SHIPPER_SINCE=$(($(date +%s) - ${o.ago ?? 600}))`}
log() { echo "log: $1"; }; die() { echo "die: $1"; exit 1; }
timeout() { shift; "$@"; }
journalctl() { echo "$*" >> ${count}; calls=$(wc -l < ${count}); ${journal}; }
${part}
echo "the install goes on"`], { encoding: "utf8", timeout: 30_000 });
    return { out, calls: existsSync(count) ? readFileSync(count, "utf8").trim().split("\n") : [] };
  };

  it("is the part after the API is healthy, and nothing in it ends the install", () => {
    expect(from).toBeGreaterThan(install.indexOf('die "release $VERSION is installed but not healthy"'));
    expect(to).toBeGreaterThan(from);
    expect(part).not.toMatch(/\bdie\b|\bexit\b/);
  });

  it("says that CloudWatch Logs accepted a marker, from the journal since this start", () => {
    const r = run(`echo '${FAILED}'; echo '${ACCEPTED}'`);
    expect(r.out).toContain("log: alert shipper: CloudWatch Logs accepted a marker");
    expect(r.out).not.toContain("WARNING");
    expect(r.out).toContain("the install goes on");
    expect(r.calls).toHaveLength(1);
    expect(r.calls[0]).toMatch(/^-q --no-pager -o cat -u shrincs-alert-shipper\.service --since @\d{10}$/);
  });

  it("says loudly that nothing is delivered, and the install goes on without a wait when the shipper has run for a while", () => {
    const r = run(`echo '${FAILED}'`, { ago: 600 });
    expect(r.out).toMatch(/log: WARNING: THE ALERT SHIPPER DELIVERS NOTHING\. CloudWatch Logs has accepted no marker since its start 600 s ago, so no ALERT alarm of this host can fire\./);
    expect(r.out).toContain("the install goes on");
    expect(r.calls).toHaveLength(1);
  });

  it("waits for a shipper that has just started, but not longer than SHRINCS_ALERT_PROOF_SECONDS after its start", () => {
    const late = run(`if [ "$calls" -ge 3 ]; then echo '${ACCEPTED}'; fi`, { ago: 0, seconds: 20 });
    expect(late.out).toContain("log: alert shipper: CloudWatch Logs accepted a marker");
    expect(late.calls).toHaveLength(3);
    // It looks at once and then after each second, the last time when the limit is reached.
    for (const [ago, seconds, looks] of [[0, 3, 4], [0, 1, 2], [28, 30, 3], [3, 3, 1]] as const) {
      const never = run("true", { ago, seconds });
      expect(never.out).toContain(`WARNING: THE ALERT SHIPPER DELIVERS NOTHING. CloudWatch Logs has accepted no marker since its start ${Math.max(ago, seconds)} s ago`);
      expect(never.out).toContain("the install goes on");
      expect(never.calls, `${ago} ${seconds}`).toHaveLength(looks);
    }
  });

  it("a journal that cannot be read is a warning too, and a wrong limit is the default one", () => {
    const r = run("return 1", { ago: 600 });
    expect(r.out).toContain("WARNING: THE ALERT SHIPPER DELIVERS NOTHING");
    expect(r.out).toContain("the install goes on");
    // Without the check bash would do arithmetic on these: an unset name ends a `set -u` script, and an index can run a command.
    for (const seconds of ["x", "9999", "a[$(exit 9)]", "", "0x10"]) expect(run("true", { ago: 600, seconds }).out).toContain("the install goes on");
    expect(run("true", { ago: 600, seconds: 0 }).out).toContain("the install goes on");
    // "08" is not a number to bash (a wrong octal one): the default limit is used, so the check still waits for a late shipper.
    const octal = run(`if [ "$calls" -ge 3 ]; then echo '${ACCEPTED}'; fi`, { ago: 0, seconds: "08" });
    expect(octal.out).toContain("log: alert shipper: CloudWatch Logs accepted a marker");
    expect(octal.calls).toHaveLength(3);
  });

  it("does not look when the install started nothing", () => {
    for (const o of [{ start: 0 }, { skip: 1 }]) {
      const r = run("true", o);
      expect(r.out).toBe("the install goes on\n");
      expect(r.calls).toEqual([]);
    }
  });

  it("points to a delivery check that does not depend on how long the shipper has run", () => {
    // A heartbeat line every five minutes pushes the "accepted" line out of the newest lines: a check by line count reads as a fault on a healthy host.
    const CHECK = "journalctl -u shrincs-alert-shipper -b --no-pager | grep -E 'CloudWatch Logs accepted|send attempt' | tail -n 3";
    const readme = readFileSync(join(hostDir, "README.md"), "utf8");
    const runbook = readFileSync(resolve(hostDir, "../docs/runbooks/api-release.md"), "utf8");
    for (const text of [install, readme, runbook]) {
      expect(text).toContain(CHECK);
      expect(text).not.toMatch(/journalctl -u shrincs-alert-shipper[^|\n`"]* -n \d+/);
    }
    // The filter of the check, on what the journal holds an hour after a good start and after a later failure.
    const filter = CHECK.slice(CHECK.indexOf("| grep"));
    const show = (lines: string[]) => execFileSync("bash", ["-c", `printf '%s\\n' "$@" ${filter}`, "-", ...lines], { encoding: "utf8" }).trim().split("\n");
    const beats = Array<string>(12).fill(`shrincs-alert-shipper[42]: ${HEARTBEAT}`);
    expect(show([ACCEPTED, ...beats]).at(-1)).toBe(ACCEPTED);
    expect(show([ACCEPTED, ...beats, FAILED, ...beats]).at(-1)).toBe(FAILED);
    expect(show([ACCEPTED, FAILED, ACCEPTED, ...beats]).at(-1)).toBe(ACCEPTED);
  });

  it("looks for the line that the shipper prints", () => {
    const wanted = /\*'(shrincs-alert-shipper: CloudWatch Logs accepted )'\*/.exec(part)?.[1];
    expect(wanted).toBeDefined();
    expect(ACCEPTED.startsWith(wanted!)).toBe(true);
    expect(source).toContain('print(f"shrincs-alert-shipper: {text}", file=sys.stderr, flush=True)');
    expect(source).toContain('say(f"CloudWatch Logs accepted \\"{marker}\\" in {LOG_GROUP} {stream}")');
  });
});

/** Runs a snippet with the shipper loaded as `S` (python3 -I -B: nothing from the directory or the environment is imported, no cache is written). */
function py(snippet: string, env: Record<string, string> = {}, args: string[] = []): { stdout: string; stderr: string; status: number | null } {
  const prelude = [
    "import importlib.util, io, json, os, sys",
    "spec = importlib.util.spec_from_file_location('alert_shipper', sys.argv[1])",
    "S = importlib.util.module_from_spec(spec); spec.loader.exec_module(S)",
  ].join("\n");
  const r = spawnSync("python3", ["-I", "-B", "-c", `${prelude}\n${snippet}`, SHIPPER, ...args], { env: { PATH: process.env.PATH ?? "", ...ENV, ...env }, encoding: "utf8", timeout: 60_000 });
  return { stdout: r.stdout, stderr: r.stderr, status: r.status };
}

describe.skipIf(!PY)("shrincs-alert-shipper.py", () => {
  it("is Python that the host has: the standard library only", () => {
    const imports = [...source.matchAll(/^(?:import|from) (.+)$/gm)].flatMap((m) => m[1]!.split(",").map((s) => s.trim().split(".")[0]));
    expect(imports.sort()).toEqual(["datetime", "hashlib", "hmac", "json", "os", "re", "subprocess", "sys", "threading", "time", "urllib", "urllib"]);
    expect(py("print(S.HEARTBEAT, S.HEARTBEAT_SECONDS, S.LOG_GROUP, S.ENDPOINT)").stdout).toBe(`${HEARTBEAT} 300 /shrincs-review/api-host https://logs.us-east-1.amazonaws.com/\n`);
  });

  it("signs a CloudWatch Logs call as infra/host/src/sigv4.ts does", () => {
    const body = JSON.stringify({ logGroupName: "/shrincs-review/api-host", logStreamName: "journal-i-0abc", logEvents: [{ timestamp: 1798491600000, message: HEARTBEAT }] });
    const credentials = { accessKeyId: "AKIDEXAMPLE", secretAccessKey: "wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY", sessionToken: "token/with+signs==" };
    const out = py(
      `import datetime
h = S.signed_headers("PutLogEvents", ${JSON.stringify(body)}.encode(), (${JSON.stringify(credentials.accessKeyId)}, ${JSON.stringify(credentials.secretAccessKey)}, ${JSON.stringify(credentials.sessionToken)}), datetime.datetime(2026, 12, 28, 21, 40, 0, tzinfo=datetime.timezone.utc))
print(json.dumps(h))`,
    );
    const got = JSON.parse(out.stdout) as Record<string, string>;
    const want = sign({
      method: "POST", url: "https://logs.us-east-1.amazonaws.com/", body, region: "us-east-1", service: "logs", credentials, date: new Date("2026-12-28T21:40:00Z"),
      headers: { "Content-Type": "application/x-amz-json-1.1", "X-Amz-Target": "Logs_20140328.PutLogEvents" },
    });
    expect(got.Authorization).toBe(want.authorization);
    expect(got.Authorization).toContain("SignedHeaders=content-type;host;x-amz-date;x-amz-security-token;x-amz-target");
    const { Authorization: _a, ...rest } = got;
    const { authorization: _b, ...wanted } = want;
    expect(rest).toEqual(wanted);
  });

  // A journalctl that prints the lines of a file and ends: the shipper then ends with its exit code.
  const bin = join(tmp, "bin");
  mkdirSync(bin);
  writeFileSync(join(bin, "journalctl"), '#!/bin/bash\nprintf \'%s\\n\' "$@" > "$JOURNAL_ARGS"\ncat "$JOURNAL_LINES"\nexit "$JOURNAL_EXIT"\n');
  chmodSync(join(bin, "journalctl"), 0o755);
  const entry = (unitName: string, message: unknown, cursor: string) => JSON.stringify({ __CURSOR: cursor, _SYSTEMD_UNIT: unitName, MESSAGE: message });
  let runs = 0;
  /** Runs main() with that journal. Sending is replaced: `fail` names markers that CloudWatch Logs refuses. */
  const follow = (lines: string[], o: { cursor?: string; exit?: number; fail?: string[] } = {}) => {
    const dir = join(tmp, `run-${runs++}`);
    mkdirSync(dir);
    writeFileSync(join(dir, "lines"), lines.map((l) => `${l}\n`).join(""));
    if (o.cursor !== undefined) writeFileSync(join(dir, "cursor"), o.cursor);
    const r = py(
      `shipped = []
def fake(marker):
    if marker in json.loads(sys.argv[3]): raise RuntimeError("refused")
    shipped.append(marker); return "journal-i-0abc"
S.ship_marker = fake
S.RETRY_SECONDS_MAX = 0
try:
    S.main(); code = "returned"
except SystemExit as e:
    code = e.code
json.dump({"shipped": shipped, "code": code}, open(sys.argv[2], "w"))`,
      { PATH: `${bin}:${process.env.PATH ?? ""}`, CURSOR_FILE: join(dir, "cursor"), JOURNAL_ARGS: join(dir, "args"), JOURNAL_LINES: join(dir, "lines"), JOURNAL_EXIT: String(o.exit ?? 0) },
      [join(dir, "result"), JSON.stringify(o.fail ?? [])],
    );
    const result = JSON.parse(readFileSync(join(dir, "result"), "utf8")) as { shipped: string[]; code: number | string };
    return { ...result, ...r, args: readFileSync(join(dir, "args"), "utf8").trim().split("\n"), cursor: existsSync(join(dir, "cursor")) ? readFileSync(join(dir, "cursor"), "utf8") : undefined };
  };
  const API = "shrincs-api.service";
  const OWN = "shrincs-alert-shipper.service";

  it("sends the six markers and its own heartbeat as fixed strings, and nothing else that the journal holds", () => {
    const r = follow([
      entry(OWN, HEARTBEAT, "c1"),
      entry(API, 'ALERT content-sync-failed {"stage":"fetch","error":"tarball too large","sha":"0123abcd","login":"someone"}', "c2"),
      entry(API, 'ALERT auto-review-budget-exhausted {"budget":100}', "c3"),
      entry(API, "ALERT api-worker-failed", "c4"),
      // Not markers: another name, a longer name, not at the start of the line, and ordinary lines.
      entry(API, "ALERT something-else-failed x", "c5"),
      entry(API, "ALERT api-worker-failedX", "c6"),
      entry(API, 'note: "ALERT api-worker-failed" was printed', "c7"),
      entry(API, '{"msg":"content.boot","sha":"0123abcd"}', "c8"),
      // A heartbeat is one only from the shipper's own unit, an ALERT only from the API's.
      entry(API, HEARTBEAT, "c9"),
      entry(OWN, "ALERT api-worker-failed", "c10"),
      entry(OWN, `shrincs-alert-shipper: CloudWatch Logs accepted "${HEARTBEAT}" in /shrincs-review/api-host journal-i-0abc`, "c11"),
      entry("other.service", "ALERT api-worker-failed", "c12"),
      // What journalctl prints for a message that is not text, and a line that is not JSON.
      entry(API, [65, 76, 69, 82, 84], "c13"),
      entry(API, null, "c14"),
      "-- no entries --",
      "",
      entry(API, "ALERT api-shutdown-failed: worker drain timeout after 5s", "c15"),
    ]);
    expect(r.shipped).toEqual([HEARTBEAT, "ALERT content-sync-failed", "ALERT auto-review-budget-exhausted", "ALERT api-worker-failed", "ALERT api-shutdown-failed"]);
    for (const sent of r.shipped) expect([HEARTBEAT, ...MARKERS.map((m) => `ALERT ${m}`)]).toContain(sent);
    expect(r.code).toBe(0);
    expect(r.cursor).toBe("c15");
    // It says once that delivery works. On stdout there is nothing but its heartbeat for the journal (none if this journalctl was quicker).
    expect(r.stderr).toBe(`shrincs-alert-shipper: CloudWatch Logs accepted "${HEARTBEAT}" in /shrincs-review/api-host journal-i-0abc\n`);
    expect([`${HEARTBEAT}\n`, ""]).toContain(r.stdout);
  });

  it("knows every marker that has an alarm", () => {
    const r = follow(MARKERS.flatMap((m, i) => [entry(API, `ALERT ${m} {"x":${i}}`, `a${i}`), entry(API, `ALERT ${m}: text`, `b${i}`), entry(API, `ALERT ${m}`, `c${i}`)]));
    expect(r.shipped).toEqual(MARKERS.flatMap((m) => [`ALERT ${m}`, `ALERT ${m}`, `ALERT ${m}`]));
  });

  it("follows both units from its start when it has no cursor, and from the cursor when it has one", () => {
    const first = follow([entry(OWN, HEARTBEAT, "c1")]);
    expect(first.args.slice(0, 7)).toEqual(["-f", "--no-pager", "--no-tail", "-o", "json", `_SYSTEMD_UNIT=${API}`, `_SYSTEMD_UNIT=${OWN}`]);
    expect(first.args).toHaveLength(8);
    expect(first.args[7]).toMatch(/^--since=@\d{10}$/);
    expect(Math.abs(Number(first.args[7]!.slice(9)) - Date.now() / 1000)).toBeLessThan(120);
    expect(first.cursor).toBe("c1");
    const next = follow([entry(OWN, HEARTBEAT, "c2")], { cursor: "s=abc;i=1\n" });
    expect(next.args.slice(7)).toEqual(["--after-cursor", "s=abc;i=1"]);
    expect(next.cursor).toBe("c2");
    expect(follow([entry(OWN, HEARTBEAT, "c3")], { cursor: " \n" }).args[7]).toMatch(/^--since=@\d{10}$/);
  });

  // Here the retries do not wait. On the host five tries take 31 s, so the 30-second rule saves the cursor past the marker: it is given up either way.
  it("keeps the cursor before a marker that it gave up on within 30 seconds, and says why", () => {
    const r = follow([entry(API, '{"msg":"clients"}', "c1"), entry(API, "ALERT api-worker-failed {}", "c2")], { fail: ["ALERT api-worker-failed"] });
    expect(r.shipped).toEqual([]);
    expect(r.cursor).toBe("c1");
    expect(r.stderr.trim().split("\n")).toEqual([1, 2, 3, 4, 5].map((i) => `shrincs-alert-shipper: send attempt ${i} failed: refused`));
  });

  it("drops a cursor that journalctl refuses, and only then", () => {
    const refused = follow([], { cursor: "s=gone", exit: 1 });
    expect(refused.code).toBe(1);
    expect(refused.cursor).toBeUndefined();
    expect(refused.stderr).toContain("journalctl ended with 1 before the first line; dropping the saved cursor");
    const later = follow([entry(OWN, HEARTBEAT, "c1")], { cursor: "s=fine", exit: 1 });
    expect(later.code).toBe(1);
    expect(later.cursor).toBe("c1");
    expect(follow([], { exit: 1 }).code).toBe(1);
    expect(follow([], { cursor: "s=fine", exit: 0 }).cursor).toBe("s=fine");
  });

  it("prints a heartbeat at its start and then every five minutes, while journalctl runs", () => {
    const r = py(
      `class Journalctl:
    polls = 0
    def poll(self):
        self.polls += 1
        return None if self.polls <= 3 else 0
slept = []
S.time.sleep = slept.append
S.beat(Journalctl())
print(json.dumps(slept))`,
    );
    expect(r.stdout).toBe(`${`${HEARTBEAT}\n`.repeat(3)}[300, 300, 300]\n`);
    // period of the alarm = time between two heartbeats: three periods without one are at least two lost heartbeats.
    const tf = readFileSync(join(hostDir, "../modules/observability/api-shipper-heartbeat.tf"), "utf8");
    expect(/metric_name = aws_cloudwatch_log_metric_filter\.api_shipper_heartbeat[^}]*?period\s+= (\d+)/s.exec(tf)?.[1]).toBe("300");
  });

  it("ends the whole program when the heartbeat cannot be printed: systemd starts it again", () => {
    const r = py(`class Journalctl:
    def poll(self): return None
sys.stdout = open(os.devnull)
S.beat(Journalctl())
os._exit(0)`);
    expect(r.status).toBe(1);
  });

  /** Runs ship() for each marker with a CloudWatch Logs that answers from `plan`: "ok", an error name, or "rejected". */
  const send = (markers: string[], plan: string[]) => {
    const r = py(
      `plan = json.loads(sys.argv[2]); calls = []
S.get_creds_and_id = lambda: ("i-0abc", "AK", "SK", "ST")
def cw(op, payload, creds):
    assert creds == ("AK", "SK", "ST") and payload["logGroupName"] == "/shrincs-review/api-host" and payload["logStreamName"] == "journal-i-0abc"
    if op == "PutLogEvents":
        (event,) = payload["logEvents"]
        assert sorted(event) == ["message", "timestamp"] and abs(event["timestamp"] / 1000 - S.time.time()) < 60
        calls.append(op + " " + event["message"])
    else:
        assert sorted(payload) == ["logGroupName", "logStreamName"]
        calls.append(op)
    answer = plan.pop(0) if plan else "ok"
    if answer == "rejected": return {"rejectedLogEventsInfo": {"tooOldLogEventEndIndex": 0}}
    if answer != "ok": raise S.AwsError(op, 400, answer)
    return {"nextSequenceToken": "x"}
S.cw_call = cw
S.time.sleep = lambda seconds: None
print(json.dumps({"results": [S.ship(m) for m in json.loads(sys.argv[3])], "calls": calls}))`,
      {},
      [JSON.stringify(plan), JSON.stringify(markers)],
    );
    return { ...(JSON.parse(r.stdout) as { results: boolean[]; calls: string[] }), said: r.stderr.trim().split("\n").filter(Boolean) };
  };

  it("makes its log stream once and says once that CloudWatch Logs accepts", () => {
    const r = send([HEARTBEAT, "ALERT api-worker-failed", HEARTBEAT], []);
    expect(r.results).toEqual([true, true, true]);
    expect(r.calls).toEqual(["CreateLogStream", `PutLogEvents ${HEARTBEAT}`, "PutLogEvents ALERT api-worker-failed", `PutLogEvents ${HEARTBEAT}`]);
    expect(r.said).toEqual([`shrincs-alert-shipper: CloudWatch Logs accepted "${HEARTBEAT}" in /shrincs-review/api-host journal-i-0abc`]);
    expect(send([HEARTBEAT], ["ResourceAlreadyExistsException"]).results).toEqual([true]);
  });

  it("makes the stream again when it is gone, and gives up on a marker after five tries", () => {
    const gone = send([HEARTBEAT], ["ok", "ResourceNotFoundException"]);
    expect(gone.calls).toEqual(["CreateLogStream", `PutLogEvents ${HEARTBEAT}`, "CreateLogStream", `PutLogEvents ${HEARTBEAT}`]);
    expect(gone.results).toEqual([true]);
    const denied = send([HEARTBEAT, HEARTBEAT], ["ok", ...Array<string>(5).fill("AccessDeniedException")]);
    expect(denied.results).toEqual([false, true]);
    expect(denied.said).toEqual([
      ...[1, 2, 3, 4, 5].map((i) => `shrincs-alert-shipper: send attempt ${i} failed: PutLogEvents: HTTP 400 AccessDeniedException`),
      `shrincs-alert-shipper: CloudWatch Logs accepted "${HEARTBEAT}" in /shrincs-review/api-host journal-i-0abc`,
    ]);
    expect(send([HEARTBEAT], ["AccessDeniedException"]).said[0]).toBe("shrincs-alert-shipper: send attempt 1 failed: CreateLogStream: HTTP 400 AccessDeniedException");
    expect(send([HEARTBEAT], ["ok", "rejected", "rejected", "rejected", "rejected", "rejected"]).results).toEqual([false]);
  });

  it("says that delivery works again after a failure", () => {
    const r = send([HEARTBEAT, HEARTBEAT, HEARTBEAT], ["ok", "ok", "ThrottlingException", "ok", "ok"]);
    expect(r.results).toEqual([true, true, true]);
    const accepted = `shrincs-alert-shipper: CloudWatch Logs accepted "${HEARTBEAT}" in /shrincs-review/api-host journal-i-0abc`;
    expect(r.said).toEqual([accepted, "shrincs-alert-shipper: send attempt 1 failed: PutLogEvents: HTTP 400 ThrottlingException", accepted]);
  });

  it("posts JSON 1.1 to the regional endpoint and reads only the name of an error", () => {
    const r = py(
      `import urllib.error
seen = {}
def urlopen(req, timeout):
    seen.update(url=req.full_url, method=req.get_method(), timeout=timeout, body=req.data.decode(), headers=sorted(k.lower() for k in req.headers))
    seen["target"] = req.get_header("X-amz-target")
    raise urllib.error.HTTPError(req.full_url, 400, "Bad Request", {}, io.BytesIO(sys.argv[2].encode()))
S.urllib.request.urlopen = urlopen
try:
    S.cw_call("CreateLogStream", {"logGroupName": "/shrincs-review/api-host", "logStreamName": "journal-i-0abc"}, ("AK", "SK", "ST"))
except S.AwsError as e:
    print(json.dumps({"kind": e.kind, "text": str(e), **seen}))`,
      {},
      ['{"__type":"com.amazonaws.logs#ResourceAlreadyExistsException","message":"The specified log stream already exists"}'],
    );
    expect(JSON.parse(r.stdout)).toEqual({
      kind: "ResourceAlreadyExistsException", text: "CreateLogStream: HTTP 400 ResourceAlreadyExistsException",
      url: "https://logs.us-east-1.amazonaws.com/", method: "POST", timeout: 15, target: "Logs_20140328.CreateLogStream",
      body: '{"logGroupName":"/shrincs-review/api-host","logStreamName":"journal-i-0abc"}',
      headers: ["authorization", "content-type", "host", "x-amz-date", "x-amz-security-token", "x-amz-target"],
    });
  });
});
