import io
import json
from types import SimpleNamespace

import pytest
from conftest import CLIENT_SUBJECT

import handler
import pre_traffic

HOOK_EVENT = {"DeploymentId": "d-123", "LifecycleEventHookExecutionId": "hook-1"}
TARGET = {"lambdaTarget": {"lambdaFunctionInfo": {"functionName": "api", "currentVersion": "6", "targetVersion": "7"}}}


class FakeCodeDeploy:
    def __init__(self, targets):
        self.targets = targets
        self.reported = []

    def list_deployment_targets(self, deploymentId):
        return {"targetIds": ["api"] * len(self.targets)}

    def batch_get_deployment_targets(self, deploymentId, targetIds):
        return {"deploymentTargets": self.targets}

    def put_lifecycle_event_hook_execution_status(self, deploymentId, lifecycleEventHookExecutionId, status):
        self.reported.append((deploymentId, lifecycleEventHookExecutionId, status))


class FakeLambda:
    def __init__(self, change=None, executed_version=None):
        self.change = change
        self.executed_version = executed_version
        self.versions = []

    def invoke(self, FunctionName, Qualifier, Payload):
        self.versions.append(Qualifier)
        request = json.loads(Payload)
        response = handler.lambda_handler(request, SimpleNamespace(aws_request_id="req-1"))
        if self.change:
            response = self.change(request, response)
        payload = io.BytesIO(json.dumps(response).encode())
        return {"ExecutedVersion": self.executed_version or Qualifier, "Payload": payload}


@pytest.fixture
def run(aws, monkeypatch):
    monkeypatch.setenv("SMOKE_TEST_SUBJECT", CLIENT_SUBJECT)

    def _run(lambda_client=None, targets=None):
        aws["codedeploy"] = FakeCodeDeploy([TARGET] if targets is None else targets)
        aws["lambda"] = lambda_client or FakeLambda()
        status = pre_traffic.lambda_handler(HOOK_EVENT, None)
        assert aws["codedeploy"].reported == [("d-123", "hook-1", status)]
        return status, aws["lambda"]

    return _run


def test_good_version_passes_and_only_the_target_version_is_invoked(run):
    status, lambda_client = run()
    assert status == "Succeeded"
    assert lambda_client.versions == ["7"] * 4


def test_answer_from_another_version_fails(run):
    assert run(FakeLambda(executed_version="6"))[0] == "Failed"


def test_version_that_lets_an_unlisted_client_in_fails(run):
    def let_in(request, response):
        if request["headers"]["x-amzn-mtls-clientcert-subject"] == pre_traffic.UNLISTED_SUBJECT:
            return {**response, "statusCode": 200}
        return response

    assert run(FakeLambda(let_in))[0] == "Failed"


def test_version_that_stops_echoing_the_message_fails(run):
    def no_echo(request, response):
        if response["statusCode"] == 200:
            return {**response, "body": json.dumps({"request_id": "req-1"})}
        return response

    assert run(FakeLambda(no_echo))[0] == "Failed"


def test_version_that_crashes_fails(run):
    def crash(request, response):
        return {"errorMessage": "boom", "errorType": "RuntimeError"}

    assert run(FakeLambda(crash))[0] == "Failed"


def test_version_that_cannot_read_its_secret_fails(run, aws):
    aws["secretsmanager"].error = RuntimeError("AccessDenied")
    assert run()[0] == "Failed"


@pytest.mark.parametrize(
    "targets",
    [
        [],
        [TARGET, TARGET],
        [{"instanceTarget": {}}],
        [{"lambdaTarget": {"lambdaFunctionInfo": {"functionName": "api"}}}],
    ],
)
def test_unexpected_deployment_target_fails_without_invoking(run, targets):
    status, lambda_client = run(targets=targets)
    assert status == "Failed"
    assert lambda_client.versions == []
