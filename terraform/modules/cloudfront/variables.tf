# =============================================================================
# CLOUDFRONT MODULE - VARIABLES
# =============================================================================

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "domain_name" {
  description = "Primary domain name"
  type        = string
}

variable "aliases" {
  description = "List of domain aliases"
  type        = list(string)
  default     = []
}

variable "origin_domain_name" {
  description = "Origin domain name (Route53 failover record)"
  type        = string
}

variable "acm_certificate_arn" {
  description = "ARN of ACM certificate (must be in us-east-1)"
  type        = string
}

variable "enable_logging" {
  description = "Enable access logging"
  type        = bool
  default     = true
}

variable "log_bucket" {
  description = "S3 bucket for access logs"
  type        = string
  default     = ""
}

variable "log_prefix" {
  description = "Prefix for log files"
  type        = string
  default     = "cloudfront/"
}

variable "web_acl_id" {
  description = "WAF Web ACL ID"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
