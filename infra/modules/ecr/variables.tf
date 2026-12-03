variable "repo-name" {
  type        = string
  description = "the repo name chosen"
  default     = "ecs/cyberchef"
}

variable "image-tag" {
  type        = string
  description = "image tag of the application"
  default     = "243a327"
}

variable "project_name" {
  type        = string
  description = "the project name of the application being deployed"
}

variable "environment" {
  type        = string
  description = "The environment of the application is currently in"
}