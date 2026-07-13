output "my_ip" {
  value = local.my_ip_cidr
}

output "alb_dns_name" {
  value = module.alb_web.alb_dns_name

}

output "public_ip_web_1a" {
  value = module.instances_1a.web_public_ip
}

output "private_ip_server_1a" {
  value = module.instances_1a.server_private_ip
}

output "private_ip_db_1a" {
  value = module.instances_1a.db_private_ip
}

output "public_ip_web_1b" {
  value = module.instances_1b.web_public_ip
}

output "private_ip_server_1b" {
  value = module.instances_1b.server_private_ip
}

output "private_ip_db_1b" {
  value = module.instances_1b.db_private_ip
}

output "vote_fqdn" {
  value = module.dns.vote_fqdn
}

output "result_fqdn" {
  value = module.dns.result_fqdn
}