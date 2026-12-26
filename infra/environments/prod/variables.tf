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
variable "db_init" {
  type    = string
  default = "db-init"
}

variable "member_api" {
  type    = string
  default = "member-api"
}

variable "catalog_api" {
  type    = string
  default = "catalog-api"
}

variable "cart_api" {
  type    = string
  default = "cart-api"
}

variable "order_api" {
  type    = string
  default = "order-api"
}

variable "promotion_api" {
  type    = string
  default = "promotion-api"
}

# ----------------------------------------
# Zone Name
# ----------------------------------------
variable "zone_name" {
  type    = string
  default = "geek-teru.com"
}
