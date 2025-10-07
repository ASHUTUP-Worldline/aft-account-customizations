# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

resource "aws_kms_key" "networkfirewall_kms_key_region1" {
  description             = "Network Firewall KMS Key"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  provider                = aws.region1
}

resource "aws_kms_key" "networkfirewall_kms_key_region2" {
  description             = "Network Firewall KMS Key"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  provider                = aws.region2
}

resource "aws_kms_alias" "networkfirewall_kms_key_region1" {
  name          = "alias/networkfirewall/networkfirewall_cmk"
  target_key_id = aws_kms_key.networkfirewall_kms_key_region1.key_id
  provider      = aws.region1
}

resource "aws_kms_alias" "networkfirewall_kms_key_region2" {
  name          = "alias/networkfirewall/networkfirewall_cmk"
  target_key_id = aws_kms_key.networkfirewall_kms_key_region2.key_id
  provider      = aws.region2
}

resource "aws_kms_key_policy" "networkfirewall_kms_key_region1" {
  key_id   = aws_kms_key.networkfirewall_kms_key_region1.id
  provider = aws.region1

  policy = jsonencode({
    Id      = "networkfirewall_kms_key"
    Version = "2012-10-17"

    Statement = [
      # {
      #   Sid    = "Allow access for Key Administrators"
      #   Effect = "Allow"
      #   Action = [
      #     "kms:Create*",
      #     "kms:Describe*",
      #     "kms:Enable*",
      #     "kms:List*",
      #     "kms:Put*",
      #     "kms:Update*",
      #     "kms:Revoke*",
      #     "kms:Disable*",
      #     "kms:Get*",
      #     "kms:Delete*",
      #     "kms:TagResource",
      #     "kms:UntagResource",
      #     "kms:ScheduleKeyDeletion",
      #     "kms:CancelKeyDeletion",
      #     "kms:ReplicateKey",
      #     "kms:Encrypt*",
      #     "kms:Decrypt*",
      #     "kms:ReEncrypt*",
      #     "kms:GenerateDataKey*"
      #   ]
      #   Resource = aws_kms_key.networkfirewall_kms_key_region1.arn

      #   Principal = {
      #     AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      #   }
      # },
      {
        Sid    = "Allow access for AWSAFTExecution Role"
        Effect = "Allow"
        Action = [
          "kms:Create*",
          "kms:Describe*",
          "kms:Enable*",
          "kms:List*",
          "kms:Put*",
          "kms:Update*",
          "kms:Revoke*",
          "kms:Disable*",
          "kms:Get*",
          "kms:Delete*",
          "kms:TagResource",
          "kms:UntagResource",
          "kms:ScheduleKeyDeletion",
          "kms:CancelKeyDeletion",
          "kms:ReplicateKey",
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:CreateGrant",
          "kms:ListGrants",
          "kms:RevokeGrant"
        ]
        Resource = aws_kms_key.networkfirewall_kms_key_region1.arn

        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/AWSAFTExecution",
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
          ]
        }
      },
      {
        Sid    = "Allow access for Network Firewall"
        Effect = "Allow"
        Action = [
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:Describe*"
        ]
        Resource = aws_kms_key.networkfirewall_kms_key_region1.arn

        Principal = {
          Service = "network-firewall.amazonaws.com"
        }
      },
      {
        Sid       = "EnforceIdentityPerimeter"
        Effect    = "Deny"
        Action    = "kms:*"
        Resource  = aws_kms_key.networkfirewall_kms_key_region1.arn
        Principal = "*"
        Condition = {
          "StringNotEqualsIfExists" = {
            "aws:PrincipalOrgID" = data.aws_organizations_organization.current.id
          }
        }
      }
    ]
  })
}

resource "aws_kms_key_policy" "networkfirewall_kms_key_region2" {
  key_id   = aws_kms_key.networkfirewall_kms_key_region2.id
  provider = aws.region2

  policy = jsonencode({
    Id      = "networkfirewall_kms_key"
    Version = "2012-10-17"

    Statement = [
      # {
      #   Sid    = "Allow access for Key Administrators"
      #   Effect = "Allow"
      #   Action = [
      #     "kms:Create*",
      #     "kms:Describe*",
      #     "kms:Enable*",
      #     "kms:List*",
      #     "kms:Put*",
      #     "kms:Update*",
      #     "kms:Revoke*",
      #     "kms:Disable*",
      #     "kms:Get*",
      #     "kms:Delete*",
      #     "kms:TagResource",
      #     "kms:UntagResource",
      #     "kms:ScheduleKeyDeletion",
      #     "kms:CancelKeyDeletion",
      #     "kms:ReplicateKey",
      #     "kms:Encrypt*",
      #     "kms:Decrypt*",
      #     "kms:ReEncrypt*",
      #     "kms:GenerateDataKey*"
      #   ]
      #   Resource = aws_kms_key.networkfirewall_kms_key_region2.arn

      #   Principal = {
      #     AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      #   }
      # },
      {
        Sid    = "Allow access for AWSAFTExecution Role"
        Effect = "Allow"
        Action = [
          "kms:Create*",
          "kms:Describe*",
          "kms:Enable*",
          "kms:List*",
          "kms:Put*",
          "kms:Update*",
          "kms:Revoke*",
          "kms:Disable*",
          "kms:Get*",
          "kms:Delete*",
          "kms:TagResource",
          "kms:UntagResource",
          "kms:ScheduleKeyDeletion",
          "kms:CancelKeyDeletion",
          "kms:ReplicateKey",
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:CreateGrant",
          "kms:ListGrants",
          "kms:RevokeGrant"
        ]
        Resource = aws_kms_key.networkfirewall_kms_key_region2.arn

        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/AWSAFTExecution",
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
          ]
        }
      },
      {
        Sid    = "Allow access for Network Firewall"
        Effect = "Allow"
        Action = [
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:Describe*"
        ]
        Resource = aws_kms_key.networkfirewall_kms_key_region2.arn

        Principal = {
          Service = "network-firewall.amazonaws.com"
        }
      },
      {
        Sid       = "EnforceIdentityPerimeter"
        Effect    = "Deny"
        Action    = "kms:*"
        Resource  = aws_kms_key.networkfirewall_kms_key_region2.arn
        Principal = "*"
        Condition = {
          "StringNotEqualsIfExists" = {
            "aws:PrincipalOrgID" = data.aws_organizations_organization.current.id
          }
        }
      }
    ]
  })
}
