# This file contains all the variable's definition

variable "cidr_vpc" {
    description = "IP range of the vpc"
    type = string
}

variable "cidr_public_subnet" {
    description = "IP range of the public subnet"
    type = string
}

variable "cidr_private_subnet" {
    description = "IP range of the private subnet"
    type = string
}

variable "availability_zone" {
    description = "availability zone"
    type = string
}