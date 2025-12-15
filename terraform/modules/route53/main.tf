# =============================================================================
# ROUTE53 MODULE
# =============================================================================
# Production-ready Route53 with health checks and failover routing
# =============================================================================

# -----------------------------------------------------------------------------
# HOSTED ZONE
# -----------------------------------------------------------------------------

resource "aws_route53_zone" "main" {
  name    = var.domain_name
  comment = "Managed by Terraform - ${var.name_prefix}"

  tags = merge(var.tags, {
    Name = var.domain_name
  })
}

# -----------------------------------------------------------------------------
# HEALTH CHECKS
# -----------------------------------------------------------------------------

# Primary region health check
resource "aws_route53_health_check" "primary" {
  fqdn              = var.primary_alb_dns_name
  port              = 443
  type              = "HTTPS"
  resource_path     = var.health_check_path
  failure_threshold = 3
  request_interval  = 30

  tags = merge(var.tags, {
    Name   = "${var.name_prefix}-primary-health-check"
    Region = var.primary_region
  })
}

# DR region health check
resource "aws_route53_health_check" "dr" {
  fqdn              = var.dr_alb_dns_name
  port              = 443
  type              = "HTTPS"
  resource_path     = var.health_check_path
  failure_threshold = 3
  request_interval  = 30

  tags = merge(var.tags, {
    Name   = "${var.name_prefix}-dr-health-check"
    Region = var.dr_region
  })
}

# -----------------------------------------------------------------------------
# FAILOVER ROUTING - ORIGIN RECORD (For CloudFront origin)
# -----------------------------------------------------------------------------

# Primary origin record
resource "aws_route53_record" "origin_primary" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = "origin.${var.domain_name}"
  type            = "A"
  set_identifier  = "primary"

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = var.primary_alb_dns_name
    zone_id                = var.primary_alb_zone_id
    evaluate_target_health = true
  }

  health_check_id = aws_route53_health_check.primary.id
}

# DR origin record (failover target)
resource "aws_route53_record" "origin_dr" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = "origin.${var.domain_name}"
  type            = "A"
  set_identifier  = "dr"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = var.dr_alb_dns_name
    zone_id                = var.dr_alb_zone_id
    evaluate_target_health = true
  }

  health_check_id = aws_route53_health_check.dr.id
}

# -----------------------------------------------------------------------------
# MAIN DOMAIN RECORD (Points to CloudFront)
# -----------------------------------------------------------------------------

resource "aws_route53_record" "main" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = var.cloudfront_zone_id
    evaluate_target_health = false
  }
}

# WWW record (points to CloudFront)
resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "www.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = var.cloudfront_zone_id
    evaluate_target_health = false
  }
}

# -----------------------------------------------------------------------------
# REGIONAL ALB RECORDS (For direct access if needed)
# -----------------------------------------------------------------------------

resource "aws_route53_record" "alb_primary" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "api-primary.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.primary_alb_dns_name
    zone_id                = var.primary_alb_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "alb_dr" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "api-dr.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.dr_alb_dns_name
    zone_id                = var.dr_alb_zone_id
    evaluate_target_health = true
  }
}
