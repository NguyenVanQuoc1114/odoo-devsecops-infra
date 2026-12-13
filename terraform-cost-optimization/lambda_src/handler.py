import os
import boto3

ec2 = boto3.client("ec2")

SCHEDULE_TAG_KEY = os.environ.get("SCHEDULE_TAG_KEY", "Schedule")
SCHEDULE_TAG_VALUE = os.environ.get("SCHEDULE_TAG_VALUE", "daily-08-00")


def lambda_handler(event, context):
    action = (event or {}).get("action", "").lower()
    if action not in ("start", "stop"):
        raise ValueError(f"Unsupported action: '{action}'. Expected 'start' or 'stop'.")

    target_state = "stopped" if action == "start" else "running"

    paginator = ec2.get_paginator("describe_instances")
    filters = [
        {"Name": f"tag:{SCHEDULE_TAG_KEY}", "Values": [SCHEDULE_TAG_VALUE]},
        {"Name": "instance-state-name", "Values": [target_state]},
    ]

    instance_ids = []
    for page in paginator.paginate(Filters=filters):
        for reservation in page.get("Reservations", []):
            for instance in reservation.get("Instances", []):
                instance_ids.append(instance["InstanceId"])

    if not instance_ids:
        return {"action": action, "affected_instances": [], "message": "No matching instances."}

    if action == "start":
        ec2.start_instances(InstanceIds=instance_ids)
    else:
        ec2.stop_instances(InstanceIds=instance_ids)

    return {
        "action": action,
        "affected_instances": instance_ids,
        "count": len(instance_ids),
    }
