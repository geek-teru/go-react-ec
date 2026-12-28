# ----------------------------------------
# Service Connect の名前空間。全サービスで共用し、http://<サービス名>:8080 で呼ぶ
# ----------------------------------------
resource "aws_service_discovery_http_namespace" "app" {
  name = "${var.system_name}.local"
}
