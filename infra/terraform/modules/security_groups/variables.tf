variable "name" {
  type        = string
  description = "Project/environment name used in resource naming"
}

variable "vpc_id" {
  type        = string
  description = "VPC all security groups live in"
}

variable "allowed_cidr_ipv4" {
  type        = string
  description = "CIDR allowed for public-facing ingress (ALB HTTP) and used for egress rules"
}

variable "my_ip_cidr" {
  type        = string
  description = "Your IP /32, used to restrict SSH ingress on the web (bastion) security group"
}

variable "http_port" {
  type    = number
  default = 80
}

variable "ssh_port" {
  type    = number
  default = 22
}

variable "redis_port" {
  type    = number
  default = 6379
}

variable "postgres_port" {
  type    = number
  default = 5432
}

variable "ingress_protocol" {
  type    = string
  default = "tcp"
}

variable "egress_ip_protocol" {
  type    = string
  default = "-1"
}


variable "alb_sg_description" {
  type    = string
  default = "Allow inbound HTTP from the internet to the ALB"
}


variable "web_sg_description" {
  type    = string
  default = "Web/bastion instances: HTTP from ALB, SSH from admin IP"
}


variable "server_sg_description" {
  type    = string
  default = "App/server instances: traffic from web SG only"
}

variable "db_sg_name" {
  type    = string
  default = null
}

variable "db_sg_description" {
  type    = string
  default = "Database instances: postgres from web + server SGs"
}

variable "vote_port" {
  description = "Port running the vote container"
  type = number
}

variable "result_port" {
  description = "Port running the result container"
  type = number
}

variable "subnet_1b_cidr_block" {
  type = string
}