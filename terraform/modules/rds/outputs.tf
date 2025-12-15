# =============================================================================
# RDS MODULE - OUTPUTS
# =============================================================================

output "db_instance_id" {
  description = "ID of the RDS instance"
  value       = var.is_read_replica ? aws_db_instance.replica[0].id : aws_db_instance.main[0].id
}

output "db_instance_arn" {
  description = "ARN of the RDS instance"
  value       = var.is_read_replica ? aws_db_instance.replica[0].arn : aws_db_instance.main[0].arn
}

output "db_endpoint" {
  description = "Endpoint of the RDS instance"
  value       = var.is_read_replica ? aws_db_instance.replica[0].endpoint : aws_db_instance.main[0].endpoint
}

output "db_address" {
  description = "Address of the RDS instance"
  value       = var.is_read_replica ? aws_db_instance.replica[0].address : aws_db_instance.main[0].address
}

output "db_port" {
  description = "Port of the RDS instance"
  value       = var.is_read_replica ? aws_db_instance.replica[0].port : aws_db_instance.main[0].port
}

output "db_name" {
  description = "Name of the database"
  value       = var.is_read_replica ? null : aws_db_instance.main[0].db_name
}

output "db_username" {
  description = "Master username"
  value       = var.is_read_replica ? null : aws_db_instance.main[0].username
  sensitive   = true
}

output "db_password" {
  description = "Master password"
  value       = var.is_read_replica ? null : random_password.master[0].result
  sensitive   = true
}

output "security_group_id" {
  description = "Security group ID of the RDS instance"
  value       = aws_security_group.rds.id
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group"
  value       = aws_db_subnet_group.main.name
}
