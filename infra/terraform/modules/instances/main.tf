# This module generates 3 AWS instances (web, server, database)

# Ubuntu 26 LTS
data "aws_ami" "image" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -------------------------------------------------------------------------
# The web instance will as Bastion to configure the server and the database
# NOTE: Secure Copy the ssh key to the bastion for later ssh
# -------------------------------------------------------------------------

resource "aws_instance" "web" {
  ami                     = data.aws_ami.image.id
  instance_type           = var.instance_type
  subnet_id               = var.public_subnet_id
  vpc_security_group_ids  = [var.web_sg_id]
  key_name                = var.key_name

  tags = {
    Name = "project-1-web-${var.name}-${var.availability_zone}"
  }
}

resource "aws_instance" "server" {
  ami                     = data.aws_ami.image.id
  instance_type           = var.instance_type
  subnet_id               = var.private_subnet_id
  vpc_security_group_ids  = [var.server_sg_id]
  key_name                = var.key_name # Secure Copy the key to the bastion for later ssh

  tags = {
    Name = "project-1-server-${var.name}-${var.availability_zone}"
  }
}

resource "aws_instance" "database" {
  ami                     = data.aws_ami.image.id
  instance_type           = var.instance_type
  subnet_id               = var.private_subnet_id
  vpc_security_group_ids  = [var.db_sg_id]
  key_name                = var.key_name

  tags = {
    Name = "project-1-database-${var.name}-${var.availability_zone}"
  }
}
