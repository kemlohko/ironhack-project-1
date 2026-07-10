# This file generate 3 AWS instances (web, server, database) plus supporting 
# security groups and SSH key pair

module "vpc" {
    source = "../networking"
    cidr_vpc = var.cidr_vpc
    cidr_public_subnet = var.cidr_public_subnet
    cidr_private_subnet = var.cidr_private_subnet
    availability_zone = var.availability_zone
}

# ---------------------------------------------------------------------------
# AMIs
# ---------------------------------------------------------------------------

# AMI for web / app instances
data "aws_ami" "image" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# ---------------------------------------------------------------------------
# Instances
# ---------------------------------------------------------------------------

# Public instance 
resource "aws_instance" "web" {
    ami = data.aws_ami.image.id
    instance_type = var.instance_type
    subnet_id = module.vpc.public_subnet_id
    vpc_security_group_ids = [ aws_security_group.allow_http_ssh.id ]
    key_name = aws_key_pair.my_key.key_name

    tags = {
        Name = "project-1-web-${var.name}"
    }
}

# Private instances
resource "aws_instance" "server" {
  ami = data.aws_ami.image.id
  instance_type = var.instance_type
  subnet_id = module.vpc.private_subnet_id
  vpc_security_group_ids = [ aws_security_group.server-sg.id ]

  tags = {
    Name = "project-1-server-${var.name}"
  }
}

resource "aws_instance" "database" {
  ami = data.aws_ami.image.id
  instance_type = var.instance_type
  subnet_id = module.vpc.private_subnet_id
  vpc_security_group_ids = [ aws_security_group.db-sg.id ]

  tags = {
    Name = "project-1-database-${var.name}"
  }
}

# ---------------------------------------------------------------------------
# Web security group (public-facing: HTTP + SSH from allowed CIDR)
# ---------------------------------------------------------------------------

# AWS security group for public subnet (The web instance will be use as bastion)
resource "aws_security_group" "allow_http_ssh" {
  name        = var.web_sg_name
  description = var.web_sg_description
  vpc_id      = module.vpc.vpc_id

  tags = {
    Name = var.web_sg_name
  }
}

# Allow HTTP inbound traffic from any source
resource "aws_vpc_security_group_ingress_rule" "allow_http_ipv4" {
  security_group_id = aws_security_group.allow_http_ssh.id
  cidr_ipv4         = var.allowed_cidr_ipv4
  from_port         = var.http_port
  ip_protocol       = var.ingress_protocol
  to_port           = var.http_port
}

# Allow SSH inbound from my computer only
resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ipv4" {
  security_group_id = aws_security_group.allow_http_ssh.id
  cidr_ipv4         = local.my_ip_cidr
  from_port         = var.ssh_port
  ip_protocol       = var.ingress_protocol
  to_port           = var.ssh_port
}

# Allow outbound traffic to any destination (0.0.0.0/0)
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_http_ssh.id
  cidr_ipv4         = var.allowed_cidr_ipv4
  ip_protocol       = var.egress_ip_protocol # semantically equivalent to all ports
}

# ---------------------------------------------------------------------------
# Server security group (private: SSH from web SG, app port from web SG)
# ---------------------------------------------------------------------------

resource "aws_security_group" "server-sg" {
    name = var.server_sg_name
    description = var.server_sg_description
    vpc_id = module.vpc.vpc_id

    tags = {
        Name = var.server_sg_name
    }
}

# App traffic (e.g. redis) allowed only from the web security group,
# not the entire public subnet CIDR.
resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_web_to_server" {
  security_group_id = aws_security_group.server-sg.id
  referenced_security_group_id = aws_security_group.allow_http_ssh.id # This restraint the allowed cidr to just the instance delacring/using the allow_http_ssh sg
  from_port = var.redis_port
  to_port = var.redis_port
  ip_protocol = "tcp"
}

# SSH from the web instance (bastion-style hop: you SSH into web, then
# from web into server) — without this rule you have no way to reach
# the server instance at all.
resource "aws_vpc_security_group_ingress_rule" "allow_ssh_from_web_to_server" {
  security_group_id = aws_security_group.server-sg.id
  referenced_security_group_id = aws_security_group.allow_http_ssh.id
  from_port = var.ssh_port
  to_port = var.ssh_port
  ip_protocol = "tcp"
}

# Allow outbound traffic to any destination (0.0.0.0/0)
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.server-sg.id
  cidr_ipv4         = var.allowed_cidr_ipv4
  ip_protocol       = var.egress_ip_protocol # semantically equivalent to all ports
}

# ---------------------------------------------------------------------------
# DB security group (private: postgres from server SG only)
# ---------------------------------------------------------------------------

resource "aws_security_group" "db-sg" {
    name = var.db_sg_name
    description = var.db_sg_description
    vpc_id = module.vpc.vpc_id

    tags = {
        Name = var.db_sg_name
    }
}

# DB traffic should come from the server and also from the result web app
resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_web_to_db" {
  security_group_id = aws_security_group.db-sg.id
  referenced_security_group_id = aws_security_group.allow_http_ssh
  from_port = var.postgres_port
  to_port = var.postgres_port
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_server_to_db" {
  security_group_id = aws_security_group.db-sg.id
  referenced_security_group_id = aws_security_group.server-sg.id
  from_port = var.postgres_port
  to_port = var.postgres_port
  ip_protocol = "tcp"
}

# SSH into the DB instance directly from the web bastion
resource "aws_vpc_security_group_ingress_rule" "allow_ssh_from_web_to_db" {
  security_group_id = aws_security_group.db-sg.id
  referenced_security_group_id = aws_security_group.allow_http_ssh.id
  from_port = var.ssh_port
  to_port = var.ssh_port
  ip_protocol = "tcp"
}

# Allow outbound traffic to any destination (0.0.0.0/0)
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.db-sg
  cidr_ipv4         = var.allowed_cidr_ipv4
  ip_protocol       = var.egress_ip_protocol # semantically equivalent to all ports
}

# ---------------------------------------------------------------------------
# SSH key pair
# ---------------------------------------------------------------------------

# Generates a secure private key
resource "tls_private_key" "ed25519" {
    algorithm = "ED25519"
}

# Registers the public key with AWS
resource "aws_key_pair" "my_key" {
  key_name = "${var.name}-ssh-key"
  public_key = tls_private_key.ed25519.public_key_openssh
}

# Saves the private key locally as a .pem file
# NOTE: make sure add it in .gitignore
resource "local_file" "private_key" {   
    content = tls_private_key.ed25519.private_key_openssh
    filename = "${path.module}/${var.name}-ssh-key.pem"
    file_permission = "0400" # Only read permission required bs SSH
  
}

# Dynamically get my IP
data "http" "my_ip" {
    url = "https://checkip.amazonaws.com"
}

locals {
  my_ip_cidr = "${chomp(data.http.my_ip.response_body)}/32"
}
