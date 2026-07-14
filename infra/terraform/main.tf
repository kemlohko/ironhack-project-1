# Dynamically get my IP
data "http" "my_ip" {
  url = "https://checkip.amazonaws.com"
}

locals {
  my_ip_cidr = "${chomp(data.http.my_ip.response_body)}/32"
}

# -------------------------------------------------------------------
# Import the VPC module
# -------------------------------------------------------------------

module "main_vpc" {
  source            = "./modules/vpc"
  vpc_cidr_block    = var.vpc_cidr_block
  allowed_cidr_ipv4 = var.allowed_cidr_ipv4
  name              = var.name
}

# -------------------------------------------------------------------
# Import the Subnet module
# ------------------------------------------------------------------- 

module "subnets_us-east-1a" {
  source                    = "./modules/subnets"
  name                      = var.name
  vpc_id                    = module.main_vpc.vpc_id
  allowed_cidr_ipv4         = var.allowed_cidr_ipv4
  public_rt_id              = module.main_vpc.public_rt_id
  public_subnet_cidr_block  = var.public_subnet_1a_cidr_block
  private_subnet_cidr_block = var.private_subnet_1a_cidr_block
  availability_zone         = var.availability_zone_1a
}

module "subnets_us-east-1b" {
  source                    = "./modules/subnets"
  name                      = var.name
  vpc_id                    = module.main_vpc.vpc_id
  allowed_cidr_ipv4         = var.allowed_cidr_ipv4
  public_rt_id              = module.main_vpc.public_rt_id
  public_subnet_cidr_block  = var.public_subnet_1b_cidr_block
  private_subnet_cidr_block = var.private_subnet_1b_cidr_block
  availability_zone         = var.availability_zone_1b
}

# -------------------------------------------------------------------
# Security Groups
# -------------------------------------------------------------------

module "security" {
  source               = "./modules/security_groups"
  my_ip_cidr           = local.my_ip_cidr
  name                 = var.name
  allowed_cidr_ipv4    = var.allowed_cidr_ipv4
  vpc_id               = module.main_vpc.vpc_id
  vote_port            = var.vote_port
  result_port          = var.result_port
  subnet_1b_cidr_block = var.private_subnet_1b_cidr_block
}

# -------------------------------------------------------------------
# Instances
# -------------------------------------------------------------------

module "instances_1a" {
  source            = "./modules/instances"
  name              = var.name
  key_name          = aws_key_pair.my_key.key_name
  instance_type     = var.instance_type
  public_subnet_id  = module.subnets_us-east-1a.public_subnet_id
  private_subnet_id = module.subnets_us-east-1a.private_subnet_id
  web_sg_id         = module.security.web_sg_id
  server_sg_id      = module.security.server_sg_id
  db_sg_id          = module.security.db_sg_id
  availability_zone = var.availability_zone_1a
}

module "instances_1b" {
  source            = "./modules/instances"
  name              = var.name
  key_name          = aws_key_pair.my_key.key_name
  instance_type     = var.instance_type
  public_subnet_id  = module.subnets_us-east-1b.public_subnet_id
  private_subnet_id = module.subnets_us-east-1b.private_subnet_id
  web_sg_id         = module.security.web_sg_id
  server_sg_id      = module.security.server_sg_id
  db_sg_id          = module.security.db_sg_id
  availability_zone = var.availability_zone_1b
}


# -------------------------------------------------------------------
# Application Load Balancer
# -------------------------------------------------------------------

module "alb_web" {
  source      = "./modules/loadbalancer"
  vpc_id      = module.main_vpc.vpc_id
  alb_sg_id   = module.security.alb_sg_id
  vote_port   = var.vote_port
  result_port = var.result_port
  name        = var.name
  hosted_zone = var.hosted_zone
  public_instances_ids = {
    (var.availability_zone_1a) = module.instances_1a.web_public_id
    (var.availability_zone_1b) = module.instances_1b.web_public_id
  }
  public_subnet_ids = [
    module.subnets_us-east-1a.public_subnet_id,
    module.subnets_us-east-1b.public_subnet_id
  ]

}


# -------------------------------------------------------------------
# Application Load Balancer
# -------------------------------------------------------------------

module "dns" {
  source                 = "./modules/dns"
  name                   = var.name
  vpc_id                 = module.main_vpc.vpc_id
  hosted_zone_id         = var.hosted_zone_id
  hosted_zone            = var.hosted_zone
  alb_dns_name           = module.alb_web.alb_dns_name
  db_primary_instance_id = module.instances_1a.db_instance_id
  db_primary_ip          = module.instances_1a.db_private_ip
  db_secondary_ip        = module.instances_1b.db_private_ip
}

# ---------------------------------------------------------------------------
# SSH and register key pair with AWS
# Save the private key locally as a .pem file
# NOTE: make sure add the .pem file in .gitignore
# ---------------------------------------------------------------------------

resource "tls_private_key" "ed25519" {
  algorithm = "ED25519"
}

resource "aws_key_pair" "my_key" {
  key_name   = "${var.name}-ssh-key"
  public_key = tls_private_key.ed25519.public_key_openssh
}

# NOTE: Add the private key to the SSH Agent for proxy jump
resource "local_file" "private_key" {
  content         = tls_private_key.ed25519.private_key_openssh
  filename        = pathexpand("~/.ssh/${var.name}-ssh-key.pem")
  file_permission = "0400" # Only read permission required bs SS
}

# ---------------------------------------------------------------------------
# Generate ansible inventory
# ---------------------------------------------------------------------------

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"

  content = templatefile("${path.module}/templates/inventory.tpl", {
    web_1a_ip = module.instances_1a.web_public_ip
    web_1b_ip = module.instances_1b.web_public_ip

    server_1a_ip = module.instances_1a.server_private_ip
    server_1b_ip = module.instances_1b.server_private_ip

    db_1a_ip = module.instances_1a.db_private_ip
    db_1b_ip = module.instances_1b.db_private_ip

    db_write_host = module.dns.db_write_endpoint

    ssh_user = "ubuntu"

    key_path = abspath(local_file.private_key.filename)
  })
}






