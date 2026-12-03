variable "pubsubnet-az1" {
  type        = string
  description = "ID of the public subnet in the first Availability Zone"
}

variable "pubsubnet-az2" {
  type        = string
  description = "ID of the public subnet in the second Availability Zone"
}

variable "vpc-id" {
  type        = string
  description = "ID of the VPC where the ALB will be deployed"
}

variable "tg-port" {
  type        = number
  description = "Port used by the ALB target group"
  default     = 8080
}

variable "cidr-inbound" {
  type        = string
  description = "IPv4 CIDR range allowed to access the ALB"
  default     = "0.0.0.0/0"
}

variable "cidr-outbound" {
  type        = string
  description = "IPv4 CIDR range allowed for outbound ALB traffic"
  default     = "0.0.0.0/0"
}

variable "http-port" {
  type        = number
  description = "Port used by the ALB HTTP listener"
  default     = 80
}

variable "project_name" {
  type        = string
  description = "Name of the application project"
}

variable "environment" {
  type        = string
  description = "Deployment environment, such as dev or prod"
}

variable "target_type" {
  type        = string
  description = "Type of target registered with the ALB target group"
  default     = "ip"
}

variable "https-port" {
  type        = number
  description = "Port used by the ALB HTTP listener"
  default     = 443
}

variable "certificate_arn" {
  type        = string
  description = "certificate arn for https integration"
}