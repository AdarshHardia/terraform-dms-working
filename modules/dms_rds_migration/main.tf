terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

resource "aws_dms_replication_subnet_group" "this" {
  replication_subnet_group_description = var.replication_subnet_group_description
  replication_subnet_group_id          = var.replication_subnet_group_id
  subnet_ids                          = var.subnet_ids
  
  tags = merge(var.common_tags, {
    Name = var.replication_subnet_group_id
  })
}

resource "aws_dms_replication_instance" "this" {
  allocated_storage               = var.allocated_storage
  apply_immediately              = var.apply_immediately
  auto_minor_version_upgrade     = var.auto_minor_version_upgrade
  availability_zone              = var.availability_zone
  engine_version                 = var.engine_version
  multi_az                       = var.multi_az
  publicly_accessible            = var.publicly_accessible
  replication_instance_class     = var.replication_instance_class
  replication_instance_id        = var.replication_instance_id
  
  replication_subnet_group_id = aws_dms_replication_subnet_group.this.id
  vpc_security_group_ids     = var.vpc_security_group_ids
  
  tags = merge(var.common_tags, {
    Name = var.replication_instance_id
  })
}

resource "aws_dms_endpoint" "source" {
  endpoint_id   = var.source_endpoint_id
  endpoint_type = "source"
  engine_name   = var.source_engine_name
  
  username                        = var.source_username
  password                        = var.source_password
  server_name                     = var.source_server_name
  port                           = var.source_port
  database_name                  = var.source_database_name
  
  ssl_mode                        = var.source_ssl_mode
  extra_connection_attributes     = var.source_extra_connection_attributes
  
  tags = merge(var.common_tags, {
    Name = var.source_endpoint_id
    Type = "source"
  })
}

resource "aws_dms_endpoint" "target" {
  endpoint_id   = var.target_endpoint_id
  endpoint_type = "target"
  engine_name   = var.target_engine_name
  
  username                        = var.target_username
  password                        = var.target_password
  server_name                     = var.target_server_name
  port                           = var.target_port
  database_name                  = var.target_database_name
  
  ssl_mode                        = var.target_ssl_mode
  extra_connection_attributes     = var.target_extra_connection_attributes
  
  tags = merge(var.common_tags, {
    Name = var.target_endpoint_id
    Type = "target"
  })
}

resource "aws_dms_replication_task" "this" {
  migration_type            = var.migration_type
  replication_instance_arn  = aws_dms_replication_instance.this.replication_instance_arn
  replication_task_id       = var.replication_task_id
  source_endpoint_arn       = aws_dms_endpoint.source.endpoint_arn
  target_endpoint_arn       = aws_dms_endpoint.target.endpoint_arn
  
  table_mappings = jsonencode({
    "rules" = [
      {
        "rule-type" = "selection"
        "rule-id"   = "1"
        "rule-name" = "1"
        "object-locator" = {
          "schema-name" = var.schema_name
          "table-name"  = var.table_name
        }
        "rule-action" = "include"
      }
    ]
  })
  
  replication_task_settings = jsonencode({
    "TargetMetadata" = {
      "TargetSchema"         = ""
      "SupportLobs"         = true
      "FullLobMode"         = false
      "LobChunkSize"        = 64
      "LimitedSizeLobMode"  = true
      "LobMaxSize"          = 32
      "BatchApplyEnabled"   = true
    }
    "FullLoadSettings" = {
      "TargetTablePrepMode"              = var.target_table_prep_mode
      "CreatePkAfterFullLoad"            = false
      "MaxFullLoadSubTasks"              = var.max_full_load_sub_tasks
      "TransactionConsistencyTimeout"    = 600
      "CommitRate"                       = var.commit_rate
    }
    "Logging" = {
      "EnableLogging" = var.enable_logging
    }
  })
  
  start_replication_task = var.start_replication_task
  
  tags = merge(var.common_tags, {
    Name = var.replication_task_id
  })
  
  depends_on = [
    aws_dms_endpoint.source,
    aws_dms_endpoint.target,
    aws_dms_replication_instance.this
  ]
}
