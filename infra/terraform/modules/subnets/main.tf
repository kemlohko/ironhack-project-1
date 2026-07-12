# This file create a public subnet, a private subnet, NAT ...

# -------------------------------------------------------------------
# Public subnet: Internet facing (Need IP, IGW)
# -------------------------------------------------------------------

resource "aws_subnet" "public_subnet" {
    vpc_id = var.vpc_id
    cidr_block = var.public_subnet_cidr_block
    availability_zone = var.availability_zone
    map_public_ip_on_launch = true
    
    tags = {
      Name = "project-1-public-subnet-${var.name}"
    }
  
}

# -------------------------------------------------------------------
# Private subnet: No IP, Need NAT for outbound traffic
# -------------------------------------------------------------------

resource "aws_subnet" "private_subnet" {
    vpc_id = var.vpc_id
    cidr_block = var.private_subnet_cidr_block
    availability_zone = var.availability_zone
    map_public_ip_on_launch = false # Because private subnet

    tags = {
      Name = "project-1-private-subnet-${var.name}"
    }
  
}

# -------------------------------------------------------------------
# Elastic IP for the NAT Gateway
# -------------------------------------------------------------------

resource "aws_eip" "nat_eip" {
    domain = "vpc"

    tags = {
        Name = "project-1-nat-eip-${var.name}-${var.availability_zone}"
    }
  
}

# -------------------------------------------------------------------
# NAT Gateway must reside inside a public subnet in order to have access to the IWG
# --------------------------------------------------------------
resource "aws_nat_gateway" "nat" {
    allocation_id = aws_eip.nat_eip.id
    subnet_id = aws_subnet.public_subnet.id
    
    tags = {
        Name = "project-1-nat-${var.name}-${var.availability_zone}"
    }
}

# -------------------------------------------------------------------
# Private route table: Redirect outbound traffic to NAT Gateway
# -------------------------------------------------------------------

resource "aws_route_table" "private_rt" {
    vpc_id = var.vpc_id

    route {
        cidr_block = var.allowed_cidr_ipv4
        nat_gateway_id = aws_nat_gateway.nat.id
    }

    tags = {
      Name = "project-1-private-route-${var.name}-${var.availability_zone}"
    }
  
}

# -------------------------------------------------------------------
# Route table associations
# -------------------------------------------------------------------

resource "aws_route_table_association" "public_rt_assoc" {
    subnet_id = aws_subnet.public_subnet.id
    route_table_id = var.public_rt_id
}

resource "aws_route_table_association" "private_rt_assoc" {
    subnet_id = aws_subnet.private_subnet.id
    route_table_id = aws_route_table.private_rt.id
}

