# CloudWatch alarm on process Lambda errors. Fill in every ____[n]____ blank.

resource "aws_cloudwatch_metric_alarm" "process_errors" {
  alarm_name          = "lks-serverles-process-errors"
  alarm_description   = "Process Lambda reported errors"
  namespace           = ____[36]____          # CloudWatch namespace for Lambda metrics
  metric_name         = ____[37]____          # the metric that counts failed invocations
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = ____[38]____          # alarm when the value is 1 or more
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.process.function_name
  }

  alarm_actions = [____[39]____]              # send the alarm to the notifications topic
}
