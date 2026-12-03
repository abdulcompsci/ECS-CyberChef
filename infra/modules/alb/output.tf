output "alb-sg" {
  description = "The security group of the alb"
  value       = aws_security_group.albsg.id
}

output "tg-arn" {
  description = "value for the tg reference"
  value       = aws_lb_target_group.cyberchef-tg.arn
}

output "alb_dns_name" {
  description = "dns name for the alb"
  value       = aws_lb.alb-cyberchef.dns_name
}

output "zone_id" {
  description = "zone id of the alb that is hosted"
  value       = aws_lb.alb-cyberchef.zone_id
}