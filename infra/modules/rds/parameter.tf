resource "aws_rds_cluster_parameter_group" "cluster_parameter" {
  name   = "${local.name_prefix}-cluster-pg"
  family = "aurora-postgresql16"

  # 10 秒以上かかった SQL をログに出す（ミリ秒。-1 は無効）
  parameter {
    name  = "log_min_duration_statement"
    value = var.slow_query_log ? "10000" : "-1"
  }
}

resource "aws_db_parameter_group" "db_parameter" {
  name   = "${local.name_prefix}-db-pg"
  family = "aurora-postgresql16"
}
