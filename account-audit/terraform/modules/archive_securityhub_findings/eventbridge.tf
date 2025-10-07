# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

data "aws_cloudwatch_event_bus" "this" {
  name = "default"
}

resource "aws_cloudwatch_event_rule" "this" {
  name        = "securityhub_archive"
  description = "Stream all Security Hub Finding events to Kinesis Firehose"

  event_pattern = jsonencode({
    source      = ["aws.securityhub"]
    detail-type = ["Security Hub Findings - Imported"]
  })
}

resource "aws_cloudwatch_event_target" "this" {
  rule     = aws_cloudwatch_event_rule.this.name
  arn      = aws_kinesis_firehose_delivery_stream.this.arn
  role_arn = aws_iam_role.event_role.arn
}

resource "aws_cloudwatch_event_archive" "this" {
  name             = "securityhub_archive"
  description      = "Store SecurityHub findings EventBus for 90 days"
  event_source_arn = data.aws_cloudwatch_event_bus.this.arn
  retention_days   = 90

  event_pattern = jsonencode({
    source      = ["aws.securityhub"]
    detail-type = ["Security Hub Findings - Imported"]
  })
}
