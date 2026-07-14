variable "hosted_zone_id" {
  type        = string
  description = "Route 53 hosted zone ID for ironlabs.online"
}

variable "alb_dns_name" {
  type        = string
  description = "The ALB's own DNS name — CNAME target for both records"
}

variable "name" {
  type        = string
  description = "Project/environment name used in resource naming"
}

variable "record_type" {
    type = string
    default = "CNAME"
  
}

variable "ttl" {
  type = number
  default = 60
}

variable "hosted_zone" { type = string }

variable "vpc_id" { type = string }

variable "domain_name" {
  type    = string
  default = "internal.project1.alex"
}

variable "db_primary_instance_id" { type = string }

variable "db_primary_ip" { type = string }

variable "db_secondary_ip" { type = string }