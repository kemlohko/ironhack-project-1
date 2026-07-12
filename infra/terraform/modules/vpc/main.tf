# This file create a VPC

# -------------------------------------------------------------------
# VPC
# -------------------------------------------------------------------
resource "aws_vpc" "main" {
    cidr_block = var.vpc_cidr_block
    enable_dns_hostnames = true
    enable_dns_support = true

    tags = {
        Name = "project-1-${var.name}"
    }
  
}

# -------------------------------------------------------------------
# Internet Gateway
# -------------------------------------------------------------------

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.main.id

    tags = {
        Name = "project-1-igw-${var.name}"
    }
}

# -------------------------------------------------------------------
# Public route table: Redirect every destination that does not match the vpc cidr block to the internet gateway
# -------------------------------------------------------------------

resource "aws_route_table" "public_rt" {
    vpc_id = aws_vpc.main.id

    route {
        cidr_block = var.allowed_cidr_ipv4
        gateway_id = aws_internet_gateway.igw.id
    }

    tags = {
      Name = "project-1-public-route-${var.name}" 
    }
}