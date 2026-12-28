# ----------------------------------------
# Network
# ----------------------------------------
module "network" {
  source = "../../modules/network"

  env         = var.env
  system_name = var.system_name

  vpc_cidr_block = "10.30.0.0/16"

  public_subnets = {
    "1a" = { cidr_block = "10.30.0.0/24", availability_zone = "ap-northeast-1a" }
    "1c" = { cidr_block = "10.30.1.0/24", availability_zone = "ap-northeast-1c" }
  }

  private_app_subnets = {
    "1a" = { cidr_block = "10.30.10.0/24", availability_zone = "ap-northeast-1a" }
    "1c" = { cidr_block = "10.30.11.0/24", availability_zone = "ap-northeast-1c" }
  }

  private_db_subnets = {
    "1a" = { cidr_block = "10.30.20.0/24", availability_zone = "ap-northeast-1a" }
    "1c" = { cidr_block = "10.30.21.0/24", availability_zone = "ap-northeast-1c" }
  }

  nat_gateway_subnet_key = "1a"
}

# ----------------------------------------
# ALB
# ----------------------------------------
module "alb" {
  source = "../../modules/alb"

  env         = var.env
  system_name = var.system_name

  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  security_group_id = module.network.alb_security_group_id

  zone_name   = var.zone_name
  domain_name = "${var.system_name}.${var.zone_name}"

  enable_access_log = true

  depends_on = [module.network]
}

# ----------------------------------------
# ECS Base
# ----------------------------------------
module "ecs_base" {
  source = "../../modules/ecs_base"

  env         = var.env
  system_name = var.system_name
  service_names = [
    var.db_init,
    var.member_api,
    var.catalog_api,
    var.cart_api,
    var.order_api,
    var.promotion_api
  ]

  depends_on = [module.network]
}

# ----------------------------------------
# RDS
# ----------------------------------------
module "rds" {
  source = "../../modules/rds"

  env         = var.env
  system_name = var.system_name

  min_capacity            = 0 # 使っていないときは自動で一時停止
  max_capacity            = 2
  instance_count          = 1
  db_subnet_group_ids     = module.network.private_db_subnet_ids
  vpc_security_group_ids  = [module.network.db_security_group_id]
  performance_insights    = false
  enhanced_monitoring     = false
  slow_query_log          = true
  backup_retention_period = 1

  depends_on = [module.network]
}

# ----------------------------------------
# ECS DB Init
# ----------------------------------------
module "ecs_db_init" {
  source = "../../modules/ecs_db_init"

  env          = var.env
  system_name  = var.system_name
  service_name = var.db_init

  # network
  subnet_ids        = module.network.private_app_subnet_ids
  security_group_id = module.network.db_init_security_group_id

  # ECS
  cluster_id         = module.ecs_base.cluster_id
  cluster_arn        = module.ecs_base.cluster_arn
  ecr_repository_url = module.ecs_base.ecr_repositories[var.db_init].repository_url
  execution_role_arn = module.ecs_base.task_execution_role_arn
  image_tag          = "20261223-0853"

  # DB 接続情報
  db_host                = module.rds.cluster_endpoint
  master_user_secret_arn = module.rds.master_user_secret_arn
  db_name                = "postgres"

  member_api_secret_arn    = data.aws_secretsmanager_secret.member_api.arn
  catalog_api_secret_arn   = data.aws_secretsmanager_secret.catalog_api.arn
  cart_api_secret_arn      = data.aws_secretsmanager_secret.cart_api.arn
  order_api_secret_arn     = data.aws_secretsmanager_secret.order_api.arn
  promotion_api_secret_arn = data.aws_secretsmanager_secret.promotion_api.arn

  depends_on = [module.ecs_base]
}
