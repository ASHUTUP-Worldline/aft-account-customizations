# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

resource "aws_securityhub_account" "region1" {
  enable_default_standards  = true
  control_finding_generator = "STANDARD_CONTROL"
  auto_enable_controls      = true

  provider = aws.region1
}

resource "aws_securityhub_account" "region2" {
  enable_default_standards  = true
  control_finding_generator = "STANDARD_CONTROL"
  auto_enable_controls      = true

  provider   = aws.region2
  depends_on = [aws_securityhub_account.region1]
}

resource "aws_securityhub_organization_admin_account" "region1" {
  for_each = {
    for account in data.aws_organizations_organization.current.accounts : account.id => account
    if account.name == local.global_vars.audit_account_name
  }
  admin_account_id = each.value.id
  provider         = aws.region1
  depends_on       = [aws_securityhub_account.region2]
}

resource "aws_securityhub_organization_admin_account" "region2" {
  for_each = {
    for account in data.aws_organizations_organization.current.accounts : account.id => account
    if account.name == local.global_vars.audit_account_name
  }
  admin_account_id = each.value.id
  provider         = aws.region2
  depends_on       = [aws_securityhub_organization_admin_account.region1]
}
