output "certificate_arn" {
  description = "arn of the validated certificate"
  value       = aws_acm_certificate_validation.app.certificate_arn
}