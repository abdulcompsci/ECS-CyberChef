resource "aws_route53_zone" "domain" {
  name = var.domain-name

  tags = {
    Name        = "${var.project_name}-hosted-zone"
    Environment = var.environment
  }
}


resource "aws_route53_record" "alb" {
  zone_id = aws_route53_zone.domain.zone_id
  name    = var.record-name
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.zone_id
    evaluate_target_health = true
  }
}


