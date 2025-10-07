# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

## S3 Bucket Key
resource "aws_kms_key" "s3_bucket" {
  description              = "ELB Access Logs S3 Bucket Key"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 30
  enable_key_rotation      = true
  multi_region             = false
}

resource "aws_kms_alias" "s3_bucket" {
  name          = "alias/aft/elb/access_logs_key"
  target_key_id = aws_kms_key.s3_bucket.key_id
}

resource "aws_kms_key_policy" "s3_bucket" {
  key_id = aws_kms_key.s3_bucket.key_id

  policy = jsonencode({
    Id      = "access_logs_key"
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "Allow access for Key Administrators"
        Effect = "Allow"
        Action = [
          "kms:CancelKeyDeletion",
          "kms:CreateAlias",
          "kms:CreateGrant",
          "kms:CreateKey",
          "kms:Decrypt",
          "kms:DeleteAlias",
          "kms:DescribeKey",
          "kms:DisableKey",
          "kms:DisableKeyRotation",
          "kms:EnableKey",
          "kms:EnableKeyRotation",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:Get*",
          "kms:List*",
          "kms:PutKeyPolicy",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
          "kms:ReplicateKey",
          "kms:RevokeGrant",
          "kms:ScheduleKeyDeletion",
          "kms:TagResource",
          "kms:UntagResource",
          "kms:UpdateAlias",
          "kms:UpdateKeyDescription"
        ]
        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/AWSAFTExecution",
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
          ]
        }
        Resource = aws_kms_key.s3_bucket.arn
      },
      {
        Sid    = "Allow AWS Owned ELB Logging Accounts"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
        ]
        Principal = {
          AWS = [
            "arn:aws:iam::${local.lb_access_account_ids[data.aws_region.region1.name]}:root",
            "arn:aws:iam::${local.lb_access_account_ids[data.aws_region.region2.name]}:root"
          ]
        }
        Resource = aws_kms_key.s3_bucket.arn
      },
      {
        Sid    = "Allow AWS Logging Services within current AWS Organization"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
        ]
        Principal = {
          Service = [
            "logdelivery.elasticloadbalancing.amazonaws.com",
            "delivery.logs.amazonaws.com"
          ]
        }
        Resource = aws_kms_key.s3_bucket.arn
        Condition = {
          "StringNotEqualsIfExists" = {
            "aws:PrincipalOrgID" = data.aws_organizations_organization.current.id
          }
        }
      }
    ]
  })
}

## SSM Parameter Key
resource "aws_kms_key" "ssm_parameter" {
  description              = "ELB Access Logs S3 Bucket Key"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 30
  enable_key_rotation      = true
  multi_region             = false

  provider = aws.aft-management
}

resource "aws_kms_alias" "ssm_parameter" {
  name          = "alias/aft/elb/access_logs_key"
  target_key_id = aws_kms_key.ssm_parameter.key_id

  provider = aws.aft-management
}

resource "aws_kms_key_policy" "ssm_parameter" {
  key_id = aws_kms_key.ssm_parameter.key_id

  policy = jsonencode({
    Id      = "access_logs_key"
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "Allow access for Key Administrators"
        Effect = "Allow"
        Action = [
          "kms:CancelKeyDeletion",
          "kms:CreateAlias",
          "kms:CreateGrant",
          "kms:CreateKey",
          "kms:Decrypt",
          "kms:DeleteAlias",
          "kms:DescribeKey",
          "kms:DisableKey",
          "kms:DisableKeyRotation",
          "kms:EnableKey",
          "kms:EnableKeyRotation",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:Get*",
          "kms:List*",
          "kms:PutKeyPolicy",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
          "kms:ReplicateKey",
          "kms:RevokeGrant",
          "kms:ScheduleKeyDeletion",
          "kms:TagResource",
          "kms:UntagResource",
          "kms:UpdateAlias",
          "kms:UpdateKeyDescription"
        ]
        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.aft_management.account_id}:role/AWSAFTExecution",
            "arn:aws:iam::${data.aws_caller_identity.aft_management.account_id}:root"
          ]
        }
        Resource = aws_kms_key.ssm_parameter.arn
      },
      {
        Sid    = "Allow AWS Owned ELB Logging Accounts"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
        ]
        Principal = {
          AWS = [
            "arn:aws:iam::${local.lb_access_account_ids[data.aws_region.region1.name]}:root",
            "arn:aws:iam::${local.lb_access_account_ids[data.aws_region.region2.name]}:root"
          ]
        }
        Resource = aws_kms_key.ssm_parameter.arn
      },
      {
        Sid    = "Allow AWS Logging Services within current AWS Organization"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
        ]
        Principal = {
          Service = [
            "logdelivery.elasticloadbalancing.amazonaws.com",
            "delivery.logs.amazonaws.com"
          ]
        }
        Resource = aws_kms_key.ssm_parameter.arn
        Condition = {
          "StringNotEqualsIfExists" = {
            "aws:PrincipalOrgID" = data.aws_organizations_organization.current.id
          }
        }
      }
    ]
  })

  provider = aws.aft-management
}
