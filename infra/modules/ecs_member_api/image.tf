# ----------------------------------------
# api のイメージ。var.api_image_tag があれば ECR のそのタグを、無ければ稼働中のサービスのイメージを使う
# ----------------------------------------

# 稼働中の api サービスの情報を取得
data "aws_ecs_service" "ecs_service" {
  count = var.image_tag == "" ? 1 : 0

  cluster_arn  = var.cluster_arn
  service_name = local.name_prefix # aws_ecs_service.api を参照すると循環するので文字列で書く
}

# 取得した稼働中サービスのタスク定義を取得
data "aws_ecs_container_definition" "task_definition" {
  count = var.image_tag == "" ? 1 : 0

  task_definition = data.aws_ecs_service.ecs_service[0].task_definition
  container_name  = var.service_name
}

locals {
  api_image = (
    var.image_tag != ""
    ? "${var.ecr_repository_url}:${var.image_tag}"
    : one(data.aws_ecs_container_definition.task_definition[*].image)
  )
}
