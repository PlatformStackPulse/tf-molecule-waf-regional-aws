module "ip_set" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-wafv2-ip-set-aws.git?ref=v1.0.0"

  enabled   = module.this.enabled
  namespace = var.namespace
  name      = "${var.name}-ipset"
  stage     = var.stage
  tags      = var.tags

  scope              = "REGIONAL"
  ip_address_version = "IPV4"
  addresses          = var.ip_allowlist
}

module "rule_group" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-wafv2-rule-group-aws.git?ref=v1.0.0"

  enabled   = module.this.enabled
  namespace = var.namespace
  name      = "${var.name}-rules"
  stage     = var.stage
  tags      = var.tags

  scope    = "REGIONAL"
  capacity = var.rule_group_capacity
  rules    = var.custom_rules

  visibility_config = {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.name}-rule-group"
    sampled_requests_enabled   = true
  }
}

module "web_acl" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-wafv2-web-acl-aws.git?ref=v1.0.0"

  enabled   = module.this.enabled
  namespace = var.namespace
  name      = var.name
  stage     = var.stage
  tags      = var.tags

  scope          = "REGIONAL"
  default_action = var.default_action
  rules          = var.web_acl_rules

  visibility_config = {
    cloudwatch_metrics_enabled = true
    metric_name                = var.name
    sampled_requests_enabled   = true
  }
}

module "web_acl_association" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-wafv2-web-acl-association-aws.git?ref=v1.0.0"

  for_each = toset(var.resource_arns)

  enabled   = module.this.enabled
  namespace = var.namespace
  name      = "${var.name}-assoc"
  stage     = var.stage
  tags      = var.tags

  web_acl_arn  = module.web_acl.arn
  resource_arn = each.value
}

module "web_acl_logging" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-wafv2-web-acl-logging-aws.git?ref=v1.0.0"

  count = var.logging_destination_arn != null ? 1 : 0

  enabled   = module.this.enabled
  namespace = var.namespace
  name      = "${var.name}-logging"
  stage     = var.stage
  tags      = var.tags

  resource_arn            = module.web_acl.arn
  log_destination_configs = [var.logging_destination_arn]

  redacted_fields = var.logging_redacted_fields
}
