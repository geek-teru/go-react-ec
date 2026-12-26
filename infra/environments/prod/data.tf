# ----------------------------------------
# data
# ----------------------------------------
data "aws_secretsmanager_secret" "member_api" {
  name = "${var.system_name}/${var.env}/${var.member_api}"
}

data "aws_secretsmanager_secret" "catalog_api" {
  name = "${var.system_name}/${var.env}/${var.catalog_api}"
}

data "aws_secretsmanager_secret" "cart_api" {
  name = "${var.system_name}/${var.env}/${var.cart_api}"
}

data "aws_secretsmanager_secret" "order_api" {
  name = "${var.system_name}/${var.env}/${var.order_api}"
}

data "aws_secretsmanager_secret" "promotion_api" {
  name = "${var.system_name}/${var.env}/${var.promotion_api}"
}
