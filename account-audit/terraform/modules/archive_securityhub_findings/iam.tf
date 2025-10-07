# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

#### EventBridge Role ####
resource "aws_iam_role" "event_role" {
  name               = "securityhub_archive_eventbridge_role"
  description        = "Enables EventBridge to stream SecurityHub findings to Kinesis Firehose"
  path               = "/aft/"
  assume_role_policy = data.aws_iam_policy_document.event_assume_role_policy.json

  inline_policy {
    name   = "AllowKinesisFirehose"
    policy = data.aws_iam_policy_document.event_inline_role_policy.json
  }
}

data "aws_iam_policy_document" "event_assume_role_policy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "event_inline_role_policy" {
  statement {
    sid    = "AllowKinesisFirehose"
    effect = "Allow"
    actions = [
      "firehose:PutRecord",
      "firehose:PutRecordBatch",
      "firehose:DescribeDeliveryStream"
    ]
    resources = ["arn:aws:firehose:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:deliverystream/*"]
  }

  statement {
    sid    = "AllowKMS"
    effect = "Allow"
    actions = [
      "kms:DescribeKey",
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:ReEncryptFrom",
      "kms:ReEncryptTo"
    ]
    resources = [aws_kms_key.s3_bucket.arn]
  }
}

#### Kinesis Firehose Role ####
resource "aws_iam_role" "firehose_role" {
  name               = "securityhub_archive_firehose_role"
  description        = "Enables Kineis Firehose to publish SecurityHub findings to an S3 Bucket"
  path               = "/aft/"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role_policy.json

  inline_policy {
    name   = "AllowS3"
    policy = data.aws_iam_policy_document.firehose_inline_role_policy.json
  }
}

data "aws_iam_policy_document" "firehose_assume_role_policy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "firehose_inline_role_policy" {
  statement {
    sid    = "AllowS3"
    effect = "Allow"
    actions = [
      "s3:AbortMultipartUpload",
      "s3:GetBucketLocation",
      "s3:GetObject",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
      "s3:PutObject",
      "s3:PutObjectAcl"
    ]
    #tfsec:ignore:aws-iam-no-policy-wildcards
    resources = [
      aws_s3_bucket.this.arn,
      "${aws_s3_bucket.this.arn}/*"
    ]
  }

  statement {
    sid    = "AllowKMS"
    effect = "Allow"
    actions = [
      "kms:DescribeKey",
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:ReEncryptFrom",
      "kms:ReEncryptTo"
    ]
    resources = [aws_kms_key.s3_bucket.arn]
  }
}
