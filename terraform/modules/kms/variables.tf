# =============================================================================
# KMS MODULE - VARIABLES
# =============================================================================

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "enable_rds_key" {
  description = "Create KMS key for RDS"
  type        = bool
  default     = true
}

variable "enable_s3_key" {
  description = "Create KMS key for S3"
  type        = bool
  default     = true
}

variable "enable_ebs_key" {
  description = "Create KMS key for EBS"
  type        = bool
  default     = true
}

variable "enable_secrets_key" {
  description = "Create KMS key for Secrets Manager"
  type        = bool
  default     = true
}

variable "enable_elasticache_key" {
  description = "Create KMS key for ElastiCache"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
