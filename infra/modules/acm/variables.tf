variable "validation_method" {
  type        = string
  description = "the validation type used for domains"
  default     = "DNS"
}

variable "name" {
  type        = string
  description = "the name of the hosted zone"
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
  description = "zone id of the domain"

}