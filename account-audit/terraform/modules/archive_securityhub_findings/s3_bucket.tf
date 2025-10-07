# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

resource "aws_s3_bucket" "this" {
  #checkov:skip=CKV_AWS_144:Cross region replication is not required for this bucket
  #checkov:skip=CKV2_AWS_62:Notifications are not required for this bucket
  bucket        = "securityhub-archive-${var.log_archive_account_id}-${data.aws_region.current.name}"
  force_destroy = true

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_intelligent_tiering_configuration" "this" {
  bucket = aws_s3_bucket.this.id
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

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id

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

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_logging" "this" {
  bucket        = aws_s3_bucket.this.id
  target_bucket = aws_s3_bucket.logging.id
  target_prefix = "${data.aws_organizations_organization.current.id}/AWSLogs/${data.aws_caller_identity.current.account_id}/AccessLogs/SecurityHub/"

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_object_lock_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    default_retention {
      mode = "GOVERNANCE"
      days = 30
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.s3_bucket.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = "Enabled"
  }

  provider = aws.ct-log-archive
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableFirehose"
        Effect = "Allow"
        Action = "s3:PutObject"
        Resource = [
          aws_s3_bucket.this.arn,
          "${aws_s3_bucket.this.arn}/*"
        ]

        Principal = {
          AWS = [aws_iam_role.firehose_role.arn]
        }
      },
      {
        Sid       = "DenyObjectsThatAreNotSSEKMSWithSpecificKey"
        Effect    = "Deny"
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.this.arn}/*"
        Principal = "*"
        Condition = {
          "ArnNotEqualsIfExists" = {
            "s3:x-amz-server-side-encryption-aws-kms-key-id" = aws_kms_key.s3_bucket.arn
          }
        }
      },
      {
        Sid       = "RestrictToTLSRequestsOnly"
        Effect    = "Deny"
        Action    = "s3:*"
        Resource  = [aws_s3_bucket.this.arn, "${aws_s3_bucket.this.arn}/*"]
        Principal = "*"
        Condition = {
          "Bool" = {
            "aws:SecureTransport" = false
          }
        }
      }
    ]
  })

  provider = aws.ct-log-archive
}
