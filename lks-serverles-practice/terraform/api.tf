# API Gateway REST API, routes, deployment, and stage. Fill in every ____[n]____ blank.

resource "aws_api_gateway_rest_api" "api" {
  name = "lks-serverles-api"

  endpoint_configuration {
    types = [____[30]____]                    # the endpoint type, see Components: API Gateway
  }
}

resource "aws_api_gateway_resource" "complaints" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = ____[31]____                  # the path segment for /complaints
}

resource "aws_api_gateway_resource" "complaint_id" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_resource.complaints.id
  path_part   = "{id}"
}

resource "aws_api_gateway_method" "post_complaints" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.complaints.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "post_complaints" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.complaints.id
  http_method             = aws_api_gateway_method.post_complaints.http_method
  integration_http_method = ____[32]____      # Lambda is always invoked with POST
  type                    = ____[33]____      # Lambda proxy integration
  uri                     = aws_lambda_function.submit.invoke_arn
}

resource "aws_api_gateway_method" "get_complaint" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.complaint_id.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "get_complaint" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.complaint_id.id
  http_method             = aws_api_gateway_method.get_complaint.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.get.invoke_arn
}

resource "aws_api_gateway_deployment" "api" {
  rest_api_id = aws_api_gateway_rest_api.api.id

  triggers = {
    redeploy = sha1(jsonencode([
      aws_api_gateway_integration.post_complaints,
      aws_api_gateway_integration.get_complaint,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "production" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  deployment_id = aws_api_gateway_deployment.api.id
  stage_name    = ____[34]____                # the live stage name
}

resource "aws_lambda_permission" "api_submit" {
  statement_id  = "AllowAPISubmit"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.submit.function_name
  principal     = ____[35]____                # the service that calls the function
  source_arn    = "${aws_api_gateway_rest_api.api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_get" {
  statement_id  = "AllowAPIGet"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.api.execution_arn}/*/*"
}
