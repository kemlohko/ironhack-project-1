variable "name" {
  type        = string
  description = "Project/environment name used in resource naming"
  default     = "alex"
}

variable "vpc_cidr_block" {
  description = "CIDR_Block for VPC Configuration"
  type        = string
}

variable "allowed_cidr_ipv4" {
  type        = string
  description = "CIDR allowed for public-facing ingress (ALB HTTP) and used for egress rules"
}