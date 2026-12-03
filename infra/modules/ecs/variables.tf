variable "project_name" {
  type        = string
  description = "the project name of the application being deployed"
}

variable "environment" {
  type        = string
  description = "The environment of the application is currently in"
}

variable "task-role" {
  type        = string
  description = "passed in value from iam module"
}

variable "task-execute-role" {
  type        = string
  description = "passed in value from iam module"
}

variable "cpu_allocation" {
  type        = number
  description = "the cpu that is allocated for app to run on ecs "
  default     = 256
}

variable "memory_allocation" {
  type        = number
  description = "the memory that is allocated for app to run on ecs "
  default     = 512
}

variable "repo-cyberchef" {
  type        = string
  description = "the ecr repo for the image"
}

variable "tg-arn" {
  type        = string
  description = "the target group arn from the alb module"
}

variable "image-url" {
  type        = string
  description = "the url of the docker image to be used in task definition"
}

variable "desired_count" {
  type        = number
  description = "the count for ecs service tasks when loaded"
  default     = 2
}

variable "vpc-id" {
  type        = string
  description = "the vpc-id from the vpc module"
}

variable "alb-sg" {
  type        = string
  description = "alb security group being used in ecs sg rules"
}

variable "container-port" {
  type        = number
  description = "the port of the container"
  default     = 8080
}

variable "privsubnet-az1" {
  type        = string
  description = "the private subnet for the first az where ecs will be"
}

variable "privsubnet-az2" {
  type        = string
  description = "the private subnet for the second az where ecs will be"
}

variable "evaluation_periods" {
  type        = number
  description = "the number of times the metric will be evaluated for cloudwatch"
  default     = 2
}

variable "period" {
  type        = number
  description = "the number of seconds for checking metrics"
  default     = 60
}

variable "threshold" {
  type        = number
  description = "the threshold for the cloudwatch monitoring"
  default     = 80
}

variable "comparison_operator" {
  type        = string
  description = "the comparison operator for the value that is being evaluated"
  default     = "GreaterThanOrEqualToThreshold"
}

variable "metric_name" {
  type        = string
  description = "the metric that is being monitored"
  default     = "CPUUtilization"
}

variable "namespace" {
  type        = string
  description = "name space for the application"
  default     = "AWS/ECS"
}

variable "statistic" {
  type        = string
  description = "stat value being checked against the value"
  default     = "Average"
}

variable "retention_in_days" {
  type        = number
  description = "the number of days cloudwatch logs will remain active before deleted"
  default     = 3
}