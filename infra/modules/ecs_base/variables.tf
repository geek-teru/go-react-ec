variable "env" {
  type = string
}

variable "system_name" {
  type = string
}

locals {
  name_prefix = "${var.env}-${var.system_name}"
}

variable "service_names" {
  type = list(string)
}
