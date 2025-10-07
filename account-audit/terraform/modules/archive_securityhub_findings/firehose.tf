# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

resource "aws_kinesis_firehose_delivery_stream" "this" {
  name        = "securityhub_archive"
  destination = "extended_s3"

  server_side_encryption {
    enabled  = true
    key_type = "CUSTOMER_MANAGED_CMK"
    key_arn  = aws_kms_key.kinesis_firehose.arn
  }

  extended_s3_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    bucket_arn         = aws_s3_bucket.this.arn
    prefix             = "${data.aws_organizations_organization.current.id}/AWSLogs/${data.aws_caller_identity.current.account_id}/SecurityHub/"
    buffering_size     = 5
    buffering_interval = 60
    compression_format = "UNCOMPRESSED"
    kms_key_arn        = aws_kms_key.s3_bucket.arn
  }

  depends_on = [
    aws_kms_key_policy.kinesis_firehose,
    aws_kms_key_policy.s3_bucket
  ]
}
