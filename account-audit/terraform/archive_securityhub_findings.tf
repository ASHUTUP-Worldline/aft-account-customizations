# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

module "archive_securityhub_findings" {
  source                 = "./modules/archive_securityhub_findings"
  log_archive_account_id = local.log_archive_account_id

  providers = {
    aws.ct-management  = aws.ct-management
    aws.ct-log-archive = aws.ct-log-archive
  }
}
