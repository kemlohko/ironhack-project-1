# This file contains all the variable's definition
variable "name" {
    description = "My name"
    type = string
    default = "alex"
  
}

variable "cidr_vpc" {
    description = "CIDR_Block for VPC Configuration"
    type = string
    default = "10.1.0.0/16"
}

variable "cidr_public_subnet" {
    description = "CIDR_Block definition of the public subnet"
    type = string
    default = "10.1.1.0/24"
}

variable "cidr_private_subnet" {
    description = "CIDR_Block definition of the private subnet"
    type = string
    default = "10.1.2.0/24"
}

variable "availability_zone" {
    description = "Availability zone"
    type = string
    default = "us-east-1a"
}

variable "instance_type" {
    description = "EC2 instance type"
    type = string
    default = "t3.micro"
}

variable "web_sg_name" {
    description = "Name of the web security group (also used for its Name tag)."
    type        = string
    default     = "allow_http_ssh"
}

variable "web_sg_description" {
    description = "Description of the web security group."
    type        = string
    default     = "Allow HTTP & SSH inbound traffic and all outbound traffic"
}

variable "allowed_cidr_ipv4" {
  description = "CIDR block allowed for inbound HTTP/SSH and outbound traffic."
  type        = string
  default     = "0.0.0.0/0"
}

variable "http_port" {
  description = "TCP port used for HTTP ingress."
  type        = number
  default     = 80
}

variable "ingress_protocol" {
  description = "IP protocol used for the HTTP and SSH ingress rules."
  type        = string
  default     = "tcp"
}

variable "ssh_port" {
  description = "TCP port used for SSH ingress."
  type        = number
  default     = 22
}

variable "egress_ip_protocol" {
  description = "IP protocol for the egress rule (-1 = all protocols)."
  type        = string
  default     = "-1"
}

variable "redis_port" {
    description = "Port running redis"
    type = number
    default = 6379
}

variable "postgres_port" {
    description = "Port running postgres"
    type = number
    default = 5432
}

variable "server_sg_name" {
  description = "Name of the server security group (also used for its Name tag)."
    type        = string
    default     = "allow_http_ssh"
}

variable "server_sg_description" {
    description = "Description of the security group."
    type        = string
    default     = "Allow HTTP & SSH inbound traffic and all outbound traffic"
}

variable "db_sg_name" {
    description = "Name of the DB security group (also used for its Name tag)."
    type        = string
    default     = "allow_http_ssh"
}

variable "db_sg_description" {
    description = "Description of the security group."
    type        = string
    default     = "Allow HTTP & SSH inbound traffic and all outbound traffic"
}