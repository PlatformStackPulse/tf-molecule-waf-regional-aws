# Unit Tests for tf-molecule-waf-regional-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:   terraform test -test-directory=tests/unit
# Verbose:    terraform test -test-directory=tests/unit -verbose
#
# Assertions target values that are KNOWN at plan time (tf-label id,
# resource counts, and input pass-throughs). Computed ARNs/IDs from the
# composed atoms are unknown under a mock provider, so they are not asserted.

mock_provider "aws" {}

variables {
  # tf-label identity
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Module inputs (valid sample values)
  default_action     = "allow"
  ip_address_version = "IPV4"
  ip_addresses       = ["10.0.0.0/24", "192.168.1.0/24"]
  resource_arns = [
    "arn:aws:elasticloadbalancing:eu-west-1:123456789012:loadbalancer/app/example/50dc6c495c0c9188"
  ]
  web_acl_rules = []
}

# ---------------------------------------------------------------------------
# Test: module plans cleanly when enabled and composes the expected atoms
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  # The tf-label id composes deterministically at plan time.
  assert {
    condition     = module.this.id == "eg-test-thing"
    error_message = "tf-label id should compose to 'eg-test-thing' from namespace/stage/name."
  }

  # Regex pattern set is skipped when no patterns are supplied (count = 0).
  assert {
    condition     = length(module.regex_pattern_set) == 0
    error_message = "regex_pattern_set should not be created when regex_patterns is empty."
  }

  # Custom rule group is skipped when capacity is 0 (default), so the
  # rule_group_arn output falls back to "" via try(...).
  assert {
    condition     = output.rule_group_arn == ""
    error_message = "rule_group_arn should be empty string when custom_rule_group_capacity is 0."
  }

  # One Web ACL association per resource ARN.
  assert {
    condition     = length(module.web_acl_association) == 1
    error_message = "Exactly one web_acl_association should be planned for one resource ARN."
  }
}

# ---------------------------------------------------------------------------
# Test: disabling the module creates nothing
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled       = false
    resource_arns = []
  }

  assert {
    condition     = module.this.enabled == false
    error_message = "Context enabled flag should propagate as false when enabled = false."
  }

  # With enabled = false the tf-label id collapses to empty.
  assert {
    condition     = module.this.id == ""
    error_message = "tf-label id should be empty when the module is disabled."
  }

  # No Web ACL associations should be planned when there are no resource ARNs.
  assert {
    condition     = length(module.web_acl_association) == 0
    error_message = "No web_acl_association should be planned when resource_arns is empty."
  }
}
