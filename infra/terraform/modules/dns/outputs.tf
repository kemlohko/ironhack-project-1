output "vote_fqdn" {
  value = aws_route53_record.vote.fqdn
}

output "result_fqdn" {
  value = aws_route53_record.result.fqdn
}

output "db_write_endpoint" {
  value = "db.${var.domain_name}"
}