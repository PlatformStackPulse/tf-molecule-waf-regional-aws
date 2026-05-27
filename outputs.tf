output "web_acl_arn" {
  description = "ARN of the WAF Web ACL"
  value       = module.web_acl.arn
}

output "web_acl_id" {
  description = "ID of the WAF Web ACL"
  value       = module.web_acl.id
}

output "ip_set_arn" {
  description = "ARN of the WAF IP set"
  value       = module.ip_set.arn
}

output "rule_group_arn" {
  description = "ARN of the WAF rule group"
  value       = module.rule_group.arn
}
