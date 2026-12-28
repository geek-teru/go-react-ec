# ----------------------------------------
# 全サービス共通: サービス間（Service Connect）の 8080（API）/ 3000（web）
# 送信の許可は各サービスの SG が持つ
# ----------------------------------------
resource "aws_security_group" "svc" {
  name        = "${local.name_prefix}-svc-sg"
  description = "Allow 8080 and 3000 between the services"
  vpc_id      = aws_vpc.ec.id

  tags = {
    Name = "${local.name_prefix}-svc-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "svc_self" {
  for_each = toset(["8080", "3000"])

  security_group_id            = aws_security_group.svc.id
  referenced_security_group_id = aws_security_group.svc.id
  ip_protocol                  = "tcp"
  from_port                    = tonumber(each.key)
  to_port                      = tonumber(each.key)
}
