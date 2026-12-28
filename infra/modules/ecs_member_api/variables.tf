variable "env" {
  type = string
}

variable "system_name" {
  type = string
}

variable "service_name" {
  type = string
}

locals {
  name_prefix = "${var.env}-${var.system_name}-${var.service_name}"
}

variable "cluster_id" {
  type = string
}

variable "cluster_arn" {
  type = string
}

variable "ecr_repository_url" {
  type = string
}

variable "execution_role_arn" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

# サービスの SG と、全サービス共通の SG
variable "security_group_ids" {
  type = list(string)
}

variable "target_group_arn" {
  type = string
}

variable "service_connect_namespace_arn" {
  type = string
}

# 指定したらこのイメージを使う。省略したら稼働中の api サービスのイメージを引き継ぐ
variable "image_tag" {
  type    = string
  default = ""
}

variable "db_host" {
  type = string
}

variable "db_name" {
  type = string
}

