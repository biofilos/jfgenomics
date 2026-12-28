"""Foundation resources: ECR repository, ACM certificate, GitHub Actions OIDC role."""

from aws_cdk import (
    CfnOutput,
    RemovalPolicy,
    Stack,
    aws_certificatemanager as acm,
    aws_ecr as ecr,
    aws_iam as iam,
    aws_route53 as route53,
)
from constructs import Construct


class FoundationStack(Stack):
    def __init__(
        self,
        scope: Construct,
        construct_id: str,
        *,
        domain_name: str,
        github_repo: str,
        github_branch: str,
        deploy_environment: str = "prod",
        hosted_zone_id: str | None = None,
        github_oidc_provider_arn: str | None = None,
        **kwargs,
    ) -> None:
        super().__init__(scope, construct_id, **kwargs)

        if hosted_zone_id:
            zone = route53.HostedZone.from_hosted_zone_attributes(
                self,
                "HostedZone",
                hosted_zone_id=hosted_zone_id,
                zone_name=domain_name,
            )
        else:
            zone = route53.HostedZone.from_lookup(
                self, "HostedZone", domain_name=domain_name
            )

        # Container registry for the Phoenix release image.
        self.repository = ecr.Repository(
            self,
            "Repository",
            repository_name="jfgenomics",
            removal_policy=RemovalPolicy.RETAIN,
            lifecycle_rules=[
                ecr.LifecycleRule(
                    description="Keep the last 20 images",
                    max_image_count=20,
                    rule_priority=1,
                )
            ],
        )

        # Certificate must live in us-east-1 for CloudFront.
        self.certificate = acm.Certificate(
            self,
            "Certificate",
            domain_name=domain_name,
            subject_alternative_names=[f"www.{domain_name}"],
            validation=acm.CertificateValidation.from_dns(zone),
        )

        # GitHub Actions OIDC provider (can be reused if the account already has one).
        if github_oidc_provider_arn:
            provider_arn = github_oidc_provider_arn
        else:
            provider = iam.OpenIdConnectProvider(
                self,
                "GitHubOidcProvider",
                url="https://token.actions.githubusercontent.com",
                client_ids=["sts.amazonaws.com"],
            )
            provider_arn = provider.open_id_connect_provider_arn

        # Role assumed by GitHub Actions on pushes to the deploy branch.
        self.deploy_role = iam.Role(
            self,
            "GitHubDeployRole",
            role_name="jfgenomics-github-deploy",
            assumed_by=iam.WebIdentityPrincipal(
                provider_arn,
                conditions={
                    "StringEquals": {
                        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
                    },
                    "StringLike": {
                        # Jobs without an environment get the branch ref subject;
                        # jobs using the "prod" GitHub environment (see
                        # .github/workflows/deploy.yml) get the environment subject.
                        "token.actions.githubusercontent.com:sub": [
                            f"repo:{github_repo}:ref:refs/heads/{github_branch}",
                            f"repo:{github_repo}:environment:{deploy_environment}",
                        ]
                    },
                },
            ),
            description="Deploys jfgenomics images to ECR and triggers ECS deployments",
        )

        # ECR login token has no resource-level scope.
        self.deploy_role.add_to_policy(
            iam.PolicyStatement(
                actions=["ecr:GetAuthorizationToken"],
                resources=["*"],
            )
        )
        self.repository.grant_pull_push(self.deploy_role)

        CfnOutput(self, "EcrRepositoryUri", value=self.repository.repository_uri)
        CfnOutput(self, "EcrRepositoryName", value=self.repository.repository_name)
        CfnOutput(self, "DeployRoleArn", value=self.deploy_role.role_arn)
        CfnOutput(self, "CertificateArn", value=self.certificate.certificate_arn)
