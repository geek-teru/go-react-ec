output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_ids" {
  value = module.network.public_subnet_ids
}

output "private_app_subnet_ids" {
  value = module.network.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  value = module.network.private_db_subnet_ids
}

output "ecs_cluster_name" {
  value = module.ecs_base.cluster_name
}

# ----------------------------------------
# DB 初期化タスクの実行（init-deploy ワークフロー）で参照する
# ----------------------------------------
output "db_init_security_group_id" {
  value = module.network.db_init_security_group_id
}

output "db_init_task_definition_arn" {
  value = module.ecs_db_init.task_definition_arn
}

output "db_init_log_group_name" {
  value = module.ecs_db_init.ecs_log_group_name
}
