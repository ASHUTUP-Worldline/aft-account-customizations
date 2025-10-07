# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# s3_bucket AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

#### S3 Bucket KMS Key
resource "aws_kms_key" "s3_bucket" {
  description              = "SecurityHub Archive S3 Bucket Key"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 30
  enable_key_rotation      = true
  multi_region             = false

  provider = aws.ct-log-archive
}

resource "aws_kms_alias" "s3_bucket" {
  name          = "alias/aft/securityhub_archive_s3_key"
  target_key_id = aws_kms_key.s3_bucket.key_id

  provider = aws.ct-log-archive
}

resource "aws_kms_key_policy" "s3_bucket" {
  key_id = aws_kms_key.s3_bucket.key_id

  policy = jsonencode({
    Id      = "securityhub_archive_s3_key"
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
            "arn:aws:iam::${var.log_archive_account_id}:role/AWSAFTExecution",
            "arn:aws:iam::${var.log_archive_account_id}:root"
          ]
        }
        Resource = aws_kms_key.s3_bucket.arn
      },
      {
        Sid    = "Allow Key Usage"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo"
        ]
        Principal = {
          AWS = [
            aws_iam_role.firehose_role.arn
          ]
        }
        Resource = aws_kms_key.s3_bucket.arn

        Condition = {
          "ForAnyValue:StringLike" = {
            "kms:EncryptionContext:aws:s3:arn" : [
              aws_s3_bucket.this.arn,
              aws_s3_bucket.logging.arn
            ]
          }
        }
      }
    ]
  })

  provider = aws.ct-log-archive
}

#### Kinesis FireHose KMS Key
resource "aws_kms_key" "kinesis_firehose" {
  description              = "SecurityHub Archive Kinesis Firehose Key"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 30
  enable_key_rotation      = true
  multi_region             = false
}

resource "aws_kms_alias" "kinesis_firehose" {
  name          = "alias/aft/securityhub_archive_kinesis_firehose"
  target_key_id = aws_kms_key.kinesis_firehose.key_id
}

resource "aws_kms_key_policy" "kinesis_firehose" {
  key_id = aws_kms_key.kinesis_firehose.id

  policy = jsonencode({
    Id      = "securityhub_archive_kinesis_firehose"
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
        Resource = aws_kms_key.kinesis_firehose.arn
      },
      {
        Sid    = "Allow Key Usage"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo"
        ]
        Principal = {
          AWS = [
            aws_iam_role.event_role.arn,
            aws_iam_role.firehose_role.arn
          ]
        }
        Resource = aws_kms_key.kinesis_firehose.arn
      }
    ]
  })
}
