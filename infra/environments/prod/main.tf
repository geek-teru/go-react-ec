# ----------------------------------------
# Network
# ----------------------------------------
module "network" {
  source = "../../modules/network"

  env          = var.env
  service_name = var.service_name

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

  env          = var.env
  service_name = var.service_name

  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  security_group_id = module.network.alb_security_group_id

  zone_name   = var.zone_name
  domain_name = "${var.service_name}.${var.zone_name}"

  enable_access_log = true
}

# ----------------------------------------
# ECS
# ----------------------------------------
module "ecs" {
  source = "../../modules/ecs"

  env          = var.env
  service_name = var.service_name

  private_app_subnet_ids = module.network.private_app_subnet_ids
  api_security_group_id  = module.network.api_security_group_id
  api_target_group_arn   = module.alb.api_target_group_arn
  api_image_tag          = var.api_image_tag

}

# ----------------------------------------
# RDS
# ----------------------------------------
module "rds" {
  source = "../../modules/rds"

  env          = var.env
  service_name = var.service_name


  min_capacity            = 0 # 使っていないときは自動で一時停止
  max_capacity            = 2
  instance_count          = 1
  db_subnet_group_ids     = module.network.private_db_subnet_ids
  vpc_security_group_ids  = [module.network.db_security_group_id]
  performance_insights    = false
  enhanced_monitoring     = false
  slow_query_log          = true
  backup_retention_period = 1

}
