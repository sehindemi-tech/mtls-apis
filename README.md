# Private mTLS API on AWS Lambda

A private HTTP API that is reachable only from inside one VPC, and only by clients that present a certificate signed by the project's CA. An internal Application Load Balancer terminates mutual TLS and invokes a Python Lambda function through a live alias.

Releases go out as CodeDeploy canaries and roll back on alarm. Everything is built with Terraform and deployed from GitHub Actions through OIDC, with no long-lived AWS credentials.

## Contents

- [Architecture](#architecture)
- [API](#api)
- [Design decisions](#design-decisions)
- [Security](#security)
- [Observability](#observability)
- [Deploying](#deploying)
- [Testing](#testing)
- [Releasing and rolling back](#releasing-and-rolling-back)
- [Tearing down](#tearing-down)
- [Gaps and follow-ups](#gaps-and-follow-ups)

## Architecture
![alt text](<images/mTLS Private API Architecture.jpg>)


```mermaid
flowchart LR
  subgraph vpc["VPC 10.0.0.0/16: private subnets in eu-west-2a and eu-west-2b, no internet or NAT gateway"]
    probe["Probe Lambda<br/>holds the client certificate"]
    zone["Route 53 private zone<br/>api.dev.sehindemi-tech.internal"]
    alb["Internal ALB :443<br/>TLS 1.2 and 1.3, mTLS verify"]
    api["API Lambda<br/>alias live"]
    vpce["Secrets Manager<br/>interface endpoint"]
    probe -- "DNS" --> zone
    probe -- "HTTPS with client certificate" --> alb
    alb -- "invokes alias" --> api
    api -- "client allowlist" --> vpce
    probe -- "client credentials" --> vpce
  end

  s3["S3 CA bundle<br/>versioned"] --> ts["ALB trust store"]
  ts --> alb
  cd["CodeDeploy canary<br/>BeforeAllowTraffic hook"] -- "shifts alias weights" --> api
  alb -- "access and connection logs" --> logs["CloudWatch Logs<br/>KMS encrypted"]
  api -- "structured access log" --> logs
  alarms["CloudWatch alarms"] -- "notify" --> sns["SNS email"]
  alarms -- "stop and roll back" --> cd
```

A request takes this path:

1. The client resolves `api.dev.sehindemi-tech.internal` in the private hosted zone, which aliases the internal ALB.
2. The ALB completes a TLS handshake under `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09` and verifies the client certificate against a trust store built from the CA bundle in S3. A client without a valid certificate never gets past the handshake.
3. The ALB forwards the request to the Lambda target group, which invokes the `live` alias of the API function. It passes the certificate subject in the `X-Amzn-Mtls-Clientcert-Subject` header.
4. The function checks that subject against an allowlist held in Secrets Manager, validates the body, and responds.

## API

`POST /message`

```json
{ "message": "hello" }
```

| Status | When |
|---|---|
| 200 | Body is `{"message": "...", "timestamp": "...", "request_id": "..."}` |
| 400 | Body is not valid JSON |
| 403 | Certificate subject is not on the allowlist |
| 404 | Any path other than `/message` |
| 405 | Any method other than `POST` |
| 422 | `message` is missing, blank, not a string, or longer than 1,024 characters |
| 500 | Unhandled error, logged with the request ID |

Every response carries `request_id`, which matches the Lambda request ID in the logs.

## Design decisions

**ALB rather than API Gateway.** API Gateway does not support mutual TLS for private APIs. It supports it only on Regional custom domain names, which are reachable from the internet. An internal ALB supports mTLS in verify mode, stays inside the VPC, and invokes Lambda directly. The trade-off is a fixed hourly charge, covered under [Cost](#cost).

**Two layers of client control.** The handshake proves that the client holds a key signed by the CA. The allowlist decides which of those clients may use this API, and can be changed by editing a secret, with no redeploy and no reissued certificates. The function caches the allowlist for 300 seconds, so a removal takes effect within five minutes.

**No route to the internet.** The VPC has no internet gateway and no NAT gateway. The only AWS API the functions in the VPC need is Secrets Manager, which they reach through an interface endpoint. Lambda log delivery does not use the VPC network. A Route 53 Resolver DNS Firewall blocks every lookup except AWS service names and the private zone.

**PKI from the `tls` provider.** A self-signed RSA-4096 CA (three years) signs RSA-2048 server and client certificates (90 days, renewed in the last 14 days on the next apply). The server certificate is imported into ACM for the listener. AWS Private CA would cost $400 a month per CA in general-purpose mode, which is not justified for a single environment. The cost of this choice is that private keys live in Terraform state; see [Security](#security).

**Content-addressed trust store.** The trust store name includes the first eight characters of the CA certificate's SHA-256 hash. A new CA produces a new trust store, created before the old one is destroyed, and the listener moves across in one apply.

**CodeDeploy for releases.** Terraform publishes a new function version on every change but never moves the alias (`ignore_changes` on `function_version` and `routing_config`). CodeDeploy owns the alias: it shifts 10% of traffic for five minutes (`CodeDeployDefault.LambdaCanary10Percent5Minutes`), then the rest, and rolls back if either rollback alarm fires. Terraform and CodeDeploy never fight over the same field.

**ALB health checks are off.** With one Lambda target there is nowhere else to send traffic, and every health check would be a billed invocation. The probe and the alarms provide the health signal instead.


## Security

- **Transport.** TLS 1.2 and 1.3 only, with restricted ciphers and hybrid post-quantum key exchange. The ALB drops header fields with invalid names, and desync mitigation runs in the default defensive mode.
- **Network.** The ALB accepts port 443 only from the probe's security group. The API function's security group allows egress only to the Secrets Manager endpoint. The default security group is stripped of all rules.
- **Invocation.** The Lambda permission allows `elasticloadbalancing.amazonaws.com` to invoke the `live` alias only from this target group in this account.
- **Least privilege at runtime.** Each function has its own role. They can write only to their own log group and read only their own secret, and decryption is allowed only through Secrets Manager.
- **Encryption.** One customer managed KMS key, with rotation enabled, encrypts the secrets, every log group and the alarm topic. Its policy lets CloudWatch Logs use it only for this project's log groups. State is encrypted with a separate key in bootstrap.
- **Secrets in state.** The CA, server and client private keys are in Terraform state. The state bucket is KMS encrypted, versioned, blocks public access, denies non-TLS requests, and is protected from the CI roles by an explicit deny on deleting it or changing its policy, encryption or versioning.
- **CI access.** GitHub Actions assumes roles through OIDC, trusted only for this repository's `development` environment. Plan is read-only. Apply and destroy have broad permissions with deny guardrails on the state bucket and state key.
- **Audit.** API activity is recorded in CloudTrail, through a trail created outside this repository.

## Observability

| Source | Where it goes | What it answers |
|---|---|---|
| API function | `/aws/lambda/mtls-private-api-dev-api` | One JSON line per request with request ID, trace ID, method, path, status and client subject |
| ALB access logs | `/mtls-private-api-dev/alb-access-logs` | Every request that reached the listener rules |
| ALB connection logs | `/mtls-private-api-dev/alb-connection-logs` | Every TLS handshake, including rejected client certificates, which never appear in access logs |
| VPC flow logs | `/mtls-private-api-dev/vpc-flow-logs` | Accepted and rejected traffic at one-minute aggregation |
| Resolver query logs | `/mtls-private-api-dev/resolver-query-logs` | Every DNS lookup in the VPC, including those the firewall blocked |

ALB logs use CloudWatch Logs vended delivery in JSON, so they can be queried in Logs Insights without parse patterns. All log groups keep seven days of data and are encrypted with the project key.

| Alarm | Fires when | Effect |
|---|---|---|
| `lambda-errors` | One or more function errors in five minutes | Email, and rollback during a release |
| `alb-5xx` | Five or more ALB plus target 5xx responses in five minutes | Email, and rollback during a release |
| `client-tls-errors` | Five or more failed client handshakes in five minutes | Email |
| `server-cert-expiry` | Fewer than 30 days left on the server certificate | Email |

## Deploying

### Prerequisites

- An AWS account with an existing IAM OIDC provider for `token.actions.githubusercontent.com`. Bootstrap reads it rather than creating it.
- Terraform 1.16.0, AWS CLI v2 and `jq`.
- Administrator credentials for the first bootstrap apply only.

To deploy into another account or repository, change these values first:

| Value | File |
|---|---|
| Account ID | `terraform/bootstrap/terraform.tfvars`, `terraform/environments/development/terraform.tfvars` |
| State bucket names | both `backend.tf` files |
| OIDC subject (organisation, repository and their IDs) | `terraform/bootstrap/local.tf` |
| Alarm email | `terraform/environments/development/local.tf` |

### 1. Bootstrap

Bootstrap creates the bucket its own backend points at, so the first apply runs on local state and then migrates.

```bash
cd terraform/bootstrap
mv backend.tf backend.tf.off
terraform init
terraform apply
mv backend.tf.off backend.tf
terraform init -migrate-state
```

This creates the two state buckets, the state KMS key and three roles: `mtls-private-api-terraform_plan`, `mtls-private-api-terraform_apply` and `mtls-private-api-terraform_destroy`.

### 2. GitHub

Create an environment named `development` and add two environment secrets:

| Secret | Value |
|---|---|
| `AWS_PLAN_ROLE_ARN` | `arn:aws:iam::<account-id>:role/mtls-private-api-terraform_plan` |
| `AWS_APPLY_ROLE_ARN` | `arn:aws:iam::<account-id>:role/mtls-private-api-terraform_apply` |

### 3. Environment

Push to `main`. `ci` runs, and on success `deploy` plans and applies `terraform/environments/development`. To apply from a workstation instead:

```bash
cd terraform/environments/development
terraform init
terraform apply
```

Confirm the SNS subscription email, or no alarm notification will be delivered.

## Testing

**Unit tests** cover the API handler and the pre-traffic hook with stubbed AWS clients, and need no AWS access:

```bash
python -m pip install -r requirements.txt
python -m pytest
```

**End to end.** Nothing outside the VPC can reach the API, so the probe function makes the calls from inside it, using the client certificate from Secrets Manager:

```bash
aws lambda invoke --function-name mtls-private-api-dev-probe \
  --cli-binary-format raw-in-base64-out --payload '{}' probe.json
jq . probe.json
```

`passed` is true only if all six cases behave as expected:

| Case | Expected |
|---|---|
| `valid_request` | 200 with `message`, `timestamp` and `request_id` |
| `missing_message` | 422 |
| `malformed_json` | 400 |
| `wrong_method` | 405 |
| `unknown_path` | 404 |
| `no_client_certificate` | Handshake rejected by the ALB |

The deploy and rollback workflows run the same check as their final step.

## Releasing and rolling back

`ci.yaml` runs on every pull request and every push to `main`. It runs the unit tests, `terraform fmt`, TFLint, a Trivy IaC scan that fails on high or critical findings, and `terraform validate` for both roots. On pull requests it also posts a plan to the job summary using the read-only role.

`deploy.yaml` runs after a successful `ci` on `main`:

1. Plan and apply. A code change publishes a new function version, but the alias stays where it is.
2. If the alias does not already serve the new version, create a CodeDeploy deployment from that version.
3. CodeDeploy runs the `BeforeAllowTraffic` hook, which invokes the new version directly with four cases: an allowed client, an unlisted client, a missing message and an unknown path. Any failure stops the release before it takes traffic.
4. CodeDeploy sends 10% of traffic to the new version for five minutes. Meanwhile the probe sends 20 valid requests every ten seconds, so the rollback alarms have real data to judge.
5. If `lambda-errors` or `alb-5xx` fires, CodeDeploy moves all traffic back. Otherwise it shifts the remaining 90%.
6. Run the end-to-end probe.

`rollback.yaml` is a manual workflow that takes a version number and moves the alias to it in one step through CodeDeploy, using `CodeDeployDefault.LambdaAllAtOnce`. The pre-traffic hook still runs, and the probe runs afterwards. To stop a release that is still in progress, stop its deployment in CodeDeploy, which rolls back automatically.

All three workflows share a concurrency group, so a release, rollback and destroy can never overlap.

## Tearing down

Run `destroy.yaml` from the Actions tab, choose `development` and type the environment name again to confirm. Or from a workstation:

```bash
cd terraform/environments/development
terraform destroy
```

Bootstrap stays in place, because its buckets and key have `prevent_destroy`. Things to expect:

- Destroy can take a while, because AWS releases the Lambda network interfaces slowly.
- The two secrets enter a seven-day recovery window. Applying again within that window fails on the secret names, so either restore them or run `aws secretsmanager delete-secret --force-delete-without-recovery` for each first.
- The project KMS key is scheduled for deletion after seven days.


## Images
![alt text](images/lambda.png)

## Gaps and follow-ups

Ordered by what I would do first in production.

1. **Separate CI identities.** All three roles trust the same `environment:development` subject, and destroy currently uses the apply role. The destroy role should trust its own environment with required reviewers, and the apply role should move from `AdministratorAccess` to a policy generated from IAM Access Analyzer.
2. **Revocation.** There is none. A compromised client certificate stays valid until it expires or is removed from the allowlist. The fix is a CRL attached to the trust store with `aws_lb_trust_store_revocation`.
3. **Keys out of state.** Move to AWS Private CA in short-lived mode, or issue client certificates outside Terraform, so no private key is stored in state.
4. **Renewal depends on an apply.** Certificates renew only when someone applies within the 14-day window. The server certificate has an expiry alarm, but the client certificate and the CA do not.
5. **Continuous health check.** The probe runs only during deployments. An EventBridge schedule running it every few minutes, with an alarm on failure, would catch faults between releases.
6. **Tighter DNS allowlist.** `*.amazonaws.com` covers every AWS endpoint in every region, including S3 bucket names. Listing only the endpoints in use would close a DNS tunnelling path.
7. **Central logging.** In a multi-account estate, ship these logs to the log archive account through a subscription filter, and keep the trail at organisation level. Security Hub control ELB.5 checks for legacy S3 access logging, so it may report a failure even though vended delivery is enabled.
8. **Deletion protection.** It is off for the ALB so that the destroy workflow can run. It should be on in production.
