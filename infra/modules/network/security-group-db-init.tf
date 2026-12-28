# ----------------------------------------
# db-init（DB 初期化タスク）: 受信なし
# ----------------------------------------
resource "aws_security_group" "db_init" {
  name        = "${local.name_prefix}-db-init-sg"
  description = "DB initialization task (no inbound)"
  vpc_id      = aws_vpc.ec.id

  tags = {
    Name = "${local.name_prefix}-db-init-sg"
  }
}

# DB への接続、ECR からの pull・CloudWatch Logs への送信（NAT Gateway 経由）
resource "aws_vpc_security_group_egress_rule" "db_init_all" {
  security_group_id = aws_security_group.db_init.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
