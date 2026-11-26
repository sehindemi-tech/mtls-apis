import json
import sys
from pathlib import Path
from types import SimpleNamespace

import pytest

FUNCTIONS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(FUNCTIONS / "api"))
sys.path.insert(0, str(FUNCTIONS / "pre_traffic"))

clients = {}
sys.modules["boto3"] = SimpleNamespace(client=lambda service: clients[service])

CLIENT_SUBJECT = "CN=example-client,O=Example Org"


class FakeSecrets:
    def __init__(self):
        self.secret = {"allowed_client_subjects": [CLIENT_SUBJECT]}
        self.error = None
        self.calls = 0

    def get_secret_value(self, SecretId):
        self.calls += 1
        if self.error:
            raise self.error
        return {"SecretString": json.dumps(self.secret)}


@pytest.fixture(autouse=True)
def aws(monkeypatch):
    monkeypatch.setenv("CONFIG_SECRET_ARN", "arn:aws:secretsmanager:eu-west-2:123456789012:secret:config")
    monkeypatch.setattr("handler.cache", {"subjects": set(), "expires": 0.0})
    clients.clear()
    clients["secretsmanager"] = FakeSecrets()
    return clients


@pytest.fixture
def context():
    return SimpleNamespace(aws_request_id="req-123")
