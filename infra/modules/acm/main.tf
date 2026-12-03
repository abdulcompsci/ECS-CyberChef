resource "aws_acm_certificate" "cert" {
  domain_name       = var.name
  validation_method = var.validation_method

  tags = {
    name        = "${var.project_name}-${var.environment}-cert"
    environment = var.environment
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Wait for DNS validation before allowing  HTTPS listener to use the certificate
resource "aws_acm_certificate_validation" "app" {
  certificate_arn = aws_acm_certificate.cert.arn
  validation_record_fqdns = [
    aws_route53_record.validation.fqdn
  ]
}


resource "aws_route53_record" "validation" {
  zone_id = var.zone_id
  name    = one(aws_acm_certificate.cert.domain_validation_options).resource_record_name
  type    = "CNAME"
  records = [
    one(aws_acm_certificate.cert.domain_validation_options).resource_record_value
  ]
  ttl = 60
}