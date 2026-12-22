# ----------------------------------------
# Base
# ----------------------------------------
variable "env" {
  type    = string
  default = "prod"
}

variable "system_name" {
  type    = string
  default = "sample-ec"
}

data "aws_caller_identity" "current" {}

# ----------------------------------------
# Service Name
# ----------------------------------------
variable "db-init" {
  type    = string
  default = "db-init"
}

variable "member-api" {
  type    = string
  default = "member-api"
}

variable "catalog-api" {
  type    = string
  default = "catalog-api"
}

variable "cart-api" {
  type    = string
  default = "cart-api"
}

variable "order-api" {
  type    = string
  default = "order-api"
}

variable "payment-api" {
  type    = string
  default = "payment-api"
}

# ----------------------------------------
# Zone Name
# ----------------------------------------
variable "zone_name" {
  type    = string
  default = "geek-teru.com"
}
