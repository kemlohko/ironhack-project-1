# This module creates two DNS records: 1 for vote and 1 for result

resource "aws_route53_record" "vote" {
  zone_id = var.hosted_zone_id
  name = "vote.${var.name}.${var.hosted_zone}"
  type = var.record_type
  ttl = var.ttl
  records = [ var.alb_dns_name ]
}

resource "aws_route53_record" "result" {
  zone_id = var.hosted_zone_id
  name = "result.${var.name}.${var.hosted_zone}"
  type = var.record_type
  ttl = var.ttl
  records = [ var.alb_dns_name ]
}

