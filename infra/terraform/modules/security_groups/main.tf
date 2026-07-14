# This module creates all security groups for the project. Created once
# at root and shared across AZ-scoped instance modules — avoids the
# duplicate-name collision you'd get from creating SGs inside a module
# that's instantiated per AZ.

locals {
  alb_sg_name    =  "project-1-alb-sg-${var.name}"
  web_sg_name    =  "project-1-web-sg-${var.name}"
  server_sg_name =  "project-1-server-sg-${var.name}"
  db_sg_name     =  "project-1-db-sg-${var.name}"
}

# ---------------------------------------------------------------------------
# ALB security group: internet -> ALB on HTTP
# ---------------------------------------------------------------------------

resource "aws_security_group" "alb_sg" {
  name        = local.alb_sg_name
  description = var.alb_sg_description
  vpc_id      = var.vpc_id

  tags = {
    Name = local.alb_sg_name
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_from_internet" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4          = var.allowed_cidr_ipv4
  from_port          = var.http_port
  to_port            = var.http_port
  ip_protocol        = var.ingress_protocol
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_from_alb" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4          = var.allowed_cidr_ipv4
  ip_protocol        = var.egress_ip_protocol
}

# ---------------------------------------------------------------------------
# Web security group (bastion): HTTP from the ALB, SSH from your IP
# ---------------------------------------------------------------------------

resource "aws_security_group" "web_sg" {
  name        = local.web_sg_name
  description = var.web_sg_description
  vpc_id      = var.vpc_id

  tags = {
    Name = local.web_sg_name
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_vote_from_alb" {
  security_group_id            = aws_security_group.web_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id # This allow http ingress just from the alb
  from_port                    = var.vote_port
  to_port                      = var.vote_port
  ip_protocol                  = var.ingress_protocol
}

resource "aws_vpc_security_group_ingress_rule" "allow_result_from_alb" {
  security_group_id            = aws_security_group.web_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id # This allow http ingress just from the alb
  from_port                    = var.result_port
  to_port                      = var.result_port
  ip_protocol                  = var.ingress_protocol
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ipv4" {
  security_group_id = aws_security_group.web_sg.id
  cidr_ipv4          = var.my_ip_cidr # Allow SSH just from admin computer
  from_port          = var.ssh_port
  to_port            = var.ssh_port
  ip_protocol        = var.ingress_protocol
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_from_web" {
  security_group_id = aws_security_group.web_sg.id
  cidr_ipv4          = var.allowed_cidr_ipv4
  ip_protocol        = var.egress_ip_protocol
}

# ---------------------------------------------------------------------------
# Server security group (private): app port + SSH from web SG only
# ---------------------------------------------------------------------------

resource "aws_security_group" "server_sg" {
  name        = local.server_sg_name
  description = var.server_sg_description
  vpc_id      = var.vpc_id

  tags = {
    Name = local.server_sg_name
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_web_to_server" {
  security_group_id            = aws_security_group.server_sg.id
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = var.redis_port
  to_port                      = var.redis_port
  ip_protocol                  = var.ingress_protocol # TCP
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_from_web_to_server" {
  security_group_id            = aws_security_group.server_sg.id
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = var.ssh_port
  to_port                      = var.ssh_port
  ip_protocol                  = var.ingress_protocol # TCP
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_from_server" {
  security_group_id = aws_security_group.server_sg.id
  cidr_ipv4          = var.allowed_cidr_ipv4
  ip_protocol        = var.egress_ip_protocol
}

# ---------------------------------------------------------------------------
# DB security group (private): postgres from web + server SGs, SSH from web
# ---------------------------------------------------------------------------

resource "aws_security_group" "db_sg" {
  name        = local.db_sg_name
  description = var.db_sg_description
  vpc_id      = var.vpc_id

  tags = {
    Name = local.db_sg_name
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_web_to_db" {
  security_group_id            = aws_security_group.db_sg.id
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = var.postgres_port
  to_port                      = var.postgres_port
  ip_protocol                  = var.ingress_protocol
}

resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_server_to_db" {
  security_group_id            = aws_security_group.db_sg.id
  referenced_security_group_id = aws_security_group.server_sg.id
  from_port                    = var.postgres_port
  to_port                      = var.postgres_port
  ip_protocol                  = var.ingress_protocol
}

resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_secondary_db_to_primary_db" {
  security_group_id = aws_security_group.db_sg.id
  from_port = var.postgres_port
  to_port = var.postgres_port
  cidr_ipv4 = var.subnet_1b_cidr_block
  ip_protocol = var.ingress_protocol
  
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_from_web_to_db" {
  security_group_id            = aws_security_group.db_sg.id
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = var.ssh_port
  to_port                      = var.ssh_port
  ip_protocol                  = var.ingress_protocol
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_from_db" {
  security_group_id = aws_security_group.db_sg.id
  cidr_ipv4          = var.allowed_cidr_ipv4
  ip_protocol        = var.egress_ip_protocol
}