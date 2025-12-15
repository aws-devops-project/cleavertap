# CleverTap Multi-Region AWS Infrastructure

Production-ready Terraform infrastructure for a customer engagement platform with multi-region disaster recovery.

## Architecture Overview

- **Primary Region**: ap-south-1 (Mumbai)
- **DR Region**: ap-south-2 (Hyderabad)  
- **DR Strategy**: Active-Passive (Warm Standby)

### Components

| Component | Primary Region | DR Region |
|-----------|---------------|-----------|
| VPC | 4 AZs, 2 Public + 4 Private Subnets | Same |
| EKS | 3 nodes (auto-scaling to 10) | 1 node (warm standby) |
| RDS | Multi-AZ PostgreSQL | Read Replica |
| ElastiCache | 3-node Redis cluster | 2-node cluster |
| S3 | Primary bucket with CRR | Replication target |
| ALB | Internet-facing HTTPS | Internet-facing HTTPS |

## Traffic Flow

```
User → Route53 → CloudFront → Route53 (Failover) → ALB → EKS Ingress → Pods
```

## Prerequisites

1. AWS CLI configured with appropriate credentials
2. Terraform >= 1.6.0
3. kubectl
4. Domain name with Route53 hosted zone

## Quick Start

### 1. Create Backend Resources

```bash
# Create S3 bucket for state
aws s3 mb s3://clevertap-terraform-state-prod --region ap-south-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket clevertap-terraform-state-prod \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name clevertap-terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ap-south-1
```

### 2. Configure Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 3. Deploy Infrastructure

```bash
terraform init
terraform plan -var-file="environments/prod.tfvars"
terraform apply -var-file="environments/prod.tfvars"
```

### 4. Configure kubectl

```bash
aws eks update-kubeconfig --region ap-south-1 --name clevertap-prod-eks
```

### 5. Deploy Kubernetes Components

```bash
kubectl apply -f kubernetes/
```

## GitHub Actions Setup

Required secrets:
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `TF_STATE_BUCKET`
- `TF_LOCK_TABLE`
- `EKS_CLUSTER_NAME`
- `ECR_REPOSITORY_URL`

## Module Structure

```
terraform/
├── main.tf                 # Main configuration
├── variables.tf            # Variable definitions
├── outputs.tf              # Output values
├── terraform.tfvars.example
├── environments/
│   └── prod.tfvars
└── modules/
    ├── vpc/                # VPC, subnets, NAT, endpoints
    ├── eks/                # EKS cluster, node groups, addons
    ├── alb/                # Application Load Balancer
    ├── rds/                # RDS PostgreSQL
    ├── elasticache/        # ElastiCache Redis
    ├── s3/                 # S3 buckets with CRR
    ├── kms/                # KMS keys for encryption
    ├── iam/                # IAM roles and policies
    ├── route53/            # DNS and health checks
    ├── cloudfront/         # CDN distribution
    ├── lambda/             # Lambda functions
    └── acm/                # SSL certificates
```

## Security Features

- ✅ KMS encryption for RDS, S3, EBS, Secrets
- ✅ IRSA for Kubernetes pod AWS access
- ✅ Secrets stored in AWS Secrets Manager
- ✅ VPC endpoints for AWS services
- ✅ Security groups with least privilege
- ✅ IMDSv2 required on EC2 instances
- ✅ CloudTrail for audit logging
- ✅ VPC Flow Logs enabled

## Disaster Recovery

Failover is automatic via Route53 health checks:
1. Health checks monitor ALB endpoints
2. If primary fails, Route53 routes to DR
3. RDS read replica can be promoted manually

## Cost Optimization

- Single NAT Gateway per region
- S3 lifecycle rules for tiered storage
- Spot instances supported for non-critical workloads
- VPC endpoints to reduce NAT costs
- Right-sized instances with auto-scaling

## Monitoring

- CloudWatch metrics and alarms
- VPC Flow Logs
- EKS control plane logging
- RDS Performance Insights
- CloudTrail audit logs
# cleavertap
# cleavertap
