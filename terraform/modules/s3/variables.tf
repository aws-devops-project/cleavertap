# =============================================================================
# S3 MODULE - VARIABLES
# =============================================================================

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
}

variable "enable_versioning" {
  description = "Enable versioning"
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "ARN of KMS key for encryption"
  type        = string
  default     = ""
}

variable "is_logs_bucket" {
  description = "Whether this is a logs bucket"
  type        = bool
  default     = false
}

variable "enable_replication" {
  description = "Enable cross-region replication"
  type        = bool
  default     = false
}

variable "replication_bucket_arn" {
  description = "ARN of destination bucket for replication"
  type        = string
  default     = ""
}

variable "replication_kms_key_arn" {
  description = "ARN of KMS key in destination region"
  type        = string
  default     = ""
}

variable "enable_lifecycle_rules" {
  description = "Enable lifecycle rules"
  type        = bool
  default     = false
}

variable "lifecycle_rules" {
  description = "Lifecycle rules configuration"
  type        = list(any)
  default     = []
}

variable "enable_notifications" {
  description = "Enable S3 event notifications"
  type        = bool
  default     = false
}

variable "lambda_function_arn" {
  description = "ARN of Lambda function for notifications"
  type        = string
  default     = ""
}

variable "notification_prefix" {
  description = "Prefix filter for notifications"
  type        = string
  default     = ""
}

variable "notification_suffix" {
  description = "Suffix filter for notifications"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
