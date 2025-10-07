# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

variable "email_subscription_targets" {
  description = "Provide a list of email address to subscribe to the ct-security-notificatons SNS topic by default"
  type = list(object({
    protocol = string
    endpoint = string
  }))
  default = []
}
