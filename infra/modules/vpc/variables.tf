variable "cidr_vpc" {
  type        = string
  description = "the cidr chosen for the vpc"
  default     = "10.0.0.0/22"
}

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

variable "cidr-publicsubnet-az1" {
  type        = string
  description = "the cidr for the public subnet in first region"
  default     = "10.0.0.0/24"
}


variable "cidr-publicsubnet-az2" {
  type        = string
  description = "the cidr for the public subnet in the second region"
  default     = "10.0.1.0/24"
}

variable "cidr-privsubnet-az1" {
  type        = string
  description = "the cidr for the public subnet in the second region"
  default     = "10.0.2.0/24"
}


variable "cidr-privsubnet-az2" {
  type        = string
  description = "the cidr for the public subnet in the second region"
  default     = "10.0.3.0/24"
}

variable "avzone1" {
  type        = string
  description = "the first availability zone where resources will de deployed"
  default     = "eu-west-2a"
}

variable "avzone2" {
  type        = string
  description = "the second availability zone where resources will de deployed"
  default     = "eu-west-2b"
}

variable "cidr_route" {
  type        = string
  description = "the cider block value for routing"
  default     = "0.0.0.0/0"
}
