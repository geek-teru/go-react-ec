output "task_definition_arn" {
  value = aws_ecs_task_definition.task_definition.arn
}

output "ecs_log_group_name" {
  value = aws_cloudwatch_log_group.ecs_log_group.name
}
