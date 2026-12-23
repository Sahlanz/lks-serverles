# lks-serverles: Complaint Intake System

A serverless system where citizens submit complaints through an API. Complaints are queued, processed, stored, and reported on automatically.

## Architecture

```
POST /complaints -> API Gateway -> submit Lambda -> SQS (intake) -> process Lambda -> DynamoDB + SNS email
                                                        |
                                                   DLQ after 3 failures

GET /complaints/{id} -> API Gateway -> get Lambda -> DynamoDB

EventBridge (nightly 23:59 UTC) -> report Lambda -> S3 (reports/YYYY-MM-DD.csv)
Lambda errors (process) -> CloudWatch alarm -> SNS email
```

## Resources

| Resource | Name |
|---|---|
| Region | us-east-1 |
| SQS queue | lks-serverles-intake |
| SQS DLQ | lks-serverles-dlq |
| DynamoDB table | lks-serverles-complaints (PK: complaint_id, GSI: status-index) |
| S3 reports bucket | lks-serverles-reports-<participant_number> |
| SNS topic | lks-serverles-notifications |
| API | lks-serverles-api, stage production |
| Lambda functions | lks-serverles-submit-fn, -process-fn, -get-fn, -report-fn |
| EventBridge rule | lks-serverles-nightly-report |
| CloudWatch alarm | lks-serverles-process-errors |

## Requirements

- Terraform >= 1.5.0, AWS provider ~> 5.0, archive provider ~> 2.4
- Lambda runtime Python 3.11, role = LabRole (passed as `lab_role_arn`)
- Do not use S3 Object Lock (blocked in Learner Lab)

## GitHub Secrets

`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, `PARTICIPANT_NUMBER`, `NOTIFICATION_EMAIL`, `LAB_ROLE_ARN`

## Before the first push

1. Create the state bucket `lks-serverles-tfstate-<participant_number>` with versioning enabled.
2. Replace `CHANGE_ME` in `terraform/main.tf` with your participant number.
3. Set the GitHub secrets listed above.

## Test

```bash
curl -X POST "$API_URL/complaints" -H "Content-Type: application/json" \
  -d '{"name":"Budi","description":"Street light broken on Jl. Merdeka"}'

curl "$API_URL/complaints/<complaint_id>"
```

Expected: POST returns 202 with a `complaint_id`. GET returns the record with status `received`, and an email arrives from SNS.
