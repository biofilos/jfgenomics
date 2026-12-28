#!/usr/bin/env python3
"""AWS CDK app for jfgenomics: ECR, ECS Fargate, ALB, CloudFront, Route 53."""

import os

import aws_cdk as cdk

from stacks.dns_stack import DnsStack
from stacks.foundation_stack import FoundationStack
from stacks.site_stack import SiteStack

app = cdk.App()

account = os.environ.get("CDK_DEFAULT_ACCOUNT") or app.node.try_get_context("account")
# All stacks must live in us-east-1: CloudFront requires its ACM certificate there.
# Do not use CDK_DEFAULT_REGION here — the CLI populates it from the local AWS
# profile, which may point at another region.
region = app.node.try_get_context("region") or "us-east-1"

if not account:
    raise SystemExit(
        "Set CDK_DEFAULT_ACCOUNT (or pass -c account=<id>) to the CDK app."
    )

domain_name = app.node.try_get_context("domain_name") or "juanfortiz.com"
github_repo = app.node.try_get_context("github_repo") or "biofilos/jfgenomics"
github_branch = app.node.try_get_context("github_branch") or "main"
deploy_environment = app.node.try_get_context("deploy_environment") or "prod"
hosted_zone_id = app.node.try_get_context("hosted_zone_id")
github_oidc_provider_arn = app.node.try_get_context("github_oidc_provider_arn")
price_class = app.node.try_get_context("price_class") or "100"
enable_custom_domain_raw = app.node.try_get_context("enable_custom_domain")
enable_custom_domain = (
    str(enable_custom_domain_raw).lower() != "false"
    if enable_custom_domain_raw is not None
    else True
)

env = cdk.Environment(account=account, region=region)

foundation = FoundationStack(
    app,
    "JfgenomicsFoundationStack",
    env=env,
    domain_name=domain_name,
    github_repo=github_repo,
    github_branch=github_branch,
    deploy_environment=deploy_environment,
    hosted_zone_id=hosted_zone_id,
    github_oidc_provider_arn=github_oidc_provider_arn,
)

site = SiteStack(
    app,
    "JfgenomicsSiteStack",
    env=env,
    domain_name=domain_name,
    repository_uri=foundation.repository.repository_uri,
    repository_arn=foundation.repository.repository_arn,
    certificate_arn=foundation.certificate.certificate_arn,
    deploy_role_arn=foundation.deploy_role.role_arn,
    price_class=price_class,
    custom_domain=enable_custom_domain,
)
site.add_dependency(foundation)

dns = DnsStack(
    app,
    "JfgenomicsDnsStack",
    env=env,
    domain_name=domain_name,
    distribution=site.distribution,
    hosted_zone_id=hosted_zone_id,
)
dns.add_dependency(site)

app.synth()
