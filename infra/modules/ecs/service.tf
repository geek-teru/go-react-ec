# ----------------------------------------
# API サービス（Service Connect のサーバー）
# ----------------------------------------
resource "aws_ecs_service" "api" {
  name            = "${local.name_prefix}-api"
  cluster         = aws_ecs_cluster.app.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  # ローリング更新。新しいタスクが healthy になってから古いタスクを止める
  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200

  # 起動に失敗し続けたら止めて、前のリビジョンに戻す
  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  # 起動直後に ALB のヘルスチェックで落とされないよう猶予を置く
  health_check_grace_period_seconds = 60

  network_configuration {
    subnets          = var.private_app_subnet_ids
    security_groups  = [var.api_security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.api_target_group_arn
    container_name   = "api"
    container_port   = 8080
  }

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.app.arn

    service {
      port_name = "api" # タスク定義の portMappings[].name

      client_alias {
        dns_name = "api"
        port     = 8080
      }
    }
  }
}
