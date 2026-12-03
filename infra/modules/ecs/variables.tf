variable "env" {
  type = string
}

variable "service_name" {
  type = string
}

locals {
  name_prefix = "${var.env}-${var.service_name}"
}

variable "private_app_subnet_ids" {
  type = list(string)
}

variable "api_security_group_id" {
  type = string
}

variable "api_target_group_arn" {
  type = string
}

# 指定したらこのイメージを使う。省略したら稼働中の api サービスのイメージを引き継ぐ
variable "api_image_tag" {
  type    = string
  default = ""
}
