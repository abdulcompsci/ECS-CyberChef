output "vpc-id" {
  description = "The ID of the VPC"
  value       = aws_vpc.cyberchef.id
}

output "pubsubnet-az1" {
  description = "The ID of the public subnet in first az zone"
  value       = aws_subnet.pub-az1.id
}

output "privsubnet-az1" {
  description = "The ID of the private subnet in first az zone"
  value       = aws_subnet.priv-az1.id
}

output "pubsubnet-az2" {
  description = "The ID of the public subnet in second az zone"
  value       = aws_subnet.pub-az2.id
}

output "privsubnet-az2" {
  description = "The ID of the private subnet in second az zone"
  value       = aws_subnet.priv-az2.id
}

