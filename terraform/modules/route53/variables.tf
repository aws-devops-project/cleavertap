# =============================================================================
# ROUTE53 MODULE - VARIABLES
# =============================================================================

variable "domain_name" {
  description = "Domain name for the hosted zone"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "primary_alb_dns_name" {
  description = "DNS name of primary region ALB"
  type        = string
}

variable "primary_alb_zone_id" {
  description = "Zone ID of primary region ALB"
  type        = string
}

variable "primary_region" {
  description = "Primary AWS region"
  type        = string
}

variable "dr_alb_dns_name" {
  description = "DNS name of DR region ALB"
  type        = string
}

variable "dr_alb_zone_id" {
  description = "Zone ID of DR region ALB"
  type        = string
}

variable "dr_region" {
  description = "DR AWS region"
  type        = string
}

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/health"
}

variable "cloudfront_domain_name" {
  description = "Domain name of CloudFront distribution"
  type        = string
}

variable "cloudfront_zone_id" {
  description = "Hosted zone ID of CloudFront distribution"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
