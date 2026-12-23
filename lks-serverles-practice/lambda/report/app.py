import csv
import io
import os
from datetime import datetime, timezone

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])
s3 = boto3.client("s3")


def handler(event, context):
    # Scan is fine for a practice-sized table. Use pagination for large data.
    items = table.scan(
        ProjectionExpression="complaint_id, #s",
        ExpressionAttributeNames={"#s": "status"},
    )["Items"]

    counts = {}
    for item in items:
        counts[item["status"]] = counts.get(item["status"], 0) + 1

    buffer = io.StringIO()
    writer = csv.writer(buffer)
    writer.writerow(["status", "count"])
    for status, count in sorted(counts.items()):
        writer.writerow([status, count])

    key = f"reports/{datetime.now(timezone.utc):%Y-%m-%d}.csv"
    s3.put_object(Bucket=os.environ["BUCKET"], Key=key, Body=buffer.getvalue().encode("utf-8"))

    return {"report": key, "total": len(items)}
