// Two flow alarms that need nothing from the API host (swarm-efficiency audit of 2026-12-28, action T08-A5; the alarm
// part of T01-A8): content sync that has stopped importing main, and an automatic-review panel that has stopped while
// work waits for it. Both read metrics the reconciler Lambda publishes (infra/lambdas/reconciler/flow-metrics.ts), so
// the names, the schedule and the windows are pinned together: a renamed metric or a slower schedule would leave an
// alarm that never fires, or one that fires on every quiet run.
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { FLOW_NAMESPACE, FLOW_STATE_KEY, IMPORT_AGE_METRIC, REVIEW_WAITING_METRIC } from "../../lambdas/reconciler/flow-metrics.ts";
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
const str = (body: string, key: string): string => {
  const m = new RegExp(`\\b${key}\\s*=\\s*"((?:[^"\\\\]|\\\\.)*)"`).exec(body);
  if (!m) throw new Error(`no string ${key}`);
  return m[1] ?? "";
};
const BROKER = "modules/github-app-broker/main.tf";

describe("the reconciler publishes the flow metrics", () => {
  it("runs every 15 minutes, which the 900 s windows of the import-age alarm assume", () => {
    expect(read(join(INFRA, "modules/github-app-broker/variables.tf"))).toMatch(/variable "reconciler_schedule" \{[^}]*default\s*=\s*"rate\(15 minutes\)"/);
    expect(code("envs/prod/main.tf")).not.toMatch(/reconciler_schedule/);
  });

  it("needs no new permission: the EMF line goes to its own log group and the cursor sits under reconciler/", () => {
    const role = block(BROKER, "aws_iam_role_policy", "reconciler");
    expect(FLOW_STATE_KEY.startsWith("reconciler/")).toBe(true);
    expect(role).toMatch(/Action = \["s3:GetObject", "s3:PutObject"\], Resource = "\$\{aws_s3_bucket\.audit\.arn\}\/reconciler\/\*"/);
    expect(role).toMatch(/"logs:PutLogEvents"\], Resource = "\$\{aws_cloudwatch_log_group\.fn\["reconciler"\]\.arn\}:\*"/);
    expect(role).not.toMatch(/cloudwatch:PutMetricData/);
    // The EMF line is one console.log under Lambda's text log format, as the reaper's (ADR 5037). Check a new log format
    // against EMF extraction before changing it.
    expect(code(BROKER), "a log format change must keep the reconciler's EMF line extractable").not.toMatch(/logging_config/);
  });
});

describe("content-sync import age", () => {
  const OBS = "modules/observability/content-sync-age.tf";
  const alarm = block(OBS, "aws_cloudwatch_metric_alarm", "content_sync_import_age");

  it("reads the metric the reconciler publishes", () => {
    expect(str(alarm, "namespace")).toBe(FLOW_NAMESPACE);
    expect(str(alarm, "metric_name")).toBe(IMPORT_AGE_METRIC);
    expect(alarm).not.toMatch(/dimensions/);
    expect(str(alarm, "alarm_name")).toBe("${var.name_prefix}-content-sync-import-age");
  });

  it("alarms when two runs in a row see no import for over 30 minutes; a missing run counts, one alone does not", () => {
    expect(str(alarm, "statistic")).toBe("Minimum");
    expect(int(alarm, "period")).toBe(900);
    expect(int(alarm, "evaluation_periods")).toBe(2);
    expect(int(alarm, "datapoints_to_alarm")).toBe(2);
    expect(int(alarm, "threshold")).toBe(1800);
    expect(str(alarm, "comparison_operator")).toBe("GreaterThanThreshold");
    // Silence is the stopped-reconciler case, not a healthy one.
    expect(str(alarm, "treat_missing_data")).toBe("breaching");
    expect(alarm).toMatch(/alarm_actions\s*=\s*\[aws_sns_topic\.alerts\.arn\]/);
    expect(alarm).not.toMatch(/ok_actions|insufficient_data_actions|actions_enabled/);
  });
});

describe("auto-reviewer idle while work waits", () => {
  const AR = "modules/auto-reviewer/idle-alarm.tf";
  const alarm = block(AR, "aws_cloudwatch_metric_alarm", "idle");
  const query = (id: string): string => {
    const m = new RegExp(`metric_query\\s*\\{\\s*id\\s*=\\s*"${id}"([\\s\\S]*?)\\n  \\}`).exec(alarm);
    if (!m) throw new Error(`no metric_query ${id}`);
    return m[1] ?? "";
  };

  it("counts an hour only when every sample says work is waiting and the function had no invocation", () => {
    const waiting = query("waiting");
    expect(str(waiting, "namespace")).toBe(FLOW_NAMESPACE);
    expect(str(waiting, "metric_name")).toBe(REVIEW_WAITING_METRIC);
    expect(str(waiting, "stat")).toBe("Minimum");
    expect(int(waiting, "period")).toBe(3600);

    const invocations = query("invocations");
    expect(str(invocations, "namespace")).toBe("AWS/Lambda");
    expect(str(invocations, "metric_name")).toBe("Invocations");
    expect(invocations).toMatch(/dimensions\s*=\s*\{ FunctionName = aws_lambda_function\.auto_reviewer\.function_name \}/);
    expect(str(invocations, "stat")).toBe("Sum");
    expect(int(invocations, "period")).toBe(3600);

    // Lambda publishes no Invocations datapoint in an hour without one, so FILL makes that hour a zero.
    const idle = query("idle");
    expect(str(idle, "expression")).toBe("IF(waiting >= 1 AND FILL(invocations, 0) == 0, 1, 0)");
    expect(idle).toMatch(/return_data\s*=\s*true/);
    expect(alarm.match(/return_data\s*=\s*true/g)).toHaveLength(1);
  });

  it("alarms after six such hours in a row, and not when the waiting signal is missing", () => {
    expect(int(alarm, "evaluation_periods")).toBe(6);
    expect(int(alarm, "datapoints_to_alarm")).toBe(6);
    expect(int(alarm, "threshold")).toBe(1);
    expect(str(alarm, "comparison_operator")).toBe("GreaterThanOrEqualToThreshold");
    // No sample means the API or the reconciler is down; the import-age alarm covers both.
    expect(str(alarm, "treat_missing_data")).toBe("notBreaching");
    expect(alarm).toMatch(/alarm_actions\s*=\s*\[var\.alerts_topic_arn\]/);
    expect(alarm).not.toMatch(/ok_actions|insufficient_data_actions|actions_enabled/);
    expect(str(alarm, "alarm_name")).toBe("${local.fn_name}-idle");
  });
});
