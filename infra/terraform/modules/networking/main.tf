# This file create a VPC, a public subnet, a private subnet, IGW, NAT ...

# VPC
resource "aws_vpc" "main_vpc" {
    cidr_block = var.cidr_vpc
    enable_dns_support = true
    enable_dns_hostnames = true

    tags = {
        Name = "project-1-alex"
    }
  
}

# Public subnet
resource "aws_subnet" "public_subnet" {
    vpc_id = aws_vpc.main_vpc.id
    cidr_block = var.cidr_public_subnet
    availability_zone = var.availability_zone
    map_public_ip_on_launch = true
    
    tags = {
      Name = "project-1-public-subnet-alex"
    }
  
}

# Private subnet
resource "aws_subnet" "private_subnet" {
    vpc_id = aws_vpc.main_vpc.id
    cidr_block = var.cidr_private_subnet
    availability_zone = var.availability_zone
    map_public_ip_on_launch = false # Because private subnet

    tags = {
      Name = "project-1-private-subnet-alex"
    }
  
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.main_vpc.id
    tags = {
      Name = "project-1-igw-alex"
    }
  
}

# Elastic IP for the NAT Gateway
resource "aws_eip" "nat_eip" {
    domain = "vpc"

    tags = {
        Name = "project-1-nat-eip-alex"
    }
  
}

# NAT Gateway. Must reside inside a public subnet in order to have access to the IWG
resource "aws_nat_gateway" "nat" {
    allocation_id = aws_eip.nat_eip.id
    subnet_id = aws_subnet.public_subnet.id
    
    tags = {
        Name = "project-1-nat-alex"
    }

    depends_on = [ aws_internet_gateway.igw ]
}

# Public route table
resource "aws_route_table" "public_rt" {
    vpc_id = aws_vpc.main_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }

    tags = {
      Name = "project-1-public-route-alex" 
    }
}

# Private route table
resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.main_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat.id
    }

    tags = {
      Name = "project-1-private-route-alex"
    }
  
}

# Route table associations
resource "aws_route_table_association" "public_rt_assoc" {
    subnet_id = aws_subnet.public_subnet.id
    route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "private_rt_assoc" {
    subnet_id = aws_subnet.private_subnet.id
    route_table_id = aws_route_table.private_rt.id
}

