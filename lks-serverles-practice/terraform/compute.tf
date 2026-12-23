# Lambda functions and their zip packages. Fill in every ____[n]____ blank.

data "archive_file" "submit" {
  type        = "zip"
  source_dir  = ____[21]____                  # folder of the submit function, relative to this file
  output_path = "${path.module}/build/submit.zip"
}

data "archive_file" "process" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda/process"
  output_path = "${path.module}/build/process.zip"
}

data "archive_file" "get" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda/get"
  output_path = "${path.module}/build/get.zip"
}

data "archive_file" "report" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda/report"
  output_path = "${path.module}/build/report.zip"
}

resource "aws_lambda_function" "submit" {
  function_name    = "lks-serverles-submit-fn"
  role             = ____[22]____             # the role passed in as a variable
  handler          = "app.handler"
  runtime          = ____[23]____             # Python 3.11
  timeout          = 10
  filename         = data.archive_file.submit.output_path
  source_code_hash = data.archive_file.submit.output_base64sha256

  environment {
    variables = {
      QUEUE_URL = ____[24]____                # URL of the intake queue
    }
  }
}

resource "aws_lambda_function" "process" {
  function_name    = "lks-serverles-process-fn"
  role             = var.lab_role_arn
  handler          = "app.handler"
  runtime          = "python3.11"
  timeout          = 30
  filename         = data.archive_file.process.output_path
  source_code_hash = ____[25]____             # hash of the process zip

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.complaints.name
      TOPIC_ARN  = ____[26]____               # ARN of the notifications topic
    }
  }
}

resource "aws_lambda_function" "get" {
  function_name    = "lks-serverles-get-fn"
  role             = var.lab_role_arn
  handler          = ____[27]____             # file.function, see lambda/get
  runtime          = "python3.11"
  timeout          = 10
  filename         = data.archive_file.get.output_path
  source_code_hash = data.archive_file.get.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.complaints.name
    }
  }
}

resource "aws_lambda_function" "report" {
  function_name    = "lks-serverles-report-fn"
  role             = var.lab_role_arn
  handler          = "app.handler"
  runtime          = "python3.11"
  timeout          = ____[29]____             # report scans the table, allow up to 60 seconds
  filename         = data.archive_file.report.output_path
  source_code_hash = data.archive_file.report.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.complaints.name
      BUCKET     = ____[28]____               # the reports bucket
    }
  }
}
