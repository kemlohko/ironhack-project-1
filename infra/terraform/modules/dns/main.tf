# This module creates two DNS records: 1 for vote and 1 for result

data "aws_region" "current" {}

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

resource "aws_route53_zone" "internal" {
  name = var.domain_name
  vpc {
    vpc_id = var.vpc_id
  }

  tags = {
    Name = "project-1-internal-zone-${var.name}"
  }  
}

resource "aws_cloudwatch_metric_alarm" "primary_db_status" {
  alarm_name = "project-1-db-primary-status-${var.name}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods = 2
  metric_name = "StatusCheckFailed_Instance"
  namespace = "AWS/EC2"
  period = 60
  statistic = "Maximum"
  threshold = 0
  alarm_description = "Fires when the primary DB instance fails EC2 status checks"

  dimensions = {
    InstanceId = var.db_primary_instance_id
  } 
}

resource "aws_route53_health_check" "primary_db" {
  type = "CLOUDWATCH_METRIC"
  cloudwatch_alarm_name = aws_cloudwatch_metric_alarm.primary_db_status.alarm_name
  cloudwatch_alarm_region = data.aws_region.current.name
  insufficient_data_health_status = "Unhealthy"
  tags = {
    Name = "project-1-db-primary-healthcheck-${var.name}"
  }
}

resource "aws_route53_record" "db_primary" {
  zone_id = aws_route53_zone.internal.zone_id
  name = "db.${var.domain_name}"
  type = "A"
  ttl = 30
  records = [ var.db_primary_ip ]
  set_identifier = "primary"

  failover_routing_policy {
    type = "PRIMARY"
  }
  health_check_id = aws_route53_health_check.primary_db.id
}

resource "aws_route53_record" "db_secondary" {
  zone_id = aws_route53_zone.internal.zone_id
  name = "db.${var.domain_name}"
  type = "A"
  ttl = 30
  records = [ var.db_secondary_ip ]
  set_identifier = "secondary"

  failover_routing_policy {
    type = "SECONDARY"
  }
}