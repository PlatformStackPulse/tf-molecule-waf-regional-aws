variable "ip_allowlist" {
  description = "List of CIDR blocks to allow in the IP set"
  type        = list(string)
  default     = []
}

variable "rule_group_capacity" {
  description = "WCU capacity for the custom rule group"
  type        = number
  default     = 100
}

variable "custom_rules" {
  description = "List of custom WAF rules for the rule group"
  type        = any
  default     = []
}

variable "default_action" {
  description = "Default action for the Web ACL (allow or block)"
  type        = string
  default     = "allow"
}

variable "web_acl_rules" {
  description = "List of rules for the Web ACL"
  type        = any
  default     = []
}

variable "resource_arns" {
  description = "List of resource ARNs to associate with the Web ACL (ALB, API Gateway, etc.)"
  type        = list(string)
}

variable "logging_destination_arn" {
  description = "ARN of the logging destination (Kinesis Firehose, CloudWatch Log Group, or S3 bucket). Set to null to disable logging."
  type        = string
  default     = null
}

variable "logging_redacted_fields" {
  description = "Fields to redact from WAF logs"
  type        = any
  default     = []
}
