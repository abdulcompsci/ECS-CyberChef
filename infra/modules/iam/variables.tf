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

variable "bucket-arn" {
  type        = string
  description = "the arn of the s3 bucket to be used in the policy"
  default     = "arn:aws:s3:::ecs-cyberchef"
}

variable "terraform-state" {
  type        = string
  description = "terraform state of the application"
  default     = "arn:aws:s3:::ecs-cyberchef/terraform.tfstate"
}

variable "ecs-policy-arn" {
  type        = string
  description = "policy arn for ecs to be used in pipelines"
  default     = "arn:aws:iam::aws:policy/AmazonECS_FullAccess"
}

variable "vpc-policy-arn" {
  type        = string
  description = "policy arn for vpc to be used in pipelines"
  default     = "arn:aws:iam::aws:policy/AmazonVPCFullAccess"
}

variable "alb-policy-arn" {
  type        = string
  description = "policy arn for alb to be used in pipelines"
  default     = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
}

variable "route53-policy-arn" {
  type        = string
  description = "policy arn for route53 to be used in pipelines"
  default     = "arn:aws:iam::aws:policy/AmazonRoute53FullAccess"
}


variable "acm-policy-arn" {
  type        = string
  description = "policy arn for acm to be used in pipelines"
  default     = "arn:aws:iam::aws:policy/AWSCertificateManagerFullAccess"
}


variable "ecs-service-arn" {
  type        = string
  description = "the arn of the ecs service to be used in the policy"
  default     = "arn:aws:ecs:eu-west-2:986707059976:service/cyberchef-dev-cluster/cyberchef-dev-service"
}

variable "ecr-policy-arn" {
  type        = string
  description = "full access for ecr to be used in pipelines"
  default     = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess"
}

variable "cloudwatch-policy-arn" {
  type        = string
  description = "full access for cloudwatch to be used in the pipelines"
  default     = "arn:aws:iam::aws:policy/CloudWatchFullAccess"

}