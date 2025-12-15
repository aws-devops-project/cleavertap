# =============================================================================
# ROUTE53 MODULE - OUTPUTS
# =============================================================================

output "zone_id" {
  description = "ID of the Route53 hosted zone"
  value       = aws_route53_zone.main.zone_id
}

output "zone_arn" {
  description = "ARN of the Route53 hosted zone"
  value       = aws_route53_zone.main.arn
}

output "name_servers" {
  description = "Name servers for the hosted zone"
  value       = aws_route53_zone.main.name_servers
}

output "primary_health_check_id" {
  description = "ID of the primary region health check"
  value       = aws_route53_health_check.primary.id
}

output "dr_health_check_id" {
  description = "ID of the DR region health check"
  value       = aws_route53_health_check.dr.id
}

output "origin_record_fqdn" {
  description = "FQDN of the origin record"
  value       = aws_route53_record.origin_primary.fqdn
}

output "main_record_fqdn" {
  description = "FQDN of the main domain record"
  value       = aws_route53_record.main.fqdn
}
