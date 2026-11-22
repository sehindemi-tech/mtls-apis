import http.client
import json
import os
import ssl
import tempfile

import boto3

MESSAGE = json.dumps({"message": "probe"})


def load_credentials():
    secret = boto3.client("secretsmanager").get_secret_value(SecretId=os.environ["CREDENTIALS_SECRET_ARN"])
    return json.loads(secret["SecretString"])


def tls_context(credentials, with_client_certificate):
    context = ssl.create_default_context(cadata=credentials["ca_certificate_pem"])
    if with_client_certificate:
        with tempfile.TemporaryDirectory() as directory:
            cert_path = os.path.join(directory, "client.pem")
            key_path = os.path.join(directory, "client.key")
            with open(cert_path, "w") as cert_file:
                cert_file.write(credentials["certificate_pem"])
            with open(key_path, "w") as key_file:
                key_file.write(credentials["private_key_pem"])
            context.load_cert_chain(cert_path, key_path)
    return context


def send(context, method, path, body=None):
    connection = http.client.HTTPSConnection(os.environ["API_HOST"], 443, context=context, timeout=5)
    try:
        connection.request(method, path, body=body, headers={"Content-Type": "application/json"})
        response = connection.getresponse()
        return response.status, response.read()
    finally:
        connection.close()


def check(name, context, expected, method, path, body=None):
    try:
        status, payload = send(context, method, path, body)
    except OSError as error:
        return {"name": name, "expected": expected, "actual": repr(error), "passed": False}

    passed = status == expected
    if passed and status == 200:
        passed = {"message", "timestamp", "request_id"} <= json.loads(payload).keys()
    return {"name": name, "expected": expected, "actual": status, "passed": passed}


def check_rejected(name, context):
    try:
        status, _ = send(context, "POST", "/message", MESSAGE)
    except ssl.SSLCertVerificationError as error:
        return {"name": name, "expected": "rejected", "actual": repr(error), "passed": False}
    except (ssl.SSLError, ConnectionResetError, BrokenPipeError) as error:
        return {"name": name, "expected": "rejected", "actual": type(error).__name__, "passed": True}
    except OSError as error:
        return {"name": name, "expected": "rejected", "actual": repr(error), "passed": False}
    return {"name": name, "expected": "rejected", "actual": status, "passed": False}


def lambda_handler(event, context):
    event = event or {}
    credentials = load_credentials()
    with_cert = tls_context(credentials, True)

    if event.get("mode") == "traffic":
        count = max(1, min(int(event.get("requests", 10)), 50))
        cases = [check("traffic", with_cert, 200, "POST", "/message", MESSAGE) for _ in range(count)]
    else:
        cases = [
            check("valid_request", with_cert, 200, "POST", "/message", MESSAGE),
            check("missing_message", with_cert, 422, "POST", "/message", "{}"),
            check("malformed_json", with_cert, 400, "POST", "/message", "{not json"),
            check("wrong_method", with_cert, 405, "GET", "/message"),
            check("unknown_path", with_cert, 404, "GET", "/nope"),
            check_rejected("no_client_certificate", tls_context(credentials, False)),
        ]

    return {"passed": all(case["passed"] for case in cases), "cases": cases}
