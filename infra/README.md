# Infrastructure (AWS CDK, Python)

Defines all AWS infrastructure for the site (`us-east-1` only, since CloudFront
requires its ACM certificate there):

- **`JfgenomicsFoundationStack`** — ECR repository (`jfgenomics`), ACM
  certificate for `juanfortiz.com` + `www`, GitHub Actions OIDC provider and
  deploy role.
- **`JfgenomicsSiteStack`** — VPC, ECS Fargate service, ALB, generated
  `SECRET_KEY_BASE` in Secrets Manager, CloudFormation log group, and the
  CloudFront distribution in front of the ALB.
- **`JfgenomicsDnsStack`** — Route 53 `A`/`AAAA` alias records for the apex and
  `www` pointing at CloudFront.

App Runner was the first choice, but this account cannot create new App Runner
services (the service is in maintenance mode since 2026-03-31), so the container
runs on ECS Fargate behind an ALB instead. CloudFront terminates TLS, redirects
HTTP to HTTPS, adds HSTS, and connects to the ALB over HTTP; Phoenix's
`force_ssl` is therefore disabled in `config/prod.exs`.

The ALB is internet-facing and additional to the Fargate task cost (~$18/month
for the ALB in `us-east-1`, plus a few dollars for a continuously running
0.25 vCPU / 0.5 GB task). Tasks use public subnets with public IPs (no NAT
gateway) to keep the VPC cost at zero.

## Prerequisites

Completed for this account, kept here for reference:

- AWS CLI credentials for account `974830243624`.
- Node.js 18+ (CDK CLI is a local dev dependency in `infra/`):
  `cd infra && npm install`
- Python 3.10+:

  ```sh
  python3 -m venv .venv
  source .venv/bin/activate
  pip install -r requirements.txt
  ```

- CDK bootstrap (already done for `us-east-1`):

  ```sh
  npx cdk bootstrap aws://974830243624/us-east-1
  ```

- Use `npx cdk ...` for all commands below (or `npm run cdk -- ...`).

`infra/cdk.json` contains the account, hosted zone ID, and existing GitHub
OIDC provider ARN as context defaults, so no extra flags are normally needed.

Optional context overrides (`-c key=value`):

| Key | Default | Notes |
| --- | --- | --- |
| `domain_name` | `juanfortiz.com` | Apex domain |
| `github_repo` | `biofilos/jfgenomics` | `owner/repo` |
| `github_branch` | `main` | Branch allowed to assume the deploy role |
| `hosted_zone_id` | `Z02683078H02YMN3J18V` | Route 53 hosted zone ID |
| `github_oidc_provider_arn` | existing provider | Reuse the account's provider |
| `price_class` | `100` | CloudFront price class: `100`, `200`, or `all` |
| `enable_custom_domain` | `true` | Set to `false` only before DNS cutover (see below) |

## Initial deploy order (already performed)

1. `npx cdk deploy JfgenomicsFoundationStack`
2. Set GitHub repo variables (Settings → Secrets and variables → Actions →
   Variables):

   | Variable | Value |
   | --- | --- |
   | `AWS_REGION` | `us-east-1` |
   | `AWS_DEPLOY_ROLE_ARN` | `arn:aws:iam::974830243624:role/jfgenomics-github-deploy` |
   | `ECR_REPOSITORY_URI` | `974830243624.dkr.ecr.us-east-1.amazonaws.com/jfgenomics` |

3. Build/push an initial `:latest` image to ECR (the Deploy workflow does this,
   or build locally with `docker buildx build --platform linux/amd64 ... --push .`).
4. Deploy the site stack **without custom domain aliases** first, because
   CloudFront refuses aliases whose DNS still points at the old Amplify
   distribution:

   ```sh
   npx cdk deploy JfgenomicsSiteStack -c enable_custom_domain=false
   ```

   Set these GitHub variables from the outputs:

   | Variable | Output |
   | --- | --- |
   | `ECS_CLUSTER_NAME` | `EcsClusterName` |
   | `ECS_SERVICE_NAME` | `EcsServiceName` |

5. Verify via the CloudFront default domain
   (`https://<DistributionDomainName>/health`).
6. Cutover from Amplify: remove the custom domain association from the Amplify
   app (in `ap-southeast-1`, app `d37zu2en0ct5ww`), confirm Amplify's Route 53
   apex/`www` records are gone, then:

   ```sh
   npx cdk deploy JfgenomicsSiteStack
   npx cdk deploy JfgenomicsDnsStack
   ```

   The Amplify app itself still exists (not serving the domain) in case you
   need to roll back; delete it from the Amplify console when you're sure.

## Routine deployment

Pushing to `main` (or running the **Deploy** workflow manually) runs
`mix precommit`, builds/pushes the image for `linux/amd64` tagged with the
commit SHA and `latest`, then runs
`aws ecs update-service --force-new-deployment` and waits for the service to
stabilize.

Manual equivalent:

```sh
cd infra && source .venv/bin/activate
npx cdk deploy JfgenomicsSiteStack   # only after changing infra/
```

## Docker build notes

- Assets require `npm ci` in `assets/` (shiki, devicon, etc.).
- `mix assets.setup` fails to download Tailwind over TLS from the container, so
  the Dockerfile fetches the Tailwind and esbuild binaries with `curl` directly.
  Keep the versions in the Dockerfile in sync with `config/config.exs`.
- `docker buildx` must target `linux/amd64` (the CDK task definition uses
  `X86_64`).

## Logs

```sh
aws logs tail JfgenomicsSiteStack-LogGroupF5B46931-nOCXLsb2E8RE --follow --region us-east-1
```

(Find the exact log group name in the CloudFormation stack outputs/resources.)
