
data "aws_secretsmanager_secret" "secret" {
  name = "${var.system_name}/${var.env}/${var.service_name}"
}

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
      image     = local.api_image
      essential = true

      # name は Service Connect の port_name で参照する
      portMappings = [
        {
          name          = "http"
          containerPort = 8080
          hostPort      = 8080 # awsvpc では containerPort と同じ値を AWS が補うので、差分を出さないよう明示する
          protocol      = "tcp"
          appProtocol   = "http"
        }
      ]

      # AWS が空配列で補う項目。書かないとタスク定義の作り直しのたびに差分に出るので明示する
      mountPoints    = []
      volumesFrom    = []
      systemControls = []

      # DB の接続情報は「Aurora Serverless v2 によるデータベースの構築」で足す
      environment = [
        { name = "SERVICE_ENV", value = var.env },
        { name = "DB_HOST", value = var.db_host },
        { name = "DB_PORT", value = "5432" },
        { name = "DB_NAME", value = var.db_name },
        { name = "DB_SSL_MODE", value = "require" },
      ]

      secrets = [
        {
          name      = "DB_PASSWORD"
          valueFrom = "${data.aws_secretsmanager_secret.secret.arn}:DB_PASSWORD::"
        },
        {
          name      = "DB_USER"
          valueFrom = "${data.aws_secretsmanager_secret.secret.arn}:DB_USER::"
        },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs_log_group.name
          awslogs-region        = "ap-northeast-1"
          awslogs-stream-prefix = "api"
        }
      }
    }
  ])
}
