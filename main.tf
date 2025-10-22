terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}


# Create DMS VPC Role
resource "aws_iam_role" "dms_vpc_role" {
  name = "dms-vpc-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "dms.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "dms-vpc-role"
    Purpose     = "DMS VPC Management"
    Environment = "test"
  }
}

# Attach AWS managed policy
resource "aws_iam_role_policy_attachment" "dms_vpc_role" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonDMSVPCManagementRole"
  role       = aws_iam_role.dms_vpc_role.name
}

# =============================================================================
# END DMS IAM ROLE SECTION
locals {
  config = yamldecode(file(var.config_file))
  
  general     = lookup(local.config, "general", {})
  networking  = lookup(local.config, "networking", {})
  replication = lookup(local.config, "replication", {})
  source_rds  = lookup(local.config, "source_rds", {})
  target_rds  = lookup(local.config, "target_rds", {})
  migration   = lookup(local.config, "migration", {})
  vpn_config  = lookup(local.config, "vpn", {})
  
  name_prefix = "${local.general.project_name}-${local.general.environment}"
  
  common_tags = merge(
    {
      Project     = local.general.project_name
      Environment = local.general.environment
      ManagedBy   = "terraform"
    },
    lookup(local.general, "tags", {})
  )
}

resource "aws_vpn_gateway" "main" {
  count = lookup(local.vpn_config, "enable_vpn", false) ? 1 : 0
  
  vpc_id = local.networking.vpc_id
  
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpn-gateway"
  })
}

resource "aws_customer_gateway" "azure" {
  count = lookup(local.vpn_config, "enable_vpn", false) ? 1 : 0
  
  bgp_asn    = lookup(local.vpn_config, "customer_gateway_bgp_asn", 65000)
  ip_address = lookup(local.vpn_config, "azure_vpn_public_ip", "")
  type       = "ipsec.1"
  
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-customer-gateway-azure"
  })
}

resource "aws_vpn_connection" "azure" {
  count = lookup(local.vpn_config, "enable_vpn", false) ? 1 : 0
  
  customer_gateway_id = aws_customer_gateway.azure[0].id
  type               = "ipsec.1"
  vpn_gateway_id     = aws_vpn_gateway.main[0].id
  static_routes_only = true
  
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpn-connection-azure"
  })
}

resource "aws_vpn_connection_route" "mysql_route" {
  count = lookup(local.vpn_config, "enable_vpn", false) ? 1 : 0
  
  destination_cidr_block = lookup(local.vpn_config, "azure_network_cidr", "10.1.0.0/16")
  vpn_connection_id      = aws_vpn_connection.azure[0].id
}

resource "aws_vpn_gateway_attachment" "main" {
  count = lookup(local.vpn_config, "enable_vpn", false) ? 1 : 0
  
  vpc_id         = local.networking.vpc_id
  vpn_gateway_id = aws_vpn_gateway.main[0].id
}

module "rds_migration" {
  source = "./modules/dms_rds_migration"
  
  common_tags = local.common_tags
  vpc_id      = local.networking.vpc_id
  
  replication_subnet_group_id          = "${local.name_prefix}-subnet-group"
  replication_subnet_group_description = "${local.name_prefix} DMS Subnet Group"
  subnet_ids                          = local.networking.subnet_ids
  vpc_security_group_ids             = local.networking.security_group_ids
  
  replication_instance_id              = "${local.name_prefix}-replication-instance"
  replication_instance_class           = local.replication.instance_class
  allocated_storage                   = local.replication.allocated_storage
  engine_version                      = local.replication.engine_version
  multi_az                           = local.replication.multi_az
  publicly_accessible               = local.replication.publicly_accessible
  apply_immediately                  = local.replication.apply_immediately
  auto_minor_version_upgrade         = local.replication.auto_minor_version_upgrade
  availability_zone                  = lookup(local.replication, "availability_zone", null)
  
  source_endpoint_id                 = "${local.name_prefix}-source-azure-mysql"
  source_engine_name                 = local.source_rds.engine_name
  source_username                    = local.source_rds.username
  source_password                    = local.source_rds.password
  source_server_name                 = local.source_rds.server_name
  source_port                        = local.source_rds.port
  source_database_name               = local.source_rds.database_name
  source_ssl_mode                    = lookup(local.source_rds, "ssl_mode", "require")
  source_extra_connection_attributes = lookup(local.source_rds, "extra_connection_attributes", "")
  
  target_endpoint_id                 = "${local.name_prefix}-target-aws-rds"
  target_engine_name                 = local.target_rds.engine_name
  target_username                    = local.target_rds.username
  target_password                    = local.target_rds.password
  target_server_name                 = local.target_rds.server_name
  target_port                        = local.target_rds.port
  target_database_name               = local.target_rds.database_name
  target_ssl_mode                    = lookup(local.target_rds, "ssl_mode", "require")
  target_extra_connection_attributes = lookup(local.target_rds, "extra_connection_attributes", "")
  
  replication_task_id         = "${local.name_prefix}-migration-task"
  migration_type             = local.migration.migration_type
  schema_name               = lookup(local.migration, "schema_name", "enterprise_data")
  table_name                = lookup(local.migration, "table_name", "%")
  target_table_prep_mode    = lookup(local.migration, "target_table_prep_mode", "DROP_AND_CREATE")
  start_replication_task    = lookup(local.migration, "start_immediately", false)
  max_full_load_sub_tasks   = lookup(local.migration, "max_full_load_sub_tasks", 16)
  commit_rate              = lookup(local.migration, "commit_rate", 50000)
  enable_logging           = lookup(local.migration, "enable_logging", true)
}
