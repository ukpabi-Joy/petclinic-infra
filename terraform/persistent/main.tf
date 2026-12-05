# One private registry repository per microservice.
# Names match the locally built images: spring-petclinic-<service>.
resource "aws_ecr_repository" "service" {
  for_each = toset(var.services)

  name                 = "spring-petclinic-${each.key}"
  image_tag_mutability = "MUTABLE"

  # Test project: lets "terraform destroy" delete repositories that still
  # contain images. Remove this line for anything real.
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }
}

# Keep only the newest images so storage doesn't grow forever.
resource "aws_ecr_lifecycle_policy" "service" {
  for_each   = aws_ecr_repository.service
  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the last ${var.images_to_keep} images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = var.images_to_keep
      }
      action = { type = "expire" }
    }]
  })
}
