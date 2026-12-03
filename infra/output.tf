output "app_url" {
  description = "https url of deployed application"
  value       = "https://${var.domain_name}"
}

output "aws_ecs_service" {
  value = module.ecs.service_name
}

output "cluster_id" {
  value = module.ecs.cluster_id
}