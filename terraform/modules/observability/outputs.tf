# Purpose: the alerts topic, which CloudWatch alarms notify.
output "alerts_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
