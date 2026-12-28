# ECR
output "ecr_repositories" {
  value = data.aws_ecr_repository.ecr_repository
}

# ECS Cluster
output "cluster_name" {
  value = aws_ecs_cluster.app.name
}

output "cluster_id" {
  value = aws_ecs_cluster.app.id
}

output "cluster_arn" {
  value = aws_ecs_cluster.app.arn
}

# Service Connect
output "service_connect_namespace_arn" {
  value = aws_service_discovery_http_namespace.app.arn
}

# Execution Role
output "task_execution_role_arn" {
  value = aws_iam_role.ecs_task_execution.arn
}
