# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

resource "aws_s3_bucket" "this" {
  #checkov:skip=CKV_AWS_144:Cross region replication is not required for this bucket
  #checkov:skip=CKV2_AWS_62:Notifications are not required for this bucket
  bucket        = "elb-accesslogs-${data.aws_caller_identity.current.account_id}-${data.aws_region.region1.name}"
  force_destroy = true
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
}

resource "aws_s3_bucket_logging" "this" {
  bucket        = aws_s3_bucket.this.id
  target_bucket = aws_s3_bucket.logging.id
  target_prefix = "${data.aws_organizations_organization.current.id}/AWSLogs/${data.aws_caller_identity.current.account_id}/AccessLogs/ELB/"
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
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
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
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "EnableELBAccessLogsService"
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.this.arn}/*"
        Principal = {
          Service = [
            "logdelivery.elasticloadbalancing.amazonaws.com",
            "delivery.logs.amazonaws.com"
          ]
        }
      },
      {
        Sid      = "EnableELBAccessLogsRole"
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.this.arn}/*"
        Principal = {
          AWS = [
            "arn:aws:iam::${local.lb_access_account_ids[data.aws_region.region1.name]}:root",
            "arn:aws:iam::${local.lb_access_account_ids[data.aws_region.region2.name]}:root"
          ]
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
}
