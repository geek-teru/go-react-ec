# ----------------------------------------
# DB（Aurora）: 5432 を DB を使うサービスと db-init から
# ----------------------------------------
resource "aws_security_group" "db" {
  name        = "${local.name_prefix}-db-sg"
  description = "Allow 5432 from the API tasks to the database"
  vpc_id      = aws_vpc.ec.id

  tags = {
    Name = "${local.name_prefix}-db-sg"
  }
}

# DB を使うサービスを足すときは、ここに SG を足す（svc-sg は DB を使わない web にも付くので許可しない）
resource "aws_vpc_security_group_ingress_rule" "db" {
  for_each = {
    member-api = aws_security_group.member_api.id
    db-init    = aws_security_group.db_init.id
  }

  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}
