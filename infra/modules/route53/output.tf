output "nameservers" {
  value = aws_route53_zone.domain.name_servers
}

output "zone_id" {
  value = aws_route53_zone.domain.zone_id
}

output "name" {
  description = "the name of the hosted zone"
  value       = "tm.abdulecs.co.uk"
}