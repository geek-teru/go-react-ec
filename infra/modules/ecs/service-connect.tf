# ----------------------------------------
# Service Connect の名前空間。web は http://api:8080 で API を呼ぶ
# ----------------------------------------
resource "aws_service_discovery_http_namespace" "app" {
  name = "${var.service_name}.local"
}
