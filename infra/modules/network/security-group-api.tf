# ----------------------------------------
# API（ECS タスク）: 8080 を ALB から
# ----------------------------------------
resource "aws_security_group" "api" {
  name        = "${local.name_prefix}-api-sg"
  description = "Allow 8080 from the ALB to the API tasks"
  vpc_id      = aws_vpc.ec.id

  tags = {
    Name = "${local.name_prefix}-api-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "api_from_alb" {
  security_group_id            = aws_security_group.api.id
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
}

# ECR からの pull・CloudWatch Logs への送信（NAT Gateway 経由）
resource "aws_vpc_security_group_egress_rule" "api_all" {
  security_group_id = aws_security_group.api.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
