# DynamoDB and S3 resources. Fill in every ____[n]____ blank.

resource "aws_dynamodb_table" "complaints" {
  name         = "lks-serverles-complaints"
  billing_mode = ____[8]____                # on-demand billing
  hash_key     = ____[9]____                # partition key, see Components: DynamoDB

  attribute {
    name = "complaint_id"
    type = "S"
  }

  attribute {
    name = "status"
    type = "S"
  }

  global_secondary_index {
    name            = "status-index"
    hash_key        = ____[10]____          # the GSI is indexed by status
    projection_type = "ALL"
  }
}

resource "aws_s3_bucket" "reports" {
  bucket = ____[11]____                     # lks-serverles-reports-<participant_number>
}

resource "aws_s3_bucket_server_side_encryption_configuration" "reports" {
  bucket = aws_s3_bucket.reports.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = ____[12]____          # SSE-S3 encryption
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "reports" {
  bucket = aws_s3_bucket.reports.id

  rule {
    id     = "expire-old-reports"
    status = "Enabled"

    filter {}

    expiration {
      days = ____[13]____                   # keep reports for 30 days
    }
  }
}
