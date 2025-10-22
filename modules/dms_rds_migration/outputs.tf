output "replication_instance_arn" {
  description = "The Amazon Resource Name (ARN) of the replication instance"
  value       = aws_dms_replication_instance.this.replication_instance_arn
}

output "replication_instance_id" {
  description = "The replication instance identifier"
  value       = aws_dms_replication_instance.this.replication_instance_id
}

output "source_endpoint_arn" {
  description = "The Amazon Resource Name (ARN) for the source endpoint"
  value       = aws_dms_endpoint.source.endpoint_arn
}

output "target_endpoint_arn" {
  description = "The Amazon Resource Name (ARN) for the target endpoint"
  value       = aws_dms_endpoint.target.endpoint_arn
}

output "replication_task_arn" {
  description = "The Amazon Resource Name (ARN) of the replication task"
  value       = aws_dms_replication_task.this.replication_task_arn
}

output "replication_subnet_group_id" {
  description = "The ID of the replication subnet group"
  value       = aws_dms_replication_subnet_group.this.id
}

output "source_endpoint_connection_details" {
  description = "Source endpoint connection details"
  value = {
    endpoint_id   = aws_dms_endpoint.source.endpoint_id
    engine_name   = aws_dms_endpoint.source.engine_name
    server_name   = aws_dms_endpoint.source.server_name
    port          = aws_dms_endpoint.source.port
    database_name = aws_dms_endpoint.source.database_name
    username      = aws_dms_endpoint.source.username
    ssl_mode      = aws_dms_endpoint.source.ssl_mode
  }
}

output "target_endpoint_connection_details" {
  description = "Target endpoint connection details"
  value = {
    endpoint_id   = aws_dms_endpoint.target.endpoint_id
    engine_name   = aws_dms_endpoint.target.engine_name
    server_name   = aws_dms_endpoint.target.server_name
    port          = aws_dms_endpoint.target.port
    database_name = aws_dms_endpoint.target.database_name
    username      = aws_dms_endpoint.target.username
    ssl_mode      = aws_dms_endpoint.target.ssl_mode
  }
}
