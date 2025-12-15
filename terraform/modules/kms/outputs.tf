# =============================================================================
# KMS MODULE - OUTPUTS
# =============================================================================

output "rds_key_id" {
  description = "ID of the RDS KMS key"
  value       = var.enable_rds_key ? aws_kms_key.rds[0].key_id : null
}

output "rds_key_arn" {
  description = "ARN of the RDS KMS key"
  value       = var.enable_rds_key ? aws_kms_key.rds[0].arn : null
}

output "s3_key_id" {
  description = "ID of the S3 KMS key"
  value       = var.enable_s3_key ? aws_kms_key.s3[0].key_id : null
}

output "s3_key_arn" {
  description = "ARN of the S3 KMS key"
  value       = var.enable_s3_key ? aws_kms_key.s3[0].arn : null
}

output "ebs_key_id" {
  description = "ID of the EBS KMS key"
  value       = var.enable_ebs_key ? aws_kms_key.ebs[0].key_id : null
}

output "ebs_key_arn" {
  description = "ARN of the EBS KMS key"
  value       = var.enable_ebs_key ? aws_kms_key.ebs[0].arn : null
}

output "secrets_key_id" {
  description = "ID of the Secrets Manager KMS key"
  value       = var.enable_secrets_key ? aws_kms_key.secrets[0].key_id : null
}

output "secrets_key_arn" {
  description = "ARN of the Secrets Manager KMS key"
  value       = var.enable_secrets_key ? aws_kms_key.secrets[0].arn : null
}

output "elasticache_key_id" {
  description = "ID of the ElastiCache KMS key"
  value       = var.enable_elasticache_key ? aws_kms_key.elasticache[0].key_id : null
}

output "elasticache_key_arn" {
  description = "ARN of the ElastiCache KMS key"
  value       = var.enable_elasticache_key ? aws_kms_key.elasticache[0].arn : null
}
