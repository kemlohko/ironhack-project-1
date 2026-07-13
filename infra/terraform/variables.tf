# This file contains all the variable's definition
variable "name" {
  type        = string
  description = "Project/environment name used in resource naming"
  default     = "alex"
}

variable "vpc_cidr_block" {
  description = "CIDR_Block for VPC Configuration"
  type        = string
  default     = "10.1.0.0/16"
}

variable "public_subnet_1a_cidr_block" {
  description = "CIDR_Block definition of the public subnet"
  type        = string
  default     = "10.1.1.0/24"
}

variable "private_subnet_1a_cidr_block" {
  description = "CIDR_Block definition of the private subnet"
  type        = string
  default     = "10.1.2.0/24"
}

variable "public_subnet_1b_cidr_block" {
  description = "CIDR_Block definition of the public subnet"
  type        = string
  default     = "10.1.3.0/24"
}

variable "private_subnet_1b_cidr_block" {
  description = "CIDR_Block definition of the private subnet"
  type        = string
  default     = "10.1.4.0/24"
}

variable "availability_zone_1a" {
  description = "Availability zone"
  type        = string
  default     = "us-east-1a"
}

variable "availability_zone_1b" {
  description = "Availability zone"
  type        = string
  default     = "us-east-1b"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "allowed_cidr_ipv4" {
  type        = string
  description = "CIDR allowed for public-facing ingress (ALB HTTP) and used for egress rules"
  default     = "0.0.0.0/0"
}

variable "vote_port" {
  description = "Port running the vote container"
  type        = number
  default     = 8080
}

variable "result_port" {
  description = "Port running the result container"
  type        = number
  default     = 8081
}

variable "hosted_zone_id" {
  type        = string
  default     = "Z042372728MB5VI4H04IG" # aws route53 list-hosted-zones-by-name --dns-name ironlabs.online. --query 'HostedZones[0].Id' --output text
  description = "Route 53 hosted zone ID for ironlabs.online"
}

variable "hosted_zone" {
  type    = string
  default = "ironlabs.online"
}
