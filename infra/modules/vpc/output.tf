output "vpc-id" {
  value = aws_vpc.cyberchef.id
}

output "pubsubnet-az1" {
  value = aws_subnet.public[0].id
}

output "pubsubnet-az2" {
  value = aws_subnet.public[1].id
}

output "privsubnet-az1" {
  value = aws_subnet.private[0].id
}

output "privsubnet-az2" {
  value = aws_subnet.private[1].id
}
