# ECR だけを先に作る（初回。ECS サービスを作る前にイメージを push するため）
#   cd infra/environments/prod
#   terraform apply -target=module.ecs_base.aws_ecr_repository.ecr_repository

# -----------------------------
# API
# -----------------------------
# resource "aws_ecr_repository" "ecr_repository" {
#   for_each     = toset(var.service_names)
#   name         = "${local.name_prefix}/${each.key}"
#   force_delete = true

#   image_scanning_configuration {
#     scan_on_push = true
#   }
# }

# # 最新 10 世代だけ残し、それより古いイメージは消す
# resource "aws_ecr_lifecycle_policy" "ecr_lifecycle_policy" {
#   for_each   = toset(var.service_names)
#   repository = aws_ecr_repository.ecr_repository[each.key].name

#   policy = jsonencode({
#     rules = [
#       {
#         rulePriority = 1
#         description  = "keep last 10 images"
#         selection = {
#           tagStatus   = "any"
#           countType   = "imageCountMoreThan"
#           countNumber = 10
#         }
#         action = {
#           type = "expire"
#         }
#       }
#     ]
#   })
# }

# ECRはterraform destroy しても消えないようにstateから削除し,
# dataブロックで参照するようにする
# removed {
#   from = aws_ecr_repository.ecr_repository

#   lifecycle {
#     destroy = false
#   }
# }

# removed {
#   from = aws_ecr_lifecycle_policy.ecr_lifecycle_policy

#   lifecycle {
#     destroy = false
#   }
# }

data "aws_ecr_repository" "ecr_repository" {
  for_each = toset(var.service_names)
  name     = "${local.name_prefix}/${each.key}"
}
