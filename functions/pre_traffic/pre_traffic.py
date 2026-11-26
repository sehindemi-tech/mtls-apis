import json
import logging
import os

import boto3

logger = logging.getLogger()

UNLISTED_SUBJECT = "CN=pre-traffic-unlisted,O=Smoke Test"
MESSAGE = "pre-traffic check"


def alb_event(path, body, subject):
    return {
        "httpMethod": "POST",
        "path": path,
        "headers": {"content-type": "application/json", "x-amzn-mtls-clientcert-subject": subject},
        "body": body,
        "isBase64Encoded": False,
    }


def find_target(codedeploy, deployment_id):
    ids = codedeploy.list_deployment_targets(deploymentId=deployment_id)["targetIds"]
    targets = codedeploy.batch_get_deployment_targets(deploymentId=deployment_id, targetIds=ids)["deploymentTargets"]
    if len(targets) != 1:
        raise ValueError(f"expected one deployment target, found {len(targets)}")
    info = targets[0]["lambdaTarget"]["lambdaFunctionInfo"]
    return info["functionName"], info["targetVersion"]


def passes(lambda_client, function, version, event, expected_status):
    response = lambda_client.invoke(FunctionName=function, Qualifier=version, Payload=json.dumps(event))
    if response.get("ExecutedVersion") != version:
        return False
    result = json.loads(response["Payload"].read())
    if result.get("statusCode") != expected_status:
        return False
    if expected_status == 200:
        body = json.loads(result["body"])
        return body.get("message") == MESSAGE and "request_id" in body
    return True


def lambda_handler(event, context):
    codedeploy = boto3.client("codedeploy")
    status = "Failed"
    try:
        function, version = find_target(codedeploy, event["DeploymentId"])
        subject = os.environ["SMOKE_TEST_SUBJECT"]
        valid = json.dumps({"message": MESSAGE})
        cases = [
            ("allowed_client", alb_event("/message", valid, subject), 200),
            ("unlisted_client", alb_event("/message", valid, UNLISTED_SUBJECT), 403),
            ("missing_message", alb_event("/message", "{}", subject), 422),
            ("unknown_path", alb_event("/nope", valid, subject), 404),
        ]
        lambda_client = boto3.client("lambda")
        results = {name: passes(lambda_client, function, version, case, expected) for name, case, expected in cases}
        logger.info("pre-traffic results", extra={"function_version": version, "results": results})
        if all(results.values()):
            status = "Succeeded"
    except Exception:
        logger.exception("pre-traffic check could not run")
    finally:
        codedeploy.put_lifecycle_event_hook_execution_status(
            deploymentId=event["DeploymentId"],
            lifecycleEventHookExecutionId=event["LifecycleEventHookExecutionId"],
            status=status,
        )
    return status
