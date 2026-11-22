import base64
import json
import logging
import os
import time
from datetime import datetime, timezone
from http import HTTPStatus

import boto3

logger = logging.getLogger()

MAX_MESSAGE_LENGTH = 1024
CACHE_SECONDS = 300

cache = {"subjects": set(), "expires": 0.0}


def allowed_subjects():
    if time.time() >= cache["expires"]:
        secret = boto3.client("secretsmanager").get_secret_value(SecretId=os.environ["CONFIG_SECRET_ARN"])
        cache["subjects"] = set(json.loads(secret["SecretString"])["allowed_client_subjects"])
        cache["expires"] = time.time() + CACHE_SECONDS
    return cache["subjects"]


def read_json(event):
    body = event.get("body") or ""
    if event.get("isBase64Encoded"):
        body = base64.b64decode(body)
    return json.loads(body)


def handle(event, subject):
    if event.get("path") != "/message":
        return 404, {"error": "not found"}
    if event.get("httpMethod") != "POST":
        return 405, {"error": "method not allowed"}
    if subject not in allowed_subjects():
        return 403, {"error": "client not allowed"}

    try:
        payload = read_json(event)
    except (ValueError, RecursionError):
        return 400, {"error": "body is not valid JSON"}

    message = payload.get("message") if isinstance(payload, dict) else None
    if not isinstance(message, str) or not message.strip() or len(message) > MAX_MESSAGE_LENGTH:
        return 422, {"error": f"message must be a non-empty string of at most {MAX_MESSAGE_LENGTH} characters"}

    timestamp = datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")
    return 200, {"message": message, "timestamp": timestamp}


def lambda_handler(event, context):
    headers = {name.lower(): value for name, value in (event.get("headers") or {}).items()}
    subject = headers.get("x-amzn-mtls-clientcert-subject")

    try:
        status, body = handle(event, subject)
    except Exception:
        logger.exception("unhandled error")
        status, body = 500, {"error": "internal error"}

    body["request_id"] = context.aws_request_id
    logger.info(
        "access",
        extra={
            "request_id": context.aws_request_id,
            "trace_id": headers.get("x-amzn-trace-id"),
            "http_method": event.get("httpMethod"),
            "http_path": event.get("path"),
            "status_code": status,
            "client_subject": subject,
        },
    )
    return {
        "statusCode": status,
        "statusDescription": f"{status} {HTTPStatus(status).phrase}",
        "isBase64Encoded": False,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
    }
