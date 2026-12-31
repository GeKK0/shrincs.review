// The alarm that reads silence of the API host's alert path as a fault (modules/observability/api-shipper-heartbeat.tf).
// The six ALERT alarms treat missing data as healthy, so they cannot tell a healthy API from a path that delivers nothing.
import { join } from "node:path";
import { expect, it } from "vitest";
import { INFRA, read, resources, stripComments } from "./hcl.ts";

const tf = stripComments(read(join(INFRA, "modules/observability/api-shipper-heartbeat.tf")));
const shipper = read(join(INFRA, "host/shrincs-alert-shipper.py"));
const constant = (name: string): string => new RegExp(`^${name} = "?([^"\\n]+?)"?$`, "m").exec(shipper)?.[1] ?? "(missing)";

it("counts the heartbeat that the shipper sends, in the log group of the ALERT markers", () => {
  const [filter, ...more] = resources(tf, "aws_cloudwatch_log_metric_filter");
  expect(more).toEqual([]);
  expect(constant("HEARTBEAT")).toBe("HEARTBEAT api-alert-shipper");
  expect(filter!.body).toContain(`pattern        = "\\"${constant("HEARTBEAT")}\\""`);
  expect(filter!.body).toMatch(/log_group_name = var\.api_log_group_name\n/);
  expect(filter!.body).toMatch(/namespace = "Shrincs\/Api"\n/);
  expect(filter!.body).toMatch(/value\s+= "1"\n/);
  // No ALERT filter of the same group counts a heartbeat, and no heartbeat can look like an ALERT line.
  expect(constant("HEARTBEAT")).not.toMatch(/ALERT/);
  const monitoring = read(join(INFRA, "modules/observability/main.tf"));
  expect(monitoring).not.toContain("AlertShipperHeartbeat");
});

it("alarms when no heartbeat arrives: missing data is breaching, a period without one counts as 0", () => {
  const [alarm, ...more] = resources(tf, "aws_cloudwatch_metric_alarm");
  expect(more).toEqual([]);
  const body = alarm!.body;
  expect(body).toMatch(/treat_missing_data\s+= "breaching"\n/);
  expect(body).toMatch(/comparison_operator = "LessThanThreshold"\n/);
  expect(body).toMatch(/threshold\s+= 1\n/);
  expect(body).toMatch(/evaluation_periods\s+= 3\n/);
  expect(body).toMatch(/datapoints_to_alarm = 3\n/);
  expect(body).toMatch(/alarm_actions\s+= \[aws_sns_topic\.alerts\.arn\]\n/);
  expect(body).not.toMatch(/ok_actions|insufficient_data_actions/);
  // The alarm reads the filled series, and the filled series is the metric of the filter above.
  expect(body).toMatch(/id\s+= "heartbeats"\n\s+expression\s+= "FILL\(received, 0\)"\n[^}]*return_data = true/);
  expect(body.match(/return_data/g)).toHaveLength(1);
  expect(body).toMatch(/id = "received"\n\s+metric \{\n\s+namespace\s+= "Shrincs\/Api"\n\s+metric_name = aws_cloudwatch_log_metric_filter\.api_shipper_heartbeat\.metric_transformation\[0\]\.name\n\s+period\s+= 300\n\s+stat\s+= "Sum"/);
  // One period of the alarm is the time between two heartbeats.
  expect(constant("HEARTBEAT_SECONDS")).toBe("300");
});
