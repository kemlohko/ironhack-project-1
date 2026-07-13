# This module creates an Application Load Balancer in front of the web tier
# The ALB acts as the reverse proxy and forward incoming http traffic on port 80 to either /vote or /result
# The actual container port remains private

# -------------------------------------------------------------------
# Application Load Balancer
# Must span at least 2 subnets in 2 different AZs
# ------------------------------------------------------------------

resource "aws_lb" "web_alb" {
    name = "project-1-alb-${var.name}"
    internal = false
    load_balancer_type = "application"
    security_groups = [ var.alb_sg_id ]
    subnets = var.public_subnet_ids

    tags = {
        Name = "project-1-alb-${var.name}"
    }
}

# -------------------------------------------------------------------
# Target group: where the ALB forwards traffic (web instances)
# -------------------------------------------------------------------

resource "aws_lb_target_group" "vote_tg" {
    name = "project-1-vote-tg-${var.name}"
    port = var.vote_port
    protocol = var.target_group_protocol # HTTP
    vpc_id = var.vpc_id
    load_balancing_algorithm_type = var.load_balancing_algorithm

    health_check {
      path = var.health_check_path
      protocol = var.target_group_protocol
      healthy_threshold = var.healthy_threshold
      unhealthy_threshold = var.unhealthy_threshold
      timeout = var.health_check_timeout
      interval = var.health_check_interval
    }

    tags = {
        Name = "project-1-vote-tg-${var.name}"
    }
  
}

resource "aws_lb_target_group" "result_tg" {
    name = "project-1-result-tg-${var.name}"
    port = var.result_port
    protocol = var.target_group_protocol # HTTP
    vpc_id = var.vpc_id
    load_balancing_algorithm_type = var.load_balancing_algorithm

    # The result app uses Socket.IO behind the load balancer
    # This makes the alb set its won cookie pinning a given browser
    # to the same backend instance for the cookie's lifetime
    stickiness {
      type = "lb_cookie"
      cookie_duration = 60
      enabled = true
    }

    health_check {
      path = var.health_check_path
      protocol = var.target_group_protocol
      healthy_threshold = var.healthy_threshold
      unhealthy_threshold = var.unhealthy_threshold
      timeout = var.health_check_timeout
      interval = var.health_check_interval
    }

    tags = {
        Name = "project-1-result-tg-${var.name}"
    }
  
}

resource "aws_lb_target_group_attachment" "vote" {
    for_each =  var.public_instances_ids
    target_group_arn = aws_lb_target_group.vote_tg.arn
    target_id =  each.value
    port = var.vote_port 
}

resource "aws_lb_target_group_attachment" "result" {
  for_each = var.public_instances_ids
  target_group_arn = aws_lb_target_group.result_tg.arn
  target_id = each.value
  port = var.result_port
}

# -------------------------------------------------------------------
# Single public listener on port 80 
# NOTE: The ALB uses path-based routing rules to act as a reverse proxy
# This can break the vote/result apps internal links assuming they are served
# from the root (/) eg /style.css instead of /vote/style.css
# Docker should serve these apps under /vote and /result
# -------------------------------------------------------------------

resource "aws_lb_listener" "http" {
    load_balancer_arn = aws_lb.web_alb.arn
    port = var.http_port
    protocol = var.target_group_protocol

    # No rule matches -> fall through to this
  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Not found"
      status_code  = "404"
    }
  }
}

resource "aws_lb_listener_rule" "vote" {
  listener_arn = aws_lb_listener.http.arn
  priority = 100

  action {
    type = var.listener_action_type
    target_group_arn = aws_lb_target_group.vote_tg.arn
  }

  condition {
    host_header {
      values = [ "vote.${var.name}.${var.hosted_zone}" ]
    }
  }
}

resource "aws_lb_listener_rule" "result" {
  listener_arn = aws_lb_listener.http.arn
  priority = 200

  action {
    type = var.listener_action_type
    target_group_arn = aws_lb_target_group.result_tg.arn
  }

  condition {
    host_header {
      values = [ "result.${var.name}.${var.hosted_zone}" ]
    }
  }
}

