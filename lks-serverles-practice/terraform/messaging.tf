# SQS, SNS, EventBridge, and event source mappings. Fill in every ____[n]____ blank.

resource "aws_sqs_queue" "dlq" {
  name = "lks-serverles-dlq"
}

resource "aws_sqs_queue" "intake" {
  name                       = "lks-serverles-intake"
  visibility_timeout_seconds = ____[14]____  # see Components: SQS

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = ____[15]____       # failed receives before the DLQ
  })
}

resource "aws_sns_topic" "notifications" {
  name = "lks-serverles-notifications"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.notifications.arn
  protocol  = ____[16]____                   # protocol for email subscriptions
  endpoint  = var.notification_email
}

resource "aws_lambda_event_source_mapping" "intake_to_process" {
  event_source_arn = aws_sqs_queue.intake.arn
  function_name    = aws_lambda_function.process.arn
  batch_size       = ____[17]____            # messages per invocation, 1 to 10
}

resource "aws_cloudwatch_event_rule" "nightly_report" {
  name                = "lks-serverles-nightly-report"
  schedule_expression = ____[18]____          # 23:59 UTC every day, cron syntax
}

resource "aws_cloudwatch_event_target" "nightly_report" {
  rule = aws_cloudwatch_event_rule.nightly_report.name
  arn  = ____[19]____                         # the report Lambda's ARN
}

resource "aws_lambda_permission" "eventbridge_report" {
  statement_id  = "AllowEventBridgeReport"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.report.function_name
  principal     = ____[20]____                # the service that invokes the function
  source_arn    = aws_cloudwatch_event_rule.nightly_report.arn
}
