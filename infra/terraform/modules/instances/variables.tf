# This file contains all the variable's definition
variable "name" {
  type        = string
  description = "Project/environment name used in resource naming"
}

variable "key_name" {
    description = "Name of the public key"
    type = string
}

variable "instance_type" {
    description = "EC2 instance type"
    type = string
}


variable "public_subnet_id" {
    description = "ID of the Public Subnet,from modules/subnets "
    type = string
  
}

variable "private_subnet_id" {
    description = "ID of the Private subnet, from modules/subnets"
    type = string
  
}

variable "web_sg_id" {
  type        = string
  description = "Security group ID for the web instance, from modules/security"
}

variable "server_sg_id" {
  type        = string
  description = "Security group ID for the server instance, from modules/security"
}

variable "db_sg_id" {
  type        = string
  description = "Security group ID for the database instance, from modules/security"
}

variable "availability_zone" {
  type        = string
  description = "Used to keep instance Name tags unique across AZ-scoped module calls"
}
