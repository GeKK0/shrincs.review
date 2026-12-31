# Heartbeat of the API host's alert shipper (infra/host/shrincs-alert-shipper.py, which comes with the API host release).
#
# The six ALERT marker alarms (local.api_alerts in main.tf, local.alerts in modules/auto-reviewer) treat missing data as
# healthy, and they must: no marker is the normal state. But then a path that delivers nothing looks like a healthy API.
# From 2026-12-10 to 2026-12-28 the log group held 0 bytes, none of those alarms could fire, and a content-sync
# outage of about 30 hours raised none of them.
#
# The shipper sends "HEARTBEAT api-alert-shipper" every five minutes along the path of a marker: journal, shipper,
# instance role, egress proxy, log group, metric filter. This alarm is the one that reads silence as a fault.
#
# - FILL counts a period without a heartbeat as 0 at once. Without it CloudWatch waits until every period it looks
#   back on is empty (five of them for an alarm over three), so it would take about 25 minutes.
# - CloudWatch evaluates the alarm every minute on the 15 minutes that end then, cut into three periods (a sliding
#   window, its default). FILL counts the newest period as 0 while its heartbeat is still on the way, so the alarm
#   needs all three: ALARM comes about 15 minutes after the last heartbeat. One late or lost heartbeat does not raise
#   it, because the next one comes 10 minutes after the last. Two lost in a row can.
# - If the metric has never reported, there may be nothing to fill. That is missing data, and missing data is
#   breaching here. So the alarm is in ALARM from its creation until a release that carries the shipper runs on the host.
#
# It is one alarm, and it stays in ALARM while the path is down (one email). Like every alarm it has no ok_actions
# (tests/policy/alert-noise.test.ts). The installer starts the shipper again at every release, and a start sends a
# heartbeat at once.

resource "aws_cloudwatch_log_metric_filter" "api_shipper_heartbeat" {
  name           = "${var.name_prefix}-api-alert-shipper-heartbeat"
  log_group_name = var.api_log_group_name
  pattern        = "\"HEARTBEAT api-alert-shipper\""
  metric_transformation {
    name      = "AlertShipperHeartbeat"
    namespace = "Shrincs/Api"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "api_shipper_silent" {
  alarm_name          = "${var.name_prefix}-api-alert-shipper-silent"
  alarm_description   = "No heartbeat from shrincs-alert-shipper on the API host for three five-minute periods: the ALERT marker alarms of the host cannot fire. See infra/host/README.md."
  comparison_operator = "LessThanThreshold"
  threshold           = 1
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  treat_missing_data  = "breaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  metric_query {
    id          = "heartbeats"
    expression  = "FILL(received, 0)"
    label       = "Heartbeats per five minutes, 0 when none"
    return_data = true
  }

  metric_query {
    id = "received"
    metric {
      namespace   = "Shrincs/Api"
      metric_name = aws_cloudwatch_log_metric_filter.api_shipper_heartbeat.metric_transformation[0].name
      period      = 300
      stat        = "Sum"
    }
  }
}
