import json
import os
from datetime import datetime, timezone

import boto3

dynamodb = boto3.resource("dynamodb")
sns = boto3.client("sns")
table = dynamodb.Table(os.environ["TABLE_NAME"])


def handler(event, context):
    for record in event["Records"]:
        message = json.loads(record["body"])
        complaint_id = message["complaint_id"]

        table.put_item(
            Item={
                "complaint_id": complaint_id,
                "name": message["name"],
                "description": message["description"],
                "status": "received",
                "created_at": datetime.now(timezone.utc).isoformat(),
            }
        )

        sns.publish(
            TopicArn=os.environ["TOPIC_ARN"],
            Subject="Complaint received",
            Message=f"Complaint {complaint_id} was received from {message['name']}.",
        )

    return {"processed": len(event["Records"])}
