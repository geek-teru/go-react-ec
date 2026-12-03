variable "env" {
  type    = string
  default = "prod"
}

variable "service_name" {
  type    = string
  default = "sample-ec"
}

variable "zone_name" {
  type    = string
  default = "geek-teru.com"
}

data "aws_caller_identity" "current" {}

# 指定したら ECR のこのタグを使う。省略したら稼働中の api サービスのイメージを引き継ぐ（初回の apply では必須）
variable "api_image_tag" {
  type    = string
  default = ""
}
