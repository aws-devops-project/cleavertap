# =============================================================================
# TERRAFORM VARIABLES
# =============================================================================
# Production-ready variable definitions for CleverTap infrastructure
# =============================================================================

# -----------------------------------------------------------------------------
# GENERAL CONFIGURATION
# -----------------------------------------------------------------------------

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
  default     = "clevertap"
}

variable "environment" {
  description = "Environment name (e.g., prod, staging, dev)"
  type        = string
  default     = "prod"

  validation {
    condition     = contains(["prod", "staging", "dev"], var.environment)
    error_message = "Environment must be one of: prod, staging, dev."
  }
}

variable "owner" {
  description = "Owner of the infrastructure resources"
  type        = string
  default     = "platform-team"
}

variable "cost_center" {
  description = "Cost center for billing purposes"
  type        = string
  default     = "engineering"
}

# -----------------------------------------------------------------------------
# REGION CONFIGURATION
# -----------------------------------------------------------------------------

variable "primary_region" {
  description = "Primary AWS region (Mumbai)"
  type        = string
  default     = "ap-south-1"
}

variable "dr_region" {
  description = "Disaster Recovery AWS region (Hyderabad)"
  type        = string
  default     = "ap-south-2"
}

# -----------------------------------------------------------------------------
# NETWORKING - PRIMARY REGION
# -----------------------------------------------------------------------------

variable "primary_vpc_cidr" {
  description = "CIDR block for primary VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "primary_public_subnet_cidrs" {
  description = "CIDR blocks for primary public subnets (2 subnets)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "primary_private_subnet_cidrs" {
  description = "CIDR blocks for primary private subnets (4 subnets)"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
}

# -----------------------------------------------------------------------------
# NETWORKING - DR REGION
# -----------------------------------------------------------------------------

variable "dr_vpc_cidr" {
  description = "CIDR block for DR VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "dr_public_subnet_cidrs" {
  description = "CIDR blocks for DR public subnets (2 subnets)"
  type        = list(string)
  default     = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "dr_private_subnet_cidrs" {
  description = "CIDR blocks for DR private subnets (4 subnets)"
  type        = list(string)
  default     = ["10.1.10.0/24", "10.1.11.0/24", "10.1.12.0/24", "10.1.13.0/24"]
}

# -----------------------------------------------------------------------------
# EKS CONFIGURATION - PRIMARY REGION
# -----------------------------------------------------------------------------

variable "eks_cluster_version" {
  description = "Kubernetes version for EKS cluster"
  type        = string
  default     = "1.28"
}

variable "eks_node_instance_types" {
  description = "EC2 instance types for EKS worker nodes"
  type        = list(string)
  default     = ["m5.large", "m5.xlarge"]
}

variable "eks_node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 3
}

variable "eks_node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 2
}

variable "eks_node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 10
}

variable "eks_node_disk_size" {
  description = "Disk size in GB for worker nodes"
  type        = number
  default     = 100
}

# -----------------------------------------------------------------------------
# EKS CONFIGURATION - DR REGION (Warm Standby)
# -----------------------------------------------------------------------------

variable "eks_dr_node_desired_size" {
  description = "Desired number of worker nodes in DR (reduced for cost)"
  type        = number
  default     = 1
}

variable "eks_dr_node_min_size" {
  description = "Minimum number of worker nodes in DR"
  type        = number
  default     = 1
}

# -----------------------------------------------------------------------------
# RDS CONFIGURATION
# -----------------------------------------------------------------------------

variable "rds_engine" {
  description = "RDS database engine"
  type        = string
  default     = "postgres"
}

variable "rds_engine_version" {
  description = "RDS database engine version"
  type        = string
  default     = "15.4"
}

variable "rds_instance_class" {
  description = "RDS instance class for primary region"
  type        = string
  default     = "db.r6g.large"
}

variable "rds_dr_instance_class" {
  description = "RDS instance class for DR region (read replica)"
  type        = string
  default     = "db.r6g.large"
}

variable "rds_allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 100
}

variable "rds_max_allocated_storage" {
  description = "Maximum allocated storage in GB for autoscaling"
  type        = number
  default     = 500
}

variable "rds_database_name" {
  description = "Name of the database to create"
  type        = string
  default     = "clevertap"
}

variable "rds_backup_retention_period" {
  description = "Number of days to retain backups"
  type        = number
  default     = 30
}

variable "rds_backup_window" {
  description = "Preferred backup window (UTC)"
  type        = string
  default     = "03:00-04:00"
}

variable "rds_maintenance_window" {
  description = "Preferred maintenance window (UTC)"
  type        = string
  default     = "sun:04:00-sun:05:00"
}

# -----------------------------------------------------------------------------
# ELASTICACHE CONFIGURATION
# -----------------------------------------------------------------------------

variable "elasticache_node_type" {
  description = "ElastiCache node type for primary region"
  type        = string
  default     = "cache.r6g.large"
}

variable "elasticache_num_cache_clusters" {
  description = "Number of cache clusters (nodes) for primary region"
  type        = number
  default     = 3
}

variable "elasticache_dr_node_type" {
  description = "ElastiCache node type for DR region"
  type        = string
  default     = "cache.r6g.large"
}

variable "elasticache_dr_num_cache_clusters" {
  description = "Number of cache clusters (nodes) for DR region"
  type        = number
  default     = 2
}

variable "elasticache_parameter_group_family" {
  description = "ElastiCache parameter group family"
  type        = string
  default     = "redis7"
}

variable "elasticache_engine_version" {
  description = "ElastiCache Redis engine version"
  type        = string
  default     = "7.0"
}

# -----------------------------------------------------------------------------
# DOMAIN & SSL CONFIGURATION
# -----------------------------------------------------------------------------

variable "domain_name" {
  description = "Primary domain name for the application"
  type        = string
  # No default - must be provided
}

# -----------------------------------------------------------------------------
# HEALTH CHECK CONFIGURATION
# -----------------------------------------------------------------------------

variable "health_check_path" {
  description = "Health check path for load balancer and Route53"
  type        = string
  default     = "/health"
}

variable "health_check_interval" {
  description = "Health check interval in seconds"
  type        = number
  default     = 30
}

# -----------------------------------------------------------------------------
# LOGGING CONFIGURATION
# -----------------------------------------------------------------------------

variable "log_retention_days" {
  description = "Number of days to retain logs"
  type        = number
  default     = 90
}

# -----------------------------------------------------------------------------
# TAGS
# -----------------------------------------------------------------------------

variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
