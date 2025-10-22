variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "VPC ID where DMS resources will be deployed"
  type        = string
}

variable "replication_subnet_group_id" {
  description = "The name for the replication subnet group"
  type        = string
}

variable "replication_subnet_group_description" {
  description = "The description for the replication subnet group"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the replication subnet group"
  type        = list(string)
}

variable "vpc_security_group_ids" {
  description = "A list of VPC security group IDs"
  type        = list(string)
}

variable "replication_instance_id" {
  description = "The replication instance identifier"
  type        = string
}

variable "replication_instance_class" {
  description = "The compute and memory capacity of the replication instance"
  type        = string
  default     = "dms.t3.micro"
}

variable "allocated_storage" {
  description = "The amount of storage in gigabytes"
  type        = number
  default     = 50
}

variable "engine_version" {
  description = "The engine version number of the replication instance"
  type        = string
  default     = "3.5.3"
}

variable "multi_az" {
  description = "Specifies if the replication instance is a Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "publicly_accessible" {
  description = "Specifies the accessibility options for the replication instance"
  type        = bool
  default     = false
}

variable "apply_immediately" {
  description = "Indicates whether the changes should be applied immediately"
  type        = bool
  default     = true
}

variable "auto_minor_version_upgrade" {
  description = "Indicates that minor engine upgrades will be applied automatically"
  type        = bool
  default     = true
}

variable "availability_zone" {
  description = "The preferred availability zone"
  type        = string
  default     = null
}

variable "source_endpoint_id" {
  description = "The database endpoint identifier for the source endpoint"
  type        = string
}

variable "source_engine_name" {
  description = "The type of engine for the source endpoint"
  type        = string
}

variable "source_username" {
  description = "The user name for the source database"
  type        = string
}

variable "source_password" {
  description = "The password for the source database"
  type        = string
  sensitive   = true
}

variable "source_server_name" {
  description = "The name of the source database server"
  type        = string
}

variable "source_port" {
  description = "The port used by the source database"
  type        = number
}

variable "source_database_name" {
  description = "The name of the source database"
  type        = string
}

variable "source_ssl_mode" {
  description = "The SSL mode to use for the source endpoint"
  type        = string
  default     = "require"
}

variable "source_extra_connection_attributes" {
  description = "Additional connection attributes for the source endpoint"
  type        = string
  default     = ""
}

variable "target_endpoint_id" {
  description = "The database endpoint identifier for the target endpoint"
  type        = string
}

variable "target_engine_name" {
  description = "The type of engine for the target endpoint"
  type        = string
}

variable "target_username" {
  description = "The user name for the target database"
  type        = string
}

variable "target_password" {
  description = "The password for the target database"
  type        = string
  sensitive   = true
}

variable "target_server_name" {
  description = "The name of the target database server"
  type        = string
}

variable "target_port" {
  description = "The port used by the target database"
  type        = number
}

variable "target_database_name" {
  description = "The name of the target database"
  type        = string
}

variable "target_ssl_mode" {
  description = "The SSL mode to use for the target endpoint"
  type        = string
  default     = "require"
}

variable "target_extra_connection_attributes" {
  description = "Additional connection attributes for the target endpoint"
  type        = string
  default     = ""
}

variable "replication_task_id" {
  description = "The replication task identifier"
  type        = string
}

variable "migration_type" {
  description = "The migration type for the replication task"
  type        = string
  default     = "full-load"
}

variable "schema_name" {
  description = "Source schema name"
  type        = string
  default     = "%"
}

variable "table_name" {
  description = "Source table name pattern"
  type        = string
  default     = "%"
}

variable "target_table_prep_mode" {
  description = "Target table preparation mode"
  type        = string
  default     = "DROP_AND_CREATE"
}

variable "start_replication_task" {
  description = "Whether to start the replication task automatically"
  type        = bool
  default     = false
}

variable "max_full_load_sub_tasks" {
  description = "Maximum number of full load sub tasks"
  type        = number
  default     = 8
}

variable "commit_rate" {
  description = "Commit rate for replication"
  type        = number
  default     = 10000
}

variable "enable_logging" {
  description = "Enable logging for the replication task"
  type        = bool
  default     = true
}
