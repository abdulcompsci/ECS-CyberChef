variable "project_name" {
  type        = string
  description = "the project name of the application being deployed"
  default     = "cyberchef"
}

variable "environment" {
  type        = string
  description = "The environment of the application is currently in"
  default     = "dev"
}

variable "domain_name" {
  type        = string
  description = "domain of deployed app"
  default     = "tm.abdulecs.co.uk"
}

variable "oidc-subject" {
  type        = string
  description = "the subject of the OIDC provider for github actions"
  default     = "repo:abdulcompsci@96025390/ECS-CyberChef@1470746878:ref:refs/heads/main"
}