# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

resource "aws_kms_key" "this" {
  description              = "Control Tower SNS Security Notifications key"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 30
  enable_key_rotation      = true
  multi_region             = false
}

resource "aws_kms_alias" "this" {
  name          = "alias/aft/ct_security_notifications"
  target_key_id = aws_kms_key.this.key_id
}

resource "aws_kms_key_policy" "this" {
  key_id = aws_kms_key.this.id

  policy = jsonencode({
    Id      = "ct_security_notifications"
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
        Resource = aws_kms_key.this.arn
      },
      {
        Sid    = "Allow Key Users"
        Effect = "Allow"
        Action = [
          "kms:Get*",
          "kms:List*",
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
        ]
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Resource = aws_kms_key.this.arn
      },
      {
        Sid    = "Allow CloudWatch"
        Effect = "Allow"
        Action = [
          "kms:Get*",
          "kms:List*",
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
        ]
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Resource = aws_kms_key.this.arn

        Condition = {
          "StringEquals" : {
            "kms:CallerAccount" : data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}
