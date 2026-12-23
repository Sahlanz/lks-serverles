# Outputs. Fill in every ____[n]____ blank.

output "api_url" {
  value = ____[40]____                        # invoke URL of the production stage
}

output "intake_queue_url" {
  value = ____[41]____                        # URL of the intake queue
}

output "complaints_table" {
  value = aws_dynamodb_table.complaints.name
}

output "reports_bucket" {
  value = ____[42]____                        # ID of the reports bucket
}
