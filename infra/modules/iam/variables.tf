variable "execution_policy" {
  type        = string
  description = "the policy for the ecr permissions in ecs execution role"
  default     = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


variable "taskrole-name" {
  type        = string
  description = "the name chosen for the ecs task role permissions"
  default     = "ecs-task-role"
}

variable "taskexecute-name" {
  type        = string
  description = "the name chosen for the ecs execute role permissions"
  default     = "ecs-execute-role"
}

variable "project_name" {
  type        = string
  description = "the project name of the application being deployed"
}

variable "environment" {
  type        = string
  description = "The environment of the application is currently in"
}

variable "oidc-subject" {
  type        = string
  description = "the subject of the OIDC provider for github actions"
}

variable "repo-cyberchef" {
  type        = string
  description = "the repo the image is stored to be referenced"
}

variable "url-github" {
  type        = string
  description = "the url of the github oidc provider"
  default     = "https://token.actions.githubusercontent.com"

}