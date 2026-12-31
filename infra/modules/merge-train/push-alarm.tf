# The merge train has stopped pushing. Swarm-efficiency audit of 2026-12-28, action T05-A4.
#
# What the daemon logs (infra/train/src/host.ts). Every cycle that completes writes one `train.cycle` line, and
# `pushed` is the number of pull requests in its push. `pushed` is 0 when nothing is eligible (`candidates` 0), when
# the train yields to GitHub's merge queue (`held`; at most 15 minutes for one queue entry since #212339) and when
# no pull request of the batch passes. A cycle that fails writes `train.cycle-failed` and no `train.cycle` line. The
# daemon ships its own log, so a stopped host or a broken log path leaves the group silent.
#
# The metric is the number of pull requests pushed. No push for 45 minutes alarms whatever the cause: host or daemon
# down, log path broken, cycles that keep failing, a hold that does not end, or nothing reaching the train because
# the gate or record-pr has stopped posting. It also alarms once in a real lull of 45 minutes: at 10,000 merged pull
# requests a day the 48 hours below had none.
#
# Measured on the 48 hours to 2026-12-28 18:40Z: 161 pushes; half of the gaps between two pushes were under 15
# minutes and 90% under 29. Five gaps passed 50 minutes: 141 and 85 (yielding to GitHub's queue, before #212339),
# then 119, 73 and 51 (8, 13 and 8 failed cycles in a row: git fetch killed at its 180 s limit, git push failed,
# HTTP 502). Two more were 45.1 and 45.4 minutes (6 and 4 failed cycles). Nothing was eligible in 2 of 297 completed
# cycles. CloudWatch evaluates the alarm once a minute, on five-minute windows that end at that minute. Nine such
# windows in a row without a push fire on the five long gaps. On the two gaps of just over 45 minutes they fire for
# a minute or two only if the datapoint of the next push has not reached CloudWatch when the alarm is evaluated. A
# rule that tolerates one window with a push (11 of the last 12) fired 9 times.
#
# `default_value` 0 gives the metric a datapoint in every minute in which the daemon logs anything. At today's volume
# that is every minute: the daemon writes a `train.events` line for each poll of its queue that returns wake-ups
# (about 26 a minute on 2026-12-28; an empty poll logs nothing), and in those 48 hours no five-minute period was
# without log events (the longest silence was 4 minutes). So a train that runs without pushing is judged on real
# datapoints, 45 minutes after its last push. If the wake-ups stop too, the daemon still writes a line when a cycle
# ends or fails; a window without any line then counts as no push, and the alarm can come a few minutes later.
# Missing data is breaching: a silent log group is the stopped-host case, not a healthy one. For the same reason the
# alarm goes to ALARM once when it is created, before the filter has seen a push, and returns to OK with the first
# push. A log group that falls silent alarms later than 45 minutes: CloudWatch first reads the older datapoints in
# its evaluation range, and AWS does not publish how far back that range goes (its own example reads two periods more
# than it evaluates, which would be 55 minutes here).

resource "aws_cloudwatch_log_metric_filter" "pushed_prs" {
  name           = "${var.name_prefix}-merge-train-pushed-prs"
  log_group_name = aws_cloudwatch_log_group.train.name
  pattern        = "{ ($.msg = \"train.cycle\") && ($.pushed > 0) }"
  metric_transformation {
    name          = "PushedPrs"
    namespace     = "Shrincs/MergeTrain"
    value         = "$.pushed"
    default_value = "0"
  }
}

# Only while the train is the merge path: in dry-run it pushes nothing and GitHub's queue merges the records.
resource "aws_cloudwatch_metric_alarm" "no_push" {
  count               = var.mode == "live" ? 1 : 0
  alarm_name          = "${var.name_prefix}-merge-train-no-push"
  alarm_description   = "The merge train (ADR 5098) has pushed no pull request for 45 minutes (9 five-minute windows in a row; a silent log counts as no push, somewhat later). Read data/api/merge-train/status.json on the site and the newest train.cycle-failed lines in the train log group, then docs/runbooks/merge-train.md. If eligible is 0 there, nothing is reaching the train: check the gate and record-pr."
  namespace           = aws_cloudwatch_log_metric_filter.pushed_prs.metric_transformation[0].namespace
  metric_name         = aws_cloudwatch_log_metric_filter.pushed_prs.metric_transformation[0].name
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 9
  datapoints_to_alarm = 9
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "breaching"
  alarm_actions       = [var.alerts_topic_arn]
}
