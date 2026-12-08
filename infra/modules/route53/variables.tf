variable "domain-name" {
  type        = string
  description = "the domain name for the hosted zon"
  default     = "tm.abdulecs.co.uk"
}

variable "record-name" {
  type        = string
  description = "the dns record pointing to alb"
  default     = "tm.abdulecs.co.uk"
}

variable "project_name" {
  type        = string
  description = "the project name of the application being deployed"
}

variable "environment" {
  type        = string
  description = "The environment of the application is currently in"
}

variable "zone_id" {
  type        = string
  description = "zone id of the alb that is hosted"
}

variable "alb_dns_name" {
  type        = string
  description = "dns name for the alb"
}