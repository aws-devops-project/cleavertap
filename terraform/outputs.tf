# =============================================================================
# TERRAFORM OUTPUTS
# =============================================================================
# Critical outputs for integration, debugging, and operational use
# =============================================================================

# -----------------------------------------------------------------------------
# VPC OUTPUTS - PRIMARY REGION
# -----------------------------------------------------------------------------

output "primary_vpc_id" {
  description = "ID of the primary VPC"
  value       = module.vpc_primary.vpc_id
}

output "primary_vpc_cidr" {
  description = "CIDR block of the primary VPC"
  value       = module.vpc_primary.vpc_cidr
}

output "primary_public_subnet_ids" {
  description = "IDs of public subnets in primary region"
  value       = module.vpc_primary.public_subnet_ids
}

output "primary_private_subnet_ids" {
  description = "IDs of private subnets in primary region"
  value       = module.vpc_primary.private_subnet_ids
}

# -----------------------------------------------------------------------------
# VPC OUTPUTS - DR REGION
# -----------------------------------------------------------------------------

output "dr_vpc_id" {
  description = "ID of the DR VPC"
  value       = module.vpc_dr.vpc_id
}

output "dr_vpc_cidr" {
  description = "CIDR block of the DR VPC"
  value       = module.vpc_dr.vpc_cidr
}

output "dr_public_subnet_ids" {
  description = "IDs of public subnets in DR region"
  value       = module.vpc_dr.public_subnet_ids
}

output "dr_private_subnet_ids" {
  description = "IDs of private subnets in DR region"
  value       = module.vpc_dr.private_subnet_ids
}

# -----------------------------------------------------------------------------
# EKS OUTPUTS - PRIMARY REGION
# -----------------------------------------------------------------------------

output "primary_eks_cluster_name" {
  description = "Name of the primary EKS cluster"
  value       = module.eks_primary.cluster_name
}

output "primary_eks_cluster_endpoint" {
  description = "Endpoint of the primary EKS cluster"
  value       = module.eks_primary.cluster_endpoint
  sensitive   = true
}

output "primary_eks_cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data for the primary EKS cluster"
  value       = module.eks_primary.cluster_certificate_authority_data
  sensitive   = true
}

output "primary_eks_oidc_provider_arn" {
  description = "ARN of the OIDC provider for IRSA in primary cluster"
  value       = module.eks_primary.oidc_provider_arn
}

output "primary_eks_node_security_group_id" {
  description = "Security group ID for primary EKS worker nodes"
  value       = module.eks_primary.node_security_group_id
}

# -----------------------------------------------------------------------------
# EKS OUTPUTS - DR REGION
# -----------------------------------------------------------------------------

output "dr_eks_cluster_name" {
  description = "Name of the DR EKS cluster"
  value       = module.eks_dr.cluster_name
}

output "dr_eks_cluster_endpoint" {
  description = "Endpoint of the DR EKS cluster"
  value       = module.eks_dr.cluster_endpoint
  sensitive   = true
}

# -----------------------------------------------------------------------------
# ALB OUTPUTS
# -----------------------------------------------------------------------------

output "primary_alb_dns_name" {
  description = "DNS name of the primary ALB"
  value       = module.alb_primary.alb_dns_name
}

output "primary_alb_arn" {
  description = "ARN of the primary ALB"
  value       = module.alb_primary.alb_arn
}

output "dr_alb_dns_name" {
  description = "DNS name of the DR ALB"
  value       = module.alb_dr.alb_dns_name
}

output "dr_alb_arn" {
  description = "ARN of the DR ALB"
  value       = module.alb_dr.alb_arn
}

# -----------------------------------------------------------------------------
# RDS OUTPUTS
# -----------------------------------------------------------------------------

output "primary_rds_endpoint" {
  description = "Endpoint of the primary RDS instance"
  value       = module.rds_primary.db_endpoint
  sensitive   = true
}

output "primary_rds_port" {
  description = "Port of the primary RDS instance"
  value       = module.rds_primary.db_port
}

output "primary_rds_database_name" {
  description = "Name of the primary database"
  value       = module.rds_primary.db_name
}

output "dr_rds_endpoint" {
  description = "Endpoint of the DR RDS read replica"
  value       = module.rds_dr.db_endpoint
  sensitive   = true
}

# -----------------------------------------------------------------------------
# ELASTICACHE OUTPUTS
# -----------------------------------------------------------------------------

output "primary_redis_endpoint" {
  description = "Primary endpoint of ElastiCache Redis cluster"
  value       = module.elasticache_primary.primary_endpoint
  sensitive   = true
}

output "primary_redis_port" {
  description = "Port of the primary ElastiCache Redis cluster"
  value       = module.elasticache_primary.port
}

output "dr_redis_endpoint" {
  description = "Primary endpoint of DR ElastiCache Redis cluster"
  value       = module.elasticache_dr.primary_endpoint
  sensitive   = true
}

# -----------------------------------------------------------------------------
# S3 OUTPUTS
# -----------------------------------------------------------------------------

output "primary_s3_bucket_name" {
  description = "Name of the primary S3 bucket"
  value       = module.s3_primary.bucket_id
}

output "primary_s3_bucket_arn" {
  description = "ARN of the primary S3 bucket"
  value       = module.s3_primary.bucket_arn
}

output "dr_s3_bucket_name" {
  description = "Name of the DR S3 bucket"
  value       = module.s3_dr.bucket_id
}

output "dr_s3_bucket_arn" {
  description = "ARN of the DR S3 bucket"
  value       = module.s3_dr.bucket_arn
}

# -----------------------------------------------------------------------------
# ROUTE53 OUTPUTS
# -----------------------------------------------------------------------------

output "route53_zone_id" {
  description = "ID of the Route53 hosted zone"
  value       = module.route53.zone_id
}

output "route53_name_servers" {
  description = "Name servers for the Route53 hosted zone"
  value       = module.route53.name_servers
}

output "application_url" {
  description = "Primary application URL"
  value       = "https://${var.domain_name}"
}

# -----------------------------------------------------------------------------
# CLOUDFRONT OUTPUTS
# -----------------------------------------------------------------------------

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution"
  value       = module.cloudfront.distribution_id
}

output "cloudfront_distribution_domain" {
  description = "Domain name of the CloudFront distribution"
  value       = module.cloudfront.distribution_domain_name
}

# -----------------------------------------------------------------------------
# LAMBDA OUTPUTS
# -----------------------------------------------------------------------------

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = module.lambda.function_arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = module.lambda.function_name
}

# -----------------------------------------------------------------------------
# KMS OUTPUTS
# -----------------------------------------------------------------------------

output "primary_kms_rds_key_arn" {
  description = "ARN of the KMS key for RDS encryption in primary region"
  value       = module.kms_primary.rds_key_arn
}

output "primary_kms_s3_key_arn" {
  description = "ARN of the KMS key for S3 encryption in primary region"
  value       = module.kms_primary.s3_key_arn
}

# -----------------------------------------------------------------------------
# SECRETS MANAGER OUTPUTS
# -----------------------------------------------------------------------------

output "rds_credentials_secret_arn" {
  description = "ARN of the Secrets Manager secret for RDS credentials"
  value       = aws_secretsmanager_secret.rds_credentials.arn
}

output "redis_auth_token_secret_arn" {
  description = "ARN of the Secrets Manager secret for Redis auth token"
  value       = aws_secretsmanager_secret.redis_auth_token.arn
}

# -----------------------------------------------------------------------------
# IAM OUTPUTS
# -----------------------------------------------------------------------------

output "eks_cluster_autoscaler_role_arn" {
  description = "ARN of the IAM role for EKS Cluster Autoscaler"
  value       = module.iam.cluster_autoscaler_role_arn
}

output "eks_alb_controller_role_arn" {
  description = "ARN of the IAM role for AWS Load Balancer Controller"
  value       = module.iam.alb_controller_role_arn
}

output "lambda_execution_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = module.iam.lambda_execution_role_arn
}

# -----------------------------------------------------------------------------
# KUBECONFIG COMMAND
# -----------------------------------------------------------------------------

output "configure_kubectl_primary" {
  description = "Command to configure kubectl for primary EKS cluster"
  value       = "aws eks update-kubeconfig --region ${var.primary_region} --name ${module.eks_primary.cluster_name}"
}

output "configure_kubectl_dr" {
  description = "Command to configure kubectl for DR EKS cluster"
  value       = "aws eks update-kubeconfig --region ${var.dr_region} --name ${module.eks_dr.cluster_name}"
}

# -----------------------------------------------------------------------------
# ECR OUTPUTS
# -----------------------------------------------------------------------------

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = module.eks_primary.ecr_repository_url
}
