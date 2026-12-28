# Infrastructure (AWS CDK, Python)

Defines all AWS infrastructure for the site:

- **`JfgenomicsFoundationStack`** — ECR repository (`jfgenomics`), ACM
  certificate for `juanfortiz.com` + `www`, GitHub Actions OIDC provider and
  deploy role.
- **`JfgenomicsSiteStack`** — generated `SECRET_KEY_BASE` in Secrets Manager,
  App Runner service (port 4000, health check `/health`), CloudFront
  distribution in front of App Runner.
- **`JfgenomicsDnsStack`** — Route 53 `A`/`AAAA` alias records for the apex and
  `www` pointing at CloudFront. Kept separate so cutover can be done (and
  reverted) independently.

All stacks deploy to `us-east-1` (required for CloudFront certificates).

## Prerequisites

- AWS account/credentials with permissions to create the resources above.
- Node.js 18+ (for the CDK CLI, installed locally in `infra/` — no global
  install needed).
- Python 3.10+:

  ```sh
  cd infra
  npm install
  python3 -m venv .venv
  source .venv/bin/activate
  pip install -r requirements.txt
  ```

- Throughout this guide, run `npx cdk ...` instead of `cdk ...` (or
  `npm run cdk -- ...`).

- CDK bootstrap (once per account/region):

  ```sh
  cdk bootstrap aws://<ACCOUNT_ID>/us-east-1
  ```

- Export your account/region, or pass them as context:

  ```sh
  export CDK_DEFAULT_ACCOUNT=<ACCOUNT_ID>
  export CDK_DEFAULT_REGION=us-east-1
  ```

Optional context values (`-c key=value`):

| Key | Default | Notes |
| --- | --- | --- |
| `domain_name` | `juanfortiz.com` | Apex domain |
| `github_repo` | `biofilos/jfgenomics` | `owner/repo` |
| `github_branch` | `main` | Branch allowed to assume the deploy role |
| `hosted_zone_id` | lookup by domain | Route 53 hosted zone ID (`Z...`); avoids a lookup at synth time |
| `github_oidc_provider_arn` | create | Reuse an existing GitHub OIDC provider ARN |
| `price_class` | `100` | CloudFront price class: `100`, `200`, or `all` |

## Deploy order

### 1. Foundation

```sh
cdk deploy JfgenomicsFoundationStack
```

Note the outputs (`EcrRepositoryUri`, `DeployRoleArn`) and set GitHub repo
variables (Settings → Secrets and variables → Actions → Variables):

| Variable | Value |
| --- | --- |
| `AWS_REGION` | `us-east-1` |
| `AWS_DEPLOY_ROLE_ARN` | `DeployRoleArn` output |
| `ECR_REPOSITORY_URI` | `EcrRepositoryUri` output |

Also push an initial image to ECR, either by triggering the **Deploy**
workflow (it pushes the image, then fails at the App Runner step because the
service does not exist yet) or locally:

```sh
aws ecr get-login-password --region us-east-1 \
  | docker login --username AWS --password-stdin "${ECR_REPOSITORY_URI%%/*}"
docker buildx build --platform linux/amd64 -t "$ECR_REPOSITORY_URI:latest" --push .
```

### 2. Site

```sh
cdk deploy JfgenomicsSiteStack
```

The App Runner service requires `:latest` to exist in ECR. Set one more GitHub
variable:

| Variable | Value |
| --- | --- |
| `APP_RUNNER_SERVICE_ARN` | `AppRunnerServiceArn` output |

Subsequent pushes to `main` run tests, build/push the image, and call
`apprunner start-deployment`.

### 3. Verify before DNS cutover

Test the App Runner service URL directly (HTTP pages; LiveView WebSocket origin
checks expect `PHX_HOST=juanfortiz.com`), and test the CloudFront distribution
with a Host-header override:

```sh
curl -sv --resolve juanfortiz.com:443:<cloudfront-edge-ip> https://juanfortiz.com/
curl -s --resolve juanfortiz.com:443:<cloudfront-edge-ip> https://juanfortiz.com/health
```

(Use `dig <distribution-domain>.cloudfront.net` to find an edge IP.)

### 4. Cutover from Amplify

The current site is served by an Amplify app that owns the Route 53 records.

1. In the Amplify console, remove the custom domain association for
   `juanfortiz.com` (this removes the records Amplify created) or delete the
   Amplify app. Confirm in Route 53 that the old `A`/`AAAA` records are gone.
2. Deploy DNS:

   ```sh
   cdk deploy JfgenomicsDnsStack
   ```

3. Verify `https://juanfortiz.com` and `https://www.juanfortiz.com`: TLS,
   HTTP→HTTPS redirect, `/health`, `/blog` LiveView updates, `/cv.md`,
   `/blog/feed.xml`, `/sitemap.xml`.
4. Delete the Amplify app if you only disassociated the domain.

### Rollback

- DNS: delete `JfgenomicsDnsStack` (`cdk destroy JfgenomicsDnsStack`) and
  re-associate the domain with Amplify, or re-create the old records.
- App: `cdk deploy JfgenomicsSiteStack` with the previous image tag.

## Note on App Runner status

`cdk synth` currently reports a CloudFormation validation warning that
`AWS::AppRunner::Service` is in maintenance mode since 2026-03-31. If new App
Runner services can no longer be created in your account, the App Runner
resource can be swapped for ECS Fargate (behind the same CloudFront
distribution) without changing the domain or DNS setup.
