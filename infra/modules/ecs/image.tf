# ----------------------------------------
# api のイメージ。var.api_image_tag があれば ECR のそのタグを、無ければ稼働中のサービスのイメージを使う
# ----------------------------------------

# 稼働中の api サービスの情報を取得
data "aws_ecs_service" "api" {
  count = var.api_image_tag == "" ? 1 : 0

  cluster_arn  = aws_ecs_cluster.app.arn
  service_name = "${local.name_prefix}-api" # aws_ecs_service.api を参照すると循環するので文字列で書く
}

# 取得した稼働中サービスのタスク定義を取得
data "aws_ecs_container_definition" "api" {
  count = var.api_image_tag == "" ? 1 : 0

  task_definition = data.aws_ecs_service.api[0].task_definition
  container_name  = "api"
}

locals {
  api_image = (
    var.api_image_tag != ""
    ? "${aws_ecr_repository.api.repository_url}:${var.api_image_tag}"
    : one(data.aws_ecs_container_definition.api[*].image)
  )
}
