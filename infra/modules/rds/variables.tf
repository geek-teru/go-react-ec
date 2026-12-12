variable "env" {
  type = string
}

variable "service_name" {
  type = string
}

locals {
  name_prefix = "${var.env}-${var.service_name}"
}

variable "min_capacity" {
  type = number
}

variable "max_capacity" {
  type = number
}

variable "instance_count" {
  type = number
}

variable "db_subnet_group_ids" {
  type = list(string)
}

variable "vpc_security_group_ids" {
  type = list(string)
}

variable "performance_insights" {
  type = bool
}

variable "enhanced_monitoring" {
  type = bool
}

variable "slow_query_log" {
  type = bool
}

variable "backup_retention_period" {
  type = number
}
