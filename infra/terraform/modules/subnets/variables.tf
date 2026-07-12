
variable "name" {
  type        = string
  description = "Project/environment name used in resource naming"
}

variable "public_subnet_cidr_block" {
    description = "CIDR_Block definition of the public subnet"
    type = string
}

variable "private_subnet_cidr_block" {
    description = "CIDR_Block definition of the private subnet"
    type = string
}

variable "availability_zone" {
    type = string
}

variable "vpc_id" {
    description = "ID of the VPC, from modules/VPC"
    type = string
}

variable "public_rt_id" {
    description = "ID of the public route, from modules/VPC"
    type = string
}

variable "allowed_cidr_ipv4" {
  type        = string
  description = "CIDR allowed for public-facing ingress (ALB HTTP) and used for egress rules"
}