output "member_api_target_group_arn" {
  value = aws_alb_target_group.member_api.arn

  # ALB に紐付く前のターゲットグループでは ECS サービスを作れないので、ルールの作成を待つ
  depends_on = [aws_alb_listener_rule.member_api]
}
