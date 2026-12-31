# The review panel has stopped while work waits for it. Swarm-efficiency audit of 2026-12-28, actions T08-A5 and
# T01-A8 (its alarm part only).
#
# The API invokes this function from a dispatch sweep, one job at a time, only for jobs in state `queued`, and only
# while automatic review is on and the day and month caps leave room for one item (rust-api/src/autoreview.rs). Zero
# invocations alone is therefore often right. From 12-11 to 12-28 the function had five runs of 6 or more hours
# without one: 12-11 (11 h), 12-12 (10 h), 12-20..21 (13 h), 12-21..27 (144 h: the month cap set below spend to date)
# and 12-27 18:00..23:59Z (6 h). The audit log has a cap refusal only in the 144-hour run, so the others were most
# likely an empty queue (on 12-27 after 1,523 designations in the two hours before). An alarm on invocations alone
# would have mailed for nearly all of them, and only one was a fault.
#
# So the reconciler publishes `Shrincs/Flow` `AutoReviewWaiting` every 15 minutes from /api/v1/status/live: 1 when
# review is on, no cap is active and at least one job is queued (infra/lambdas/reconciler/flow-metrics.ts). An hour
# counts when every sample in it says 1 (Minimum) and the function had no invocation in it (no Invocations datapoint
# is zero, `FILL`). Six such hours in a row alarm. What it does in the other cases:
#   - nothing queued, review switched off, or a day or month cap reached: AutoReviewWaiting is 0, no alarm. A cap is
#     `auto-review-budget-exhausted` (main.tf), which alarms on the first refusal once the API host's markers reach
#     CloudWatch; this alarm does not repeat it.
#   - the API or the reconciler down: no AutoReviewWaiting sample, the hour does not count, no alarm here. The
#     content-sync import-age alarm (modules/observability/content-sync-age.tf) fires for both.
#   - work queued for six hours, nothing capped and no invocation: dispatch is broken (the sweep has stopped, or the
#     invoke grant or AUTO_REVIEW_FUNCTION_NAME is wrong). That is this alarm.

resource "aws_cloudwatch_metric_alarm" "idle" {
  alarm_name          = "${local.fn_name}-idle"
  alarm_description   = "Automatic review has had queued jobs, no active cap and no invocation of ${local.fn_name} for 6 hours in a row (ADR 0035). Read the auto-review block of /api/v1/status/live (queued, dispatched, oldest_queued_age_minutes) and the API log for auto-review dispatch errors; check AUTO_REVIEW_FUNCTION_NAME in /etc/shrincs/api.env and the auto-reviewer-invoke grant."
  evaluation_periods  = 6
  datapoints_to_alarm = 6
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [var.alerts_topic_arn]

  metric_query {
    id          = "idle"
    expression  = "IF(waiting >= 1 AND FILL(invocations, 0) == 0, 1, 0)"
    label       = "Hours with queued work and no invocation"
    return_data = true
  }

  metric_query {
    id = "waiting"
    metric {
      namespace   = "Shrincs/Flow"
      metric_name = "AutoReviewWaiting"
      period      = 3600
      stat        = "Minimum"
    }
  }

  metric_query {
    id = "invocations"
    metric {
      namespace   = "AWS/Lambda"
      metric_name = "Invocations"
      dimensions  = { FunctionName = aws_lambda_function.auto_reviewer.function_name }
      period      = 3600
      stat        = "Sum"
    }
  }
}
