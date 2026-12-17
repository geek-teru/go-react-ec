output "cluster_endpoint" {
  value = aws_rds_cluster.cluster.endpoint
}

output "cluster_reader_endpoint" {
  value = aws_rds_cluster.cluster.reader_endpoint
}

output "master_user_secret_arn" {
  value = aws_rds_cluster.cluster.master_user_secret[0].secret_arn
}
