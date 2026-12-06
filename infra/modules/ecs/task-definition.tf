# ----------------------------------------
# API タスク定義
# ----------------------------------------
resource "aws_ecs_task_definition" "api" {
  family       = "${local.name_prefix}-api"
  track_latest = true

  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.api_task.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = "api"
      image     = local.api_image
      essential = true

      # name は Service Connect の port_name で参照する
      portMappings = [
        {
          name          = "api"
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
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.api.name
          awslogs-region        = "ap-northeast-1"
          awslogs-stream-prefix = "api"
        }
      }
    }
  ])
}
