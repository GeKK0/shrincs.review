# Content sync has stopped importing main. Swarm-efficiency audit of 2026-12-28, action T08-A5.
#
# The API's own `content-sync-failed` alarm reads markers that the API host never ships (its log group has held 0 bytes
# since 12-10), and it cannot see a sync that stops trying. This alarm needs nothing from the host: every 15 minutes
# the reconciler Lambda reads the public audit log and publishes `Shrincs/Flow` `ContentSyncImportAgeSeconds`, the
# seconds since the newest `content.sync` row with state `imported` (infra/lambdas/reconciler/flow-metrics.ts). Only
# imports count: `content_sync.age_seconds` on /status/live is the age of the last attempt and stayed under ten minutes
# through the 30-hour outage of 12-26..28. When the API cannot be read the reconciler counts from the last import it
# saw, so the age keeps growing and an unreachable API alarms too.
#
# Missing data is breaching: no datapoint means the reconciler is not running or has never seen an import. The alarm
# therefore goes to ALARM once if it is created before the reconciler code that publishes the metric is deployed.
#
# Two 15-minute windows in a row, each holding one run, so one late or missed run cannot alarm alone. In practice the
# alarm fires 45 to 60 minutes after the last import. Replayed on the audit log of 12-26 07:19Z to 12-28 18:40Z (144
# imports, half of the gaps under 9.2 minutes, 95% under 18.8): it changes to ALARM 3 or 4 times, depending on when in
# the quarter hour the runs fall, all in real stalls: 12-26 between 18:45 and 19:00 (the 30-hour outage; the last
# import was at 18:02) and the import gaps of 100, 89 and 54 minutes on 12-28. Never before the outage. Main moves
# all day: no gap between two commits on main reached 25 minutes in the 14 days to 12-28 15:28Z, so a quiet main is
# not expected to trip it. A merge train that stops pushing for 45 minutes trips it too, because then there is nothing
# to import; the train's own alarm says why.

resource "aws_cloudwatch_metric_alarm" "content_sync_import_age" {
  alarm_name          = "${var.name_prefix}-content-sync-import-age"
  alarm_description   = "The Task API has not imported main for over 30 minutes, in two reconciler runs in a row (Shrincs/Flow ContentSyncImportAgeSeconds), or the reconciler has published nothing for 30 minutes. Check /api/v1/audit?op=content.sync for failed rows and their reason, then the reconciler log (reconciler.flow)."
  namespace           = "Shrincs/Flow"
  metric_name         = "ContentSyncImportAgeSeconds"
  statistic           = "Minimum"
  period              = 900
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 1800
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "breaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}
