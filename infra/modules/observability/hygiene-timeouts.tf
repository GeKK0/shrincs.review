# Gate (hygiene) runs that end at the Lambda timeout. Swarm-efficiency audit of 2026-12-28, action T05-A4.
#
# Hygiene is invoked asynchronously with no retries. A run that reaches the timeout posts no shrincs-gate and its
# event is gone, so the pull request waits for the merge-queue backstop (6 h 10 min on 2026-12-28). Lambda has no
# timeout metric: a timeout is one more `Errors`. The platform's REPORT line of such a run ends with
# "Status: timeout". Counted in the log: 238 on 2026-12-26, 80 on 12-27, 224 on 12-28 by 18:50Z, and every matching
# line was a REPORT line.
#
# The window. CloudWatch evaluates the alarm once a minute, on 15-minute windows that end at that minute: the windows
# slide, so a burst is counted whole whatever minute it starts in. Instances that start together time out together,
# so timeouts come in bursts. From 2026-12-26 00:00Z to 12-28 18:45Z (542 timeouts) the most in any 15 minutes was 20
# and in any 60 minutes 32. One window of 10 or more, which is what the audit asked for, would have gone to ALARM 17
# times in those three days. Two windows in a row did so twice (12-28 02:49Z and 06:50Z, 4 minutes in ALARM in all).
# A gate that can no longer finish its loads times out on every slot (50 since 2026-12-27) once per timeout: that
# alarms 26 minutes after the stall starts at a timeout of 600 s, and 31 minutes at 900 s.
#
# `default_value` 0 gives the metric a datapoint in every minute in which the gate logs anything, so the alarm reads
# the last two windows and never reaches back for older ones. Missing data is not breaching: a gate that logs
# nothing is not running and has no timeouts, and the webhook and Lambda alarms in main.tf cover that case.

resource "aws_cloudwatch_log_metric_filter" "hygiene_timeouts" {
  count          = var.hygiene_function_name == null || var.hygiene_function_name == "" ? 0 : 1
  name           = "${var.name_prefix}-hygiene-timeouts"
  log_group_name = "/aws/lambda/${var.hygiene_function_name}"
  pattern        = "\"Status: timeout\"" # the end of the REPORT line of a run that reached the Lambda timeout
  metric_transformation {
    name          = "HygieneTimeouts"
    namespace     = "Shrincs/Hygiene"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "hygiene_timeouts" {
  count               = var.hygiene_function_name == null || var.hygiene_function_name == "" ? 0 : 1
  alarm_name          = "${var.name_prefix}-hygiene-timeouts"
  alarm_description   = "hygiene (the gate): 10 or more runs ended at the Lambda timeout in each of the last two 15-minute windows. Each of those runs posted no gate, and its pull request waits for the merge-queue backstop. Read the REPORT lines with Status: timeout in the function log: Max Memory Used at the limit means memory, below it means the load did not finish in time."
  namespace           = aws_cloudwatch_log_metric_filter.hygiene_timeouts[0].metric_transformation[0].namespace
  metric_name         = aws_cloudwatch_log_metric_filter.hygiene_timeouts[0].metric_transformation[0].name
  statistic           = "Sum"
  period              = 900
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 10
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}
