variable "config_file" {
  description = "Path to the YAML configuration file"
  type        = string
  default     = "config.yaml"
}

variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "ap-south-1"
}
