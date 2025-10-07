# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

locals {
  default_policy_ou_associations = [
    local.all_ous["AFT"].id,
    local.all_ous["Infrastructure"].id,
    local.all_ous["Sandbox"].id,
    local.all_ous["Security"].id,
    local.all_ous["Workloads"].id
  ]
}

resource "aws_securityhub_finding_aggregator" "all_regions" {
  linking_mode      = "SPECIFIED_REGIONS"
  specified_regions = [local.global_vars.region2]
}

resource "aws_securityhub_organization_configuration" "all_regions" {
  auto_enable           = false # Required to be false when using Central Configuration
  auto_enable_standards = "NONE"

  organization_configuration {
    configuration_type = "CENTRAL"
  }
  depends_on = [aws_securityhub_finding_aggregator.all_regions]
}

resource "aws_securityhub_configuration_policy" "all_regions" {
  name        = "Default"
  description = "Enables all required controls by default"

  configuration_policy {
    service_enabled = true

    enabled_standard_arns = [
      "arn:aws:securityhub:${data.aws_region.current.name}::standards/aws-foundational-security-best-practices/v/1.0.0",
      "arn:aws:securityhub:::ruleset/cis-aws-foundations-benchmark/v/1.2.0",
      # "arn:aws:securityhub:::ruleset/cis-aws-foundations-benchmark/v/1.4.0",
      "arn:aws:securityhub:${data.aws_region.current.name}::standards/pci-dss/v/3.2.1",
      "arn:aws:securityhub:${data.aws_region.current.name}::standards/nist-800-53/v/5.0.0"
    ]

    security_controls_configuration {
      disabled_control_identifiers = []
    }
  }

  depends_on = [aws_securityhub_organization_configuration.all_regions]
}

resource "aws_securityhub_configuration_policy_association" "default" {
  for_each = toset(local.default_policy_ou_associations)

  policy_id = aws_securityhub_configuration_policy.all_regions.id
  target_id = each.value
}
