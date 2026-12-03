output "cluster_id" {
  description = "cluster id of the app"
  value       = aws_ecs_cluster.cyberchef.id
}

output "service_name" {
  description = "service name"
  value       = aws_ecs_service.cyberchef-service.name
}

output "ecs_sg" {
  description = "the security group of the ecs app"
  value       = aws_security_group.sg-ecs.id
}