// The two flow alarms of the merge path (swarm-efficiency audit of 2026-12-28, action T05-A4): gate runs that end at the
// Lambda timeout, and a merge train that has stopped pushing. Until then nothing alarmed on either, and the audit puts
// the gate stall of 2026-12-26 at about 34 hours before someone read CloudWatch by hand. Static checks over the HCL,
// plus the log lines the two filters read, so that a renamed field or a shorter window cannot leave an alarm that never
// fires or one that mails on every burst.
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { INFRA, read, resources, stripComments } from "./hcl.ts";

const code = (p: string): string => stripComments(read(join(INFRA, p)));
const block = (path: string, type: string, name: string): string => {
  const b = resources(code(path), type).find((r) => r.name === name);
  if (!b) throw new Error(`missing ${type}.${name} in ${path}`);
  return b.body;
};
const int = (body: string, key: string): number => {
  const m = new RegExp(`\\b${key}\\s*=\\s*(\\d+)\\b`).exec(body);
  if (!m) throw new Error(`no numeric ${key}`);
  return Number(m[1]);
};
/** The text of an HCL string argument, with `\"` unescaped. */
const str = (body: string, key: string): string => {
  const m = new RegExp(`\\b${key}\\s*=\\s*"((?:[^"\\\\]|\\\\.)*)"`).exec(body);
  if (!m) throw new Error(`no string ${key}`);
  return (m[1] ?? "").replace(/\\"/g, '"');
};

describe("gate runs that end at the Lambda timeout", () => {
  const OBS = "modules/observability/hygiene-timeouts.tf";
  const filter = block(OBS, "aws_cloudwatch_log_metric_filter", "hygiene_timeouts");
  const alarm = block(OBS, "aws_cloudwatch_metric_alarm", "hygiene_timeouts");
  const guard = /count\s*=\s*var\.hygiene_function_name == null \|\| var\.hygiene_function_name == "" \? 0 : 1/;

  it("counts REPORT lines that end with Status: timeout in the gate's own log group", () => {
    expect(filter).toMatch(guard);
    expect(filter).toMatch(/log_group_name\s*=\s*"\/aws\/lambda\/\$\{var\.hygiene_function_name\}"/);
    expect(code("envs/prod/main.tf")).toMatch(/hygiene_function_name\s*=\s*module\.github_app_broker\.function_names\["hygiene"\]/);
    // The module names the function's log group the same way, and gives the function no other log format.
    const broker = code("modules/github-app-broker/main.tf");
    expect(block("modules/github-app-broker/main.tf", "aws_cloudwatch_log_group", "fn")).toMatch(/name\s*=\s*"\/aws\/lambda\/\$\{var\.name_prefix\}-\$\{each\.key\}"/);
    expect(broker, "a JSON log format changes the REPORT line: update the hygiene_timeouts filter pattern").not.toMatch(/logging_config/);

    const pattern = str(filter, "pattern");
    expect(pattern).toBe('"Status: timeout"');
    const phrase = pattern.slice(1, -1);
    // Lambda's text REPORT lines as the gate's log group holds them (2026-12-28; request IDs replaced).
    const timedOut = "REPORT RequestId: 00000000-0000-4000-8000-000000000001\tDuration: 600000.00 ms\tBilled Duration: 600000 ms\tMemory Size: 10240 MB\tMax Memory Used: 8440 MB\tStatus: timeout\n";
    const finished = "REPORT RequestId: 00000000-0000-4000-8000-000000000002\tDuration: 7668.12 ms\tBilled Duration: 7669 ms\tMemory Size: 10240 MB\tMax Memory Used: 9152 MB\t\n";
    expect(timedOut).toContain(phrase);
    expect(finished).not.toContain(phrase);
  });

  it("publishes 1 per timeout and 0 while the gate logs anything else, so the alarm reads recent periods only", () => {
    expect(str(filter, "value")).toBe("1");
    expect(str(filter, "default_value")).toBe("0");
    expect(filter).not.toMatch(/dimensions/);
    expect(str(filter, "namespace")).toBe("Shrincs/Hygiene");
    expect(str(filter, "name")).toBe("${var.name_prefix}-hygiene-timeouts");
  });

  it("alarms on 10 or more in each of two 15-minute windows in a row: one burst is not an alarm", () => {
    expect(alarm).toMatch(guard);
    expect(alarm).toMatch(/namespace\s*=\s*aws_cloudwatch_log_metric_filter\.hygiene_timeouts\[0\]\.metric_transformation\[0\]\.namespace/);
    expect(alarm).toMatch(/metric_name\s*=\s*aws_cloudwatch_log_metric_filter\.hygiene_timeouts\[0\]\.metric_transformation\[0\]\.name/);
    expect(alarm).toMatch(/statistic\s*=\s*"Sum"/);
    expect(int(alarm, "period")).toBe(900);
    expect(int(alarm, "threshold")).toBe(10);
    // CloudWatch evaluates once a minute on windows that end at that minute (a sliding window, its default). Replayed
    // that way on 2026-12-26..28, one window alone went to ALARM 17 times and two windows in a row twice.
    expect(int(alarm, "evaluation_periods")).toBe(2);
    expect(int(alarm, "datapoints_to_alarm")).toBe(int(alarm, "evaluation_periods"));
    expect(alarm).toMatch(/comparison_operator\s*=\s*"GreaterThanOrEqualToThreshold"/);
    // No log lines means the gate is not running: it has no timeouts then, and other alarms cover it.
    expect(alarm).toMatch(/treat_missing_data\s*=\s*"notBreaching"/);
    expect(alarm).toMatch(/alarm_actions\s*=\s*\[aws_sns_topic\.alerts\.arn\]/);
    expect(alarm).not.toMatch(/ok_actions|insufficient_data_actions|actions_enabled/);
  });

  it("can fire: a gate whose every slot times out reaches the threshold in each period", () => {
    const broker = code("modules/github-app-broker/main.tf");
    const timeout = Number(/\bhygiene\s*=\s*\{\s*memory\s*=\s*\d+,\s*timeout\s*=\s*(\d+)/.exec(broker)?.[1]);
    const slots = Number(/variable\s+"hygiene_reserved_concurrency"\s*\{[\s\S]*?\n\s*default\s*=\s*(-?\d+)/.exec(code("modules/github-app-broker/variables.tf"))?.[1]);
    expect(timeout).toBeGreaterThanOrEqual(60);
    expect(Number.isInteger(slots)).toBe(true);
    // A period at least as long as the timeout sees about one timeout per stuck slot (at most one when the two are
    // equal, since a slot's cycle is the timeout plus a restart). -1 is unreserved: no cap to check.
    expect(int(alarm, "period")).toBeGreaterThanOrEqual(timeout);
    if (slots !== -1) expect(Math.floor((slots * int(alarm, "period")) / timeout)).toBeGreaterThanOrEqual(int(alarm, "threshold"));
  });
});

describe("a merge train that has stopped pushing", () => {
  const MT = "modules/merge-train/push-alarm.tf";
  const filter = block(MT, "aws_cloudwatch_log_metric_filter", "pushed_prs");
  const alarm = block(MT, "aws_cloudwatch_metric_alarm", "no_push");
  const windowMinutes = (int(alarm, "period") * int(alarm, "evaluation_periods")) / 60;

  it("counts the pull requests of every push from the train's own log group", () => {
    expect(filter).toMatch(/log_group_name\s*=\s*aws_cloudwatch_log_group\.train\.name/);
    expect(str(filter, "pattern")).toBe('{ ($.msg = "train.cycle") && ($.pushed > 0) }');
    expect(str(filter, "value")).toBe("$.pushed");
    expect(str(filter, "default_value")).toBe("0");
    expect(filter).not.toMatch(/dimensions/);
    expect(str(filter, "namespace")).toBe("Shrincs/MergeTrain");
  });

  it("reads the line the daemon writes: flat JSON, msg train.cycle, pushed as a number on every completed cycle", () => {
    const host = read(join(INFRA, "train/src/host.ts"));
    const cycle = /Effect\.logInfo\("train\.cycle"\)\.pipe\(\s*Effect\.annotateLogs\(\{([\s\S]*?)\}\),?\s*\)/.exec(host)?.[1] ?? "";
    expect(cycle, "the train.cycle line changed: update the pushed_prs filter in push-alarm.tf").toMatch(/\bpushed: r\.pushed\?\.prs\.length \?\? 0,/);
    expect(cycle).toMatch(/\bcandidates: r\.candidates,/);
    // A failed cycle has its own message and no `pushed`, so it never counts as a push.
    expect(host).toMatch(/Effect\.logWarning\("train\.cycle-failed"\)/);
    // The daemon writes a line for every poll of its queue that returns wake-ups (an empty poll logs nothing). At
    // today's volume that gives every five-minute window a datapoint with `default_value` 0, so the alarm is judged on
    // real zeros, 45 minutes after the last push.
    expect(host).toMatch(/Effect\.logInfo\("train\.events"\)/);
    const log = read(join(INFRA, "train/src/log.ts"));
    expect(log, "the daemon's log format changed: update the pushed_prs filter in push-alarm.tf").toMatch(/JSON\.stringify\(\{ level: logLevel\.toLowerCase\(\), msg, \.\.\.annotations,/);
    // The daemon ships these lines itself to LOG_GROUP, which the module sets to the same log group.
    expect(code("modules/merge-train/main.tf")).toMatch(/LOG_GROUP\s*=\s*aws_cloudwatch_log_group\.train\.name/);
    // As the log group holds it (2026-12-26).
    const line = '{"level":"info","msg":"train.cycle","candidates":49,"pushed":49,"dropped":0,"rebuilds":0,"ms":{"fetch":14016,"build":13589,"checks":213534,"verify":3010,"verdict":0,"push":126110,"total":426946},"points":112,"published":true}';
    const parsed = JSON.parse(line) as { msg: string; pushed: number };
    expect(parsed.msg === "train.cycle" && parsed.pushed > 0).toBe(true);
  });

  it("alarms after 9 five-minute periods in a row without a push, and a silent log counts as no push", () => {
    expect(alarm).toMatch(/namespace\s*=\s*aws_cloudwatch_log_metric_filter\.pushed_prs\.metric_transformation\[0\]\.namespace/);
    expect(alarm).toMatch(/metric_name\s*=\s*aws_cloudwatch_log_metric_filter\.pushed_prs\.metric_transformation\[0\]\.name/);
    expect(alarm).toMatch(/statistic\s*=\s*"Sum"/);
    expect(int(alarm, "period")).toBe(300);
    expect(int(alarm, "evaluation_periods")).toBe(9);
    expect(int(alarm, "datapoints_to_alarm")).toBe(int(alarm, "evaluation_periods"));
    expect(int(alarm, "threshold")).toBe(1);
    expect(alarm).toMatch(/comparison_operator\s*=\s*"LessThanThreshold"/);
    // A stopped host, a stopped daemon and a broken log path all leave the log group silent.
    expect(alarm).toMatch(/treat_missing_data\s*=\s*"breaching"/);
    expect(alarm).toMatch(/alarm_actions\s*=\s*\[var\.alerts_topic_arn\]/);
    expect(alarm).not.toMatch(/ok_actions|insufficient_data_actions|actions_enabled/);
    expect(code("envs/prod/main.tf")).toMatch(/alerts_topic_arn\s*=\s*module\.observability\.alerts_topic_arn/);
  });

  it("exists only while the train is the merge path", () => {
    expect(alarm).toMatch(/count\s*=\s*var\.mode == "live" \? 1 : 0/);
    expect(filter).not.toMatch(/\bcount\s*=/);
  });

  it("waits longer than the train stands still on purpose", () => {
    // The train yields to an entry of GitHub's merge queue for one window (train.ts, queueYieldMs). Two yields in a
    // row must not alarm.
    const train = read(join(INFRA, "train/src/train.ts"));
    const yieldMinutes = Number(/const yieldMs = cfg\.queueYieldMs \?\? (\d+) \* 60_000;/.exec(train)?.[1]);
    expect(yieldMinutes).toBeGreaterThan(0);
    expect(windowMinutes).toBe(45);
    expect(windowMinutes).toBeGreaterThan(2 * yieldMinutes);
  });
});
