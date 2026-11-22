import base64
import json
import logging

import pytest
from conftest import CLIENT_SUBJECT

import handler


def event(body='{"message": "hello"}', subject=CLIENT_SUBJECT, method="POST", path="/message", encoded=False):
    headers = {"Content-Type": "application/json"}
    if subject is not None:
        headers["X-Amzn-Mtls-Clientcert-Subject"] = subject
    return {"httpMethod": method, "path": path, "headers": headers, "body": body, "isBase64Encoded": encoded}


def call(request, context):
    response = handler.lambda_handler(request, context)
    return response["statusCode"], json.loads(response["body"])


def test_message_is_echoed_with_timestamp_and_request_id(context):
    status, body = call(event(), context)
    assert status == 200
    assert body["message"] == "hello"
    assert body["request_id"] == "req-123"
    assert body["timestamp"].endswith("Z")


def test_response_has_the_shape_the_alb_expects(context):
    response = handler.lambda_handler(event(), context)
    assert response["statusDescription"] == "200 OK"
    assert response["isBase64Encoded"] is False
    assert response["headers"] == {"Content-Type": "application/json"}


def test_base64_body_is_decoded(context):
    body = base64.b64encode(b'{"message": "hello"}').decode()
    assert call(event(body=body, encoded=True), context)[0] == 200


@pytest.mark.parametrize(("method", "path", "expected"), [("POST", "/nope", 404), ("GET", "/message", 405)])
def test_routing_needs_no_secret(context, aws, method, path, expected):
    assert call(event(method=method, path=path), context)[0] == expected
    assert aws["secretsmanager"].calls == 0


@pytest.mark.parametrize(
    "subject",
    [None, "CN=other-client,O=Example Org", "cn=example-client,o=example org", CLIENT_SUBJECT + " "],
)
def test_client_not_on_the_allowlist_is_forbidden(context, subject):
    assert call(event(subject=subject), context)[0] == 403


def test_forbidden_client_body_is_not_read(context):
    assert call(event(body="{not json", subject="CN=other-client"), context)[0] == 403


def test_allowlist_held_as_a_string_matches_nothing(context, aws):
    aws["secretsmanager"].secret = {"allowed_client_subjects": CLIENT_SUBJECT}
    assert call(event(), context)[0] == 403


@pytest.mark.parametrize("body", ["{not json", "", "[" * 20000])
def test_invalid_json_is_400(context, body):
    assert call(event(body=body), context)[0] == 400


def test_invalid_base64_is_400(context):
    assert call(event(body="not base64", encoded=True), context)[0] == 400


@pytest.mark.parametrize(
    "body",
    [
        "{}",
        '{"message": null}',
        '{"message": 5}',
        '{"message": ""}',
        '{"message": "   "}',
        '["hello"]',
        json.dumps({"message": "x" * 1025}),
    ],
)
def test_invalid_message_is_422(context, body):
    assert call(event(body=body), context)[0] == 422


def test_message_at_the_length_limit_is_accepted(context):
    assert call(event(body=json.dumps({"message": "x" * 1024})), context)[0] == 200


def test_secret_failure_is_a_generic_500(context, aws):
    aws["secretsmanager"].error = RuntimeError("AccessDenied")
    status, body = call(event(), context)
    assert status == 500
    assert body == {"error": "internal error", "request_id": "req-123"}


def test_allowlist_is_cached_then_reloaded(context, aws):
    call(event(), context)
    call(event(), context)
    assert aws["secretsmanager"].calls == 1
    handler.cache["expires"] = 0.0
    call(event(), context)
    assert aws["secretsmanager"].calls == 2


def test_one_access_record_per_request_without_the_message(context, caplog):
    caplog.set_level(logging.INFO)
    call(event(body='{"message": "private text"}'), context)
    records = [record for record in caplog.records if record.getMessage() == "access"]
    assert len(records) == 1
    assert records[0].status_code == 200
    assert records[0].client_subject == CLIENT_SUBJECT
    assert records[0].request_id == "req-123"
    assert "private text" not in str(vars(records[0]))
