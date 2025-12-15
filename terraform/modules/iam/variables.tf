# =============================================================================
# IAM MODULE - VARIABLES
# =============================================================================

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "eks_oidc_provider_arn" {
  description = "ARN of EKS OIDC provider"
  type        = string
}

variable "eks_oidc_provider_url" {
  description = "URL of EKS OIDC provider"
  type        = string
}

variable "s3_bucket_arns" {
  description = "ARNs of S3 buckets for access"
  type        = list(string)
  default     = []
}

variable "kms_key_arns" {
  description = "ARNs of KMS keys for access"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
