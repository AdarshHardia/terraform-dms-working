output "replication_instance_arn" {
  description = "ARN of the DMS replication instance"
  value       = module.rds_migration.replication_instance_arn
}

output "replication_instance_id" {
  description = "ID of the DMS replication instance"
  value       = module.rds_migration.replication_instance_id
}

output "source_endpoint_arn" {
  description = "ARN of the source database endpoint"
  value       = module.rds_migration.source_endpoint_arn
}

output "target_endpoint_arn" {
  description = "ARN of the target database endpoint"
  value       = module.rds_migration.target_endpoint_arn
}

output "replication_task_arn" {
  description = "ARN of the replication task"
  value       = module.rds_migration.replication_task_arn
}

output "vpn_tunnel1_address" {
  description = "Public IP of AWS VPN Tunnel 1"
  value       = lookup(local.vpn_config, "enable_vpn", false) ? aws_vpn_connection.azure[0].tunnel1_address : null
}

output "vpn_tunnel2_address" {
  description = "Public IP of AWS VPN Tunnel 2"
  value       = lookup(local.vpn_config, "enable_vpn", false) ? aws_vpn_connection.azure[0].tunnel2_address : null
}

output "vpn_tunnel1_preshared_key" {
  description = "Pre-shared key for Tunnel 1"
  value       = lookup(local.vpn_config, "enable_vpn", false) ? aws_vpn_connection.azure[0].tunnel1_preshared_key : null
  sensitive   = true
}

output "vpn_tunnel2_preshared_key" {
  description = "Pre-shared key for Tunnel 2"
  value       = lookup(local.vpn_config, "enable_vpn", false) ? aws_vpn_connection.azure[0].tunnel2_preshared_key : null
  sensitive   = true
}
