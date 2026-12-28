"""Cutover stack: Route 53 records pointing the domain at CloudFront."""

from aws_cdk import (
    CfnOutput,
    Stack,
    aws_cloudfront as cloudfront,
    aws_route53 as route53,
    aws_route53_targets as targets,
)
from constructs import Construct


class DnsStack(Stack):
    def __init__(
        self,
        scope: Construct,
        construct_id: str,
        *,
        domain_name: str,
        distribution: cloudfront.IDistribution,
        hosted_zone_id: str | None = None,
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

        alias_target = route53.RecordTarget.from_alias(
            targets.CloudFrontTarget(distribution)
        )

        for label, record_name in (
            ("Apex", domain_name),
            ("Www", f"www.{domain_name}"),
        ):
            route53.ARecord(
                self,
                f"{label}A",
                zone=zone,
                record_name=record_name,
                target=alias_target,
            )
            route53.AaaaRecord(
                self,
                f"{label}AAAA",
                zone=zone,
                record_name=record_name,
                target=alias_target,
            )

        CfnOutput(self, "SiteUrl", value=f"https://{domain_name}")
