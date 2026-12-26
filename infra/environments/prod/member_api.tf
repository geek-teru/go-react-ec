# ----------------------------------------
# Member API
# ----------------------------------------
module "ecs_member_api" {
  source = "../../modules/ecs_member_api"

  env          = var.env
  system_name  = var.system_name
  service_name = var.member_api

  cluster_id         = module.ecs_base.cluster_id
  cluster_arn        = module.ecs_base.cluster_arn
  ecr_repository_url = module.ecs_base.ecr_repositories[var.member_api].repository_url
  execution_role_arn = module.ecs_base.task_execution_role_arn

  subnet_ids        = module.network.private_app_subnet_ids
  security_group_id = module.network.api_security_group_id
  target_group_arn  = module.alb.api_target_group_arn
  image_tag         = ""

  # DB 接続情報
  db_host = module.rds.cluster_endpoint
  db_name = "member_db"

  depends_on = [module.ecs_base]
}
