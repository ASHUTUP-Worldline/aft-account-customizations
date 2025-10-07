# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# logging AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

#tfsec:ignore:aws-s3-enable-bucket-logging tfsec:ignore:aws-s3-encryption-customer-key
resource "aws_s3_bucket" "logging" {
  #checkov:skip=CKV_AWS_144:Cross region replication is not required for this bucket
  #checkov:skip=CKV_AWS_145:KMS CMK is not supported for an Access Logs bucket
  #checkov:skip=CKV2_AWS_62:Notifications are not required for this bucket
  bucket        = "elb-accesslogs-logging-${data.aws_caller_identity.current.account_id}-${data.aws_region.region1.name}"
  force_destroy = true
}

resource "aws_s3_bucket_intelligent_tiering_configuration" "logging" {
  bucket = aws_s3_bucket.logging.id
  name   = "Default"
  status = "Enabled"

  tiering {
    access_tier = "ARCHIVE_ACCESS"
    days        = 90
  }
  tiering {
    access_tier = "DEEP_ARCHIVE_ACCESS"
    days        = 180
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logging" {
  bucket = aws_s3_bucket.logging.id

  rule {
    id     = "SwitchToIntelligentTiering"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 31
    }

    expiration {
      days = 365
    }

    transition {
      days          = 31
      storage_class = "INTELLIGENT_TIERING"
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    noncurrent_version_transition {
      noncurrent_days = 31
      storage_class   = "INTELLIGENT_TIERING"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "logging" {
  bucket = aws_s3_bucket.logging.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

#tfsec:ignore:aws-s3-encryption-customer-key
resource "aws_s3_bucket_server_side_encryption_configuration" "logging" {
  bucket = aws_s3_bucket.logging.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_versioning" "logging" {
  bucket = aws_s3_bucket.logging.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_policy" "logging" {
  bucket = aws_s3_bucket.logging.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "S3ServerAccessLogsPolicy"
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.logging.arn}/*"

        Principal = {
          Service = "logging.s3.amazonaws.com"
        }

        Condition = {
          "ArnLike" = {
            "aws:SourceArn" : aws_s3_bucket.this.arn
          }
          "StringEquals" = {
            "aws:SourceAccount" : data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}
