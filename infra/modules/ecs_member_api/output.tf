output "ecs_log_group_name" {
  value = aws_cloudwatch_log_group.ecs_log_group.name
}

output "ecs_service_name" {
  value = aws_ecs_service.ecs_service.name
}
