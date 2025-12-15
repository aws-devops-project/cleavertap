# =============================================================================
# CLEVERTAP MULTI-REGION AWS INFRASTRUCTURE
# =============================================================================
# Production-ready Terraform configuration for customer engagement platform
# Primary Region: ap-south-1 (Mumbai)
# DR Region: ap-south-2 (Hyderabad)
# DR Strategy: Active-Passive (Warm Standby)
# =============================================================================

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Remote backend configuration - S3 with DynamoDB state locking
  backend "s3" {
    bucket         = "clevertap-terraform-state-prod"
    key            = "infrastructure/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "clevertap-terraform-locks"
    
    # Enable versioning for state file recovery
    # KMS encryption for enhanced security
  }
}

# =============================================================================
# PROVIDER CONFIGURATIONS
# =============================================================================

# Primary Region Provider - Mumbai
provider "aws" {
  region = var.primary_region

  default_tags {
    tags = local.common_tags
  }
}

# DR Region Provider - Hyderabad
provider "aws" {
  alias  = "dr"
  region = var.dr_region

  default_tags {
    tags = local.common_tags
  }
}

# US East 1 provider for global resources (CloudFront, ACM for CloudFront)
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = local.common_tags
  }
}

# =============================================================================
# LOCAL VALUES
# =============================================================================

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
    CostCenter  = var.cost_center
    CreatedAt   = timestamp()
  }

  # AZ configurations
  primary_azs = slice(data.aws_availability_zones.primary.names, 0, 4)
  dr_azs      = slice(data.aws_availability_zones.dr.names, 0, 4)
}

# =============================================================================
# DATA SOURCES
# =============================================================================

data "aws_availability_zones" "primary" {
  state = "available"
}

data "aws_availability_zones" "dr" {
  provider = aws.dr
  state    = "available"
}

data "aws_caller_identity" "current" {}

data "aws_region" "primary" {}

data "aws_region" "dr" {
  provider = aws.dr
}

# =============================================================================
# KMS KEYS - Must be created first for encryption
# =============================================================================

module "kms_primary" {
  source = "./modules/kms"

  name_prefix  = local.name_prefix
  environment  = var.environment
  
  # Enable key policies for various services
  enable_rds_key         = true
  enable_s3_key          = true
  enable_ebs_key         = true
  enable_secrets_key     = true
  enable_elasticache_key = true

  tags = local.common_tags
}

module "kms_dr" {
  source = "./modules/kms"

  providers = {
    aws = aws.dr
  }

  name_prefix  = "${local.name_prefix}-dr"
  environment  = var.environment
  
  enable_rds_key         = true
  enable_s3_key          = true
  enable_ebs_key         = true
  enable_secrets_key     = true
  enable_elasticache_key = true

  tags = local.common_tags
}

# =============================================================================
# VPC MODULE - Primary Region
# =============================================================================

module "vpc_primary" {
  source = "./modules/vpc"

  name_prefix         = local.name_prefix
  environment         = var.environment
  region              = var.primary_region
  
  vpc_cidr            = var.primary_vpc_cidr
  availability_zones  = local.primary_azs
  
  # Subnet CIDR configurations
  public_subnet_cidrs  = var.primary_public_subnet_cidrs
  private_subnet_cidrs = var.primary_private_subnet_cidrs
  
  # NAT Gateway - Cost optimized (1 per region)
  enable_nat_gateway     = true
  single_nat_gateway     = true
  
  # VPC Flow Logs
  enable_flow_logs       = true
  flow_logs_retention    = var.log_retention_days

  tags = local.common_tags
}

# =============================================================================
# VPC MODULE - DR Region
# =============================================================================

module "vpc_dr" {
  source = "./modules/vpc"

  providers = {
    aws = aws.dr
  }

  name_prefix         = "${local.name_prefix}-dr"
  environment         = var.environment
  region              = var.dr_region
  
  vpc_cidr            = var.dr_vpc_cidr
  availability_zones  = local.dr_azs
  
  public_subnet_cidrs  = var.dr_public_subnet_cidrs
  private_subnet_cidrs = var.dr_private_subnet_cidrs
  
  enable_nat_gateway     = true
  single_nat_gateway     = true
  
  enable_flow_logs       = true
  flow_logs_retention    = var.log_retention_days

  tags = local.common_tags
}

# =============================================================================
# IAM MODULE
# =============================================================================

module "iam" {
  source = "./modules/iam"

  name_prefix    = local.name_prefix
  environment    = var.environment
  
  # EKS OIDC provider ARN for IRSA
  eks_oidc_provider_arn = module.eks_primary.oidc_provider_arn
  eks_oidc_provider_url = module.eks_primary.oidc_provider_url
  
  # S3 bucket ARNs for Lambda access
  s3_bucket_arns = [
    module.s3_primary.bucket_arn,
    module.s3_dr.bucket_arn
  ]

  # KMS key ARNs
  kms_key_arns = [
    module.kms_primary.s3_key_arn,
    module.kms_primary.secrets_key_arn
  ]

  tags = local.common_tags
}

# =============================================================================
# EKS MODULE - Primary Region
# =============================================================================

module "eks_primary" {
  source = "./modules/eks"

  depends_on = [module.vpc_primary, module.kms_primary]

  name_prefix  = local.name_prefix
  environment  = var.environment
  
  vpc_id              = module.vpc_primary.vpc_id
  private_subnet_ids  = module.vpc_primary.private_subnet_ids
  
  cluster_version     = var.eks_cluster_version
  
  # Node group configuration
  node_instance_types = var.eks_node_instance_types
  node_desired_size   = var.eks_node_desired_size
  node_min_size       = var.eks_node_min_size
  node_max_size       = var.eks_node_max_size
  node_disk_size      = var.eks_node_disk_size
  
  # Encryption
  kms_key_arn         = module.kms_primary.ebs_key_arn
  
  # Enable cluster autoscaler and other addons
  enable_cluster_autoscaler = true
  enable_alb_controller     = true
  enable_metrics_server     = true

  tags = local.common_tags
}

# =============================================================================
# EKS MODULE - DR Region (Warm Standby)
# =============================================================================

module "eks_dr" {
  source = "./modules/eks"

  providers = {
    aws = aws.dr
  }

  depends_on = [module.vpc_dr, module.kms_dr]

  name_prefix  = "${local.name_prefix}-dr"
  environment  = var.environment
  
  vpc_id              = module.vpc_dr.vpc_id
  private_subnet_ids  = module.vpc_dr.private_subnet_ids
  
  cluster_version     = var.eks_cluster_version
  
  # DR with reduced capacity (warm standby)
  node_instance_types = var.eks_node_instance_types
  node_desired_size   = var.eks_dr_node_desired_size
  node_min_size       = var.eks_dr_node_min_size
  node_max_size       = var.eks_node_max_size
  node_disk_size      = var.eks_node_disk_size
  
  kms_key_arn         = module.kms_dr.ebs_key_arn
  
  enable_cluster_autoscaler = true
  enable_alb_controller     = true
  enable_metrics_server     = true

  tags = local.common_tags
}

# =============================================================================
# ALB MODULE - Primary Region
# =============================================================================

module "alb_primary" {
  source = "./modules/alb"

  depends_on = [module.vpc_primary, module.acm_primary]

  name_prefix   = local.name_prefix
  environment   = var.environment
  
  vpc_id        = module.vpc_primary.vpc_id
  subnet_ids    = module.vpc_primary.public_subnet_ids
  
  certificate_arn = module.acm_primary.certificate_arn
  
  # Health check configuration
  health_check_path     = var.health_check_path
  health_check_interval = var.health_check_interval
  
  # Access logs
  enable_access_logs    = true
  access_logs_bucket    = module.s3_logs_primary.bucket_id

  tags = local.common_tags
}

# =============================================================================
# ALB MODULE - DR Region
# =============================================================================

module "alb_dr" {
  source = "./modules/alb"

  providers = {
    aws = aws.dr
  }

  depends_on = [module.vpc_dr, module.acm_dr]

  name_prefix   = "${local.name_prefix}-dr"
  environment   = var.environment
  
  vpc_id        = module.vpc_dr.vpc_id
  subnet_ids    = module.vpc_dr.public_subnet_ids
  
  certificate_arn = module.acm_dr.certificate_arn
  
  health_check_path     = var.health_check_path
  health_check_interval = var.health_check_interval
  
  enable_access_logs    = true
  access_logs_bucket    = module.s3_logs_dr.bucket_id

  tags = local.common_tags
}

# =============================================================================
# RDS MODULE - Primary Region (Multi-AZ)
# =============================================================================

module "rds_primary" {
  source = "./modules/rds"

  depends_on = [module.vpc_primary, module.kms_primary]

  name_prefix    = local.name_prefix
  environment    = var.environment
  
  vpc_id         = module.vpc_primary.vpc_id
  subnet_ids     = module.vpc_primary.private_subnet_ids
  
  # Database configuration
  engine                = var.rds_engine
  engine_version        = var.rds_engine_version
  instance_class        = var.rds_instance_class
  allocated_storage     = var.rds_allocated_storage
  max_allocated_storage = var.rds_max_allocated_storage
  
  database_name         = var.rds_database_name
  
  # High availability
  multi_az              = true
  
  # Encryption
  kms_key_id            = module.kms_primary.rds_key_arn
  
  # Backup configuration
  backup_retention_period = var.rds_backup_retention_period
  backup_window           = var.rds_backup_window
  maintenance_window      = var.rds_maintenance_window
  
  # Performance insights
  enable_performance_insights = true
  
  # Allowed security groups
  allowed_security_groups = [module.eks_primary.node_security_group_id]

  tags = local.common_tags
}

# =============================================================================
# RDS MODULE - DR Region (Read Replica)
# =============================================================================

module "rds_dr" {
  source = "./modules/rds"

  providers = {
    aws = aws.dr
  }

  depends_on = [module.vpc_dr, module.kms_dr, module.rds_primary]

  name_prefix    = "${local.name_prefix}-dr"
  environment    = var.environment
  
  vpc_id         = module.vpc_dr.vpc_id
  subnet_ids     = module.vpc_dr.private_subnet_ids
  
  # Read replica configuration
  is_read_replica           = true
  source_db_instance_arn    = module.rds_primary.db_instance_arn
  
  instance_class            = var.rds_dr_instance_class
  
  kms_key_id                = module.kms_dr.rds_key_arn
  
  enable_performance_insights = true
  
  allowed_security_groups   = [module.eks_dr.node_security_group_id]

  tags = local.common_tags
}

# =============================================================================
# ELASTICACHE MODULE - Primary Region
# =============================================================================

module "elasticache_primary" {
  source = "./modules/elasticache"

  depends_on = [module.vpc_primary, module.kms_primary]

  name_prefix    = local.name_prefix
  environment    = var.environment
  
  vpc_id         = module.vpc_primary.vpc_id
  subnet_ids     = module.vpc_primary.private_subnet_ids
  
  # Redis configuration
  node_type               = var.elasticache_node_type
  num_cache_clusters      = var.elasticache_num_cache_clusters
  parameter_group_family  = var.elasticache_parameter_group_family
  engine_version          = var.elasticache_engine_version
  
  # Multi-AZ enabled
  automatic_failover_enabled = true
  multi_az_enabled           = true
  
  # Encryption
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  kms_key_id                 = module.kms_primary.elasticache_key_arn
  
  # Auth
  auth_token_enabled = true
  
  # Allowed security groups
  allowed_security_groups = [module.eks_primary.node_security_group_id]

  tags = local.common_tags
}

# =============================================================================
# ELASTICACHE MODULE - DR Region
# =============================================================================

module "elasticache_dr" {
  source = "./modules/elasticache"

  providers = {
    aws = aws.dr
  }

  depends_on = [module.vpc_dr, module.kms_dr]

  name_prefix    = "${local.name_prefix}-dr"
  environment    = var.environment
  
  vpc_id         = module.vpc_dr.vpc_id
  subnet_ids     = module.vpc_dr.private_subnet_ids
  
  node_type               = var.elasticache_dr_node_type
  num_cache_clusters      = var.elasticache_dr_num_cache_clusters
  parameter_group_family  = var.elasticache_parameter_group_family
  engine_version          = var.elasticache_engine_version
  
  automatic_failover_enabled = true
  multi_az_enabled           = true
  
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  kms_key_id                 = module.kms_dr.elasticache_key_arn
  
  auth_token_enabled = true
  
  allowed_security_groups = [module.eks_dr.node_security_group_id]

  tags = local.common_tags
}

# =============================================================================
# S3 MODULE - Primary Region
# =============================================================================

module "s3_primary" {
  source = "./modules/s3"

  depends_on = [module.kms_primary]

  name_prefix    = local.name_prefix
  environment    = var.environment
  bucket_name    = "${local.name_prefix}-data-primary"
  
  # Versioning
  enable_versioning = true
  
  # Encryption
  kms_key_arn = module.kms_primary.s3_key_arn
  
  # Cross-region replication
  enable_replication     = true
  replication_bucket_arn = module.s3_dr.bucket_arn
  replication_kms_key_arn = module.kms_dr.s3_key_arn
  
  # Lifecycle rules for cost optimization
  enable_lifecycle_rules = true
  lifecycle_rules = [
    {
      id                          = "transition-to-ia"
      enabled                     = true
      transition_days             = 30
      transition_storage_class    = "STANDARD_IA"
    },
    {
      id                          = "transition-to-glacier"
      enabled                     = true
      transition_days             = 90
      transition_storage_class    = "GLACIER"
    },
    {
      id                          = "expire-old-versions"
      enabled                     = true
      noncurrent_version_expiration_days = 365
    }
  ]

  tags = local.common_tags
}

# =============================================================================
# S3 MODULE - DR Region
# =============================================================================

module "s3_dr" {
  source = "./modules/s3"

  providers = {
    aws = aws.dr
  }

  depends_on = [module.kms_dr]

  name_prefix    = "${local.name_prefix}-dr"
  environment    = var.environment
  bucket_name    = "${local.name_prefix}-data-dr"
  
  enable_versioning = true
  
  kms_key_arn = module.kms_dr.s3_key_arn
  
  # This is the replication destination, no further replication needed
  enable_replication = false
  
  enable_lifecycle_rules = true
  lifecycle_rules = [
    {
      id                          = "transition-to-ia"
      enabled                     = true
      transition_days             = 30
      transition_storage_class    = "STANDARD_IA"
    },
    {
      id                          = "transition-to-glacier"
      enabled                     = true
      transition_days             = 90
      transition_storage_class    = "GLACIER"
    }
  ]

  tags = local.common_tags
}

# =============================================================================
# S3 LOGS BUCKETS
# =============================================================================

module "s3_logs_primary" {
  source = "./modules/s3"

  name_prefix    = local.name_prefix
  environment    = var.environment
  bucket_name    = "${local.name_prefix}-logs-primary"
  
  enable_versioning = false
  is_logs_bucket    = true
  
  enable_lifecycle_rules = true
  lifecycle_rules = [
    {
      id                          = "expire-logs"
      enabled                     = true
      expiration_days             = var.log_retention_days
    }
  ]

  tags = local.common_tags
}

module "s3_logs_dr" {
  source = "./modules/s3"

  providers = {
    aws = aws.dr
  }

  name_prefix    = "${local.name_prefix}-dr"
  environment    = var.environment
  bucket_name    = "${local.name_prefix}-logs-dr"
  
  enable_versioning = false
  is_logs_bucket    = true
  
  enable_lifecycle_rules = true
  lifecycle_rules = [
    {
      id                          = "expire-logs"
      enabled                     = true
      expiration_days             = var.log_retention_days
    }
  ]

  tags = local.common_tags
}

# =============================================================================
# ACM CERTIFICATES
# =============================================================================

module "acm_primary" {
  source = "./modules/acm"

  domain_name         = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]
  
  route53_zone_id     = module.route53.zone_id
  
  tags = local.common_tags
}

module "acm_dr" {
  source = "./modules/acm"

  providers = {
    aws = aws.dr
  }

  domain_name         = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]
  
  route53_zone_id     = module.route53.zone_id
  
  tags = local.common_tags
}

# ACM certificate for CloudFront (must be in us-east-1)
module "acm_cloudfront" {
  source = "./modules/acm"

  providers = {
    aws = aws.us_east_1
  }

  domain_name         = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]
  
  route53_zone_id     = module.route53.zone_id
  
  tags = local.common_tags
}

# =============================================================================
# ROUTE53 MODULE
# =============================================================================

module "route53" {
  source = "./modules/route53"

  domain_name    = var.domain_name
  name_prefix    = local.name_prefix
  environment    = var.environment
  
  # Primary region ALB
  primary_alb_dns_name    = module.alb_primary.alb_dns_name
  primary_alb_zone_id     = module.alb_primary.alb_zone_id
  primary_region          = var.primary_region
  
  # DR region ALB
  dr_alb_dns_name         = module.alb_dr.alb_dns_name
  dr_alb_zone_id          = module.alb_dr.alb_zone_id
  dr_region               = var.dr_region
  
  # Health check configuration
  health_check_path       = var.health_check_path
  
  # CloudFront distribution
  cloudfront_domain_name  = module.cloudfront.distribution_domain_name
  cloudfront_zone_id      = module.cloudfront.distribution_hosted_zone_id

  tags = local.common_tags
}

# =============================================================================
# CLOUDFRONT MODULE
# =============================================================================

module "cloudfront" {
  source = "./modules/cloudfront"

  depends_on = [module.acm_cloudfront, module.route53]

  name_prefix    = local.name_prefix
  environment    = var.environment
  
  domain_name    = var.domain_name
  aliases        = [var.domain_name, "www.${var.domain_name}"]
  
  # Origin is the Route53 record that handles failover
  origin_domain_name = "origin.${var.domain_name}"
  
  # ACM certificate (us-east-1)
  acm_certificate_arn = module.acm_cloudfront.certificate_arn
  
  # WAF Web ACL (optional, can be added later)
  # web_acl_id = module.waf.web_acl_id
  
  # Logging
  enable_logging     = true
  log_bucket         = module.s3_logs_primary.bucket_domain_name
  log_prefix         = "cloudfront/"

  tags = local.common_tags
}

# =============================================================================
# LAMBDA MODULE
# =============================================================================

module "lambda" {
  source = "./modules/lambda"

  depends_on = [module.vpc_primary, module.kms_primary, module.iam]

  name_prefix    = local.name_prefix
  environment    = var.environment
  
  function_name  = "${local.name_prefix}-file-processor"
  description    = "Process files and store metadata in S3"
  
  # VPC configuration
  vpc_id         = module.vpc_primary.vpc_id
  subnet_ids     = module.vpc_primary.private_subnet_ids
  
  # Runtime configuration
  runtime        = "python3.11"
  handler        = "handler.lambda_handler"
  timeout        = 60
  memory_size    = 256
  
  # IAM role
  role_arn       = module.iam.lambda_execution_role_arn
  
  # Environment variables
  environment_variables = {
    S3_BUCKET     = module.s3_primary.bucket_id
    ENVIRONMENT   = var.environment
    LOG_LEVEL     = "INFO"
  }
  
  # KMS encryption
  kms_key_arn    = module.kms_primary.secrets_key_arn
  
  # CloudWatch logs
  log_retention_days = var.log_retention_days
  
  # Allowed security groups
  allowed_security_groups = [module.eks_primary.node_security_group_id]

  tags = local.common_tags
}

# =============================================================================
# SECRETS MANAGER
# =============================================================================

resource "aws_secretsmanager_secret" "rds_credentials" {
  name        = "${local.name_prefix}/rds/credentials"
  description = "RDS database credentials"
  kms_key_id  = module.kms_primary.secrets_key_arn

  tags = local.common_tags
}

resource "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id = aws_secretsmanager_secret.rds_credentials.id
  secret_string = jsonencode({
    username = module.rds_primary.db_username
    password = module.rds_primary.db_password
    host     = module.rds_primary.db_endpoint
    port     = module.rds_primary.db_port
    database = var.rds_database_name
  })
}

resource "aws_secretsmanager_secret" "redis_auth_token" {
  name        = "${local.name_prefix}/redis/auth-token"
  description = "ElastiCache Redis auth token"
  kms_key_id  = module.kms_primary.secrets_key_arn

  tags = local.common_tags
}

resource "aws_secretsmanager_secret_version" "redis_auth_token" {
  secret_id = aws_secretsmanager_secret.redis_auth_token.id
  secret_string = jsonencode({
    auth_token = module.elasticache_primary.auth_token
    endpoint   = module.elasticache_primary.primary_endpoint
    port       = module.elasticache_primary.port
  })
}

# =============================================================================
# CLOUDWATCH & CLOUDTRAIL
# =============================================================================

# CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "application" {
  name              = "/aws/${local.name_prefix}/application"
  retention_in_days = var.log_retention_days
  kms_key_id        = module.kms_primary.secrets_key_arn

  tags = local.common_tags
}

# CloudTrail for audit logging
resource "aws_cloudtrail" "main" {
  name                          = "${local.name_prefix}-trail"
  s3_bucket_name               = module.s3_logs_primary.bucket_id
  s3_key_prefix                = "cloudtrail"
  include_global_service_events = true
  is_multi_region_trail        = true
  enable_logging               = true
  
  kms_key_id = module.kms_primary.secrets_key_arn

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  tags = local.common_tags
}
