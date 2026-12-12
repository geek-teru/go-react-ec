# log groups
resource "aws_cloudwatch_log_group" "rds_log_group_postgresql" {
  name              = "/aws/rds/cluster/${local.name_prefix}-rds-cluster/postgresql"
  retention_in_days = 7
}

# cluster
resource "aws_rds_cluster" "cluster" {
  cluster_identifier = "${local.name_prefix}-rds-cluster"
  engine_mode        = "provisioned"
  engine             = "aurora-postgresql"
  engine_version     = "16.8"

  enabled_cloudwatch_logs_exports = ["postgresql"]

  # master user
  master_username             = "master"
  manage_master_user_password = true

  db_subnet_group_name            = aws_db_subnet_group.db_subnet_group.id
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.cluster_parameter.name
  vpc_security_group_ids          = var.vpc_security_group_ids

  serverlessv2_scaling_configuration {
    max_capacity = var.max_capacity
    min_capacity = var.min_capacity
  }

  ## configurations for operation purpose
  preferred_backup_window      = "16:00-17:00"         # 日本時間の毎日 1:00-2:00
  preferred_maintenance_window = "sun:17:30-sun:18:30" # 日本時間の月曜 2:30-3:30
  backup_retention_period      = var.backup_retention_period
  final_snapshot_identifier    = "${local.name_prefix}-rds-final-snapshot"
  skip_final_snapshot          = true

  ## configurations for security purpose
  allow_major_version_upgrade = false
  storage_encrypted           = true

  depends_on = [aws_cloudwatch_log_group.rds_log_group_postgresql]
}

resource "aws_rds_cluster_instance" "instance" {
  count                        = var.instance_count
  cluster_identifier           = aws_rds_cluster.cluster.id
  identifier                   = "${local.name_prefix}-rds-instance-${count.index}"
  instance_class               = "db.serverless"
  engine                       = aws_rds_cluster.cluster.engine
  engine_version               = aws_rds_cluster.cluster.engine_version
  auto_minor_version_upgrade   = false
  db_subnet_group_name         = aws_db_subnet_group.db_subnet_group.id
  db_parameter_group_name      = aws_db_parameter_group.db_parameter.name
  publicly_accessible          = false
  performance_insights_enabled = var.performance_insights
  monitoring_role_arn          = var.enhanced_monitoring ? aws_iam_role.rds_enhanced_monitoring.arn : null
  monitoring_interval          = var.enhanced_monitoring ? 10 : 0
  ca_cert_identifier           = "rds-ca-rsa2048-g1"

}
