import json
import os
import uuid

import boto3

sqs = boto3.client("sqs")


def _response(status, payload):
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(payload),
    }


def handler(event, context):
    try:
        body = json.loads(event.get("body") or "{}")
    except json.JSONDecodeError:
        return _response(400, {"error": "Body must be valid JSON"})

    if not body.get("name") or not body.get("description"):
        return _response(400, {"error": "name and description are required"})

    complaint_id = str(uuid.uuid4())
    sqs.send_message(
        QueueUrl=os.environ["QUEUE_URL"],
        MessageBody=json.dumps({"complaint_id": complaint_id, **body}),
    )
    return _response(202, {"complaint_id": complaint_id, "status": "queued"})
