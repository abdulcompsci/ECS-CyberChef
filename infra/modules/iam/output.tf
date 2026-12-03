output "task-role" {
  description = "The value for ecs task role to be referenced "
  value       = aws_iam_role.task-role.arn
}


output "task-execute-role" {
  description = "The value for ecs execute role to be referenced"
  value       = aws_iam_role.execute-role.arn
}