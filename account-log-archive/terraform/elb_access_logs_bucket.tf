# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

module "elb_access_logs_bucket" {
  source = "./modules/elb_access_logs_bucket"

  providers = {
    aws.aft-management = aws.aft-management
    aws.region1        = aws.region1
    aws.region2        = aws.region2
  }
}
