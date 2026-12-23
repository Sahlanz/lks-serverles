import json
import os

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    complaint_id = (event.get("pathParameters") or {}).get("id")
    if not complaint_id:
        return {"statusCode": 400, "body": json.dumps({"error": "id is required"})}

    item = table.get_item(Key={"complaint_id": complaint_id}).get("Item")
    if not item:
        return {"statusCode": 404, "body": json.dumps({"error": "not found"})}

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(item, default=str),
    }
