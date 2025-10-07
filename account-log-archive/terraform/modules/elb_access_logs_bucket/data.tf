# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

locals {
  # Reference: https://docs.aws.amazon.com/elasticloadbalancing/latest/application/enable-access-logging.html
  lb_access_account_ids = yamldecode(file("${path.module}/lb-access-s3-aws-account-ids.yaml"))
}

data "aws_caller_identity" "current" {}
data "aws_caller_identity" "aft_management" {
  provider = aws.aft-management
}

data "aws_organizations_organization" "current" {}

data "aws_region" "region1" {
  provider = aws.region1
}
data "aws_region" "region2" {
  provider = aws.region2
}

resource "aws_ssm_parameter" "arn" {
  name        = "/aft/elb/access_logs_bucket_arn"
  type        = "SecureString"
  description = "S3 Bucket ARN for ELB Access Logging"
  key_id      = aws_kms_key.ssm_parameter.arn
  value       = aws_s3_bucket.this.arn
  provider    = aws.aft-management
}

resource "aws_ssm_parameter" "name" {
  name        = "/aft/elb/access_logs_bucket_name"
  type        = "SecureString"
  description = "S3 Bucket Name for ELB Access Logging"
  key_id      = aws_kms_key.ssm_parameter.arn
  value       = aws_s3_bucket.this.id
  provider    = aws.aft-management
}
