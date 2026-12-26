

# ----------------------------------------
# API タスク定義
# ----------------------------------------
resource "aws_ecs_task_definition" "task_definition" {
  family       = local.name_prefix
  track_latest = true

  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = aws_iam_role.task_role.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = var.service_name
      image     = "${var.ecr_repository_url}:${var.image_tag}"
      essential = true
      command   = ["/docker-entrypoint-initdb.d/10-init.sh"]

      # AWS が空配列で補う項目。書かないとタスク定義の作り直しのたびに差分に出るので明示する
      mountPoints    = []
      volumesFrom    = []
      systemControls = []

      # DB の接続情報は「Aurora Serverless v2 によるデータベースの構築」で足す
      environment = [
        { name = "DB_HOST", value = var.db_host },
        { name = "POSTGRES_DB", value = var.db_name },
      ]

      secrets = [
        # RDS が自動作成したマスターユーザーのシークレット
        {
          name      = "PGPASSWORD"
          valueFrom = "${var.master_user_secret_arn}:password::"
        },
        {
          name      = "POSTGRES_USER"
          valueFrom = "${var.master_user_secret_arn}:username::"
        },
        # 各サービスのアプリ用ロールに設定するパスワード
        {
          name      = "MEMBER_DB_PASSWORD"
          valueFrom = "${var.member_api_secret_arn}:DB_PASSWORD::"
        },
        {
          name      = "CATALOG_DB_PASSWORD"
          valueFrom = "${var.catalog_api_secret_arn}:DB_PASSWORD::"
        },
        {
          name      = "CART_DB_PASSWORD"
          valueFrom = "${var.cart_api_secret_arn}:DB_PASSWORD::"
        },
        {
          name      = "ORDER_DB_PASSWORD"
          valueFrom = "${var.order_api_secret_arn}:DB_PASSWORD::"
        },
        {
          name      = "PROMOTION_DB_PASSWORD"
          valueFrom = "${var.promotion_api_secret_arn}:DB_PASSWORD::"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs_log_group.name
          awslogs-region        = "ap-northeast-1"
          awslogs-stream-prefix = var.service_name
        }
      }
    }
  ])
}
