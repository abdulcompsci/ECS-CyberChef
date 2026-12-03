output "repo-name" {
  description = "The name of the ecr repo "
  value       = aws_ecr_repository.cyberchef-image.name
}

output "repo-cyberchef" {
  description = "the repo the image is stored to be referneced"
  value       = aws_ecr_repository.cyberchef-image.arn
}

output "image-url" {
  description = "the image repo url to be used in ecs module "
  value       = aws_ecr_repository.cyberchef-image.repository_url
}

output "image-tag" {
  value = var.image-tag
}