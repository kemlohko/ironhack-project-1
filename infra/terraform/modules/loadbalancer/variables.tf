variable "name" {
  type        = string
  description = "Project/environment name used in resource naming"
}

variable "description" {
    type = string
    default = "Load Balancer security group"   
}

variable "vpc_id" {
  type        = string
  description = "VPC where the ALB and its security group live"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs the ALB spans (must cover 2+ AZs)"
}

variable "public_instances_ids" {
  type        = map(string)
  description = "Public instances IDs the ALB spans."
}

variable "http_port" {
  type        = number
  default     = 80
  description = "Port the ALB listens on and forwards to"
}

variable "target_group_protocol" {
  type        = string
  default = "HTTP"
  description = "Protocol of the target group"
}

variable "healthy_threshold" {
  type        = number
  default     = 2
  description = "Number of consecutive successful checks needed before an unhealthy target is put back into rotation"
}

variable "unhealthy_threshold" {
  type        = number
  default     = 2
  description = "Number of consecutive failed checks before a healthy target gets pulled out of rotation"
}

variable "health_check_interval" {
  type        = number
  default     = 30
  description = "Ping interval"
} 

variable "health_check_timeout" {
  type        = number
  default     = 5
  description = "Timeout for the response. If no response within timeout -> count check as a failure"
}

variable "health_check_path" {
  type        = string
  default     = "/"
  description = "Send a request to this path"
}

variable "ingress_protocol" {
  description = "IP protocol used for the HTTP ingress rules."
  type        = string
  default     = "tcp"
}

variable "egress_ip_protocol" {
  description = "IP protocol for the egress rule (-1 = all protocols)."
  type        = string
  default     = "-1"
}

variable "load_balancing_algorithm" {
    type = string
    default = "round_robin" # spread the load 50-50
    description = "Algorithm uses to spread the load"
  
}

variable "listener_action_type" {
  type = string
  default = "forward"
  description = "Action the listener should take when receiving traffic"
}

variable "vote_port" {
  description = "Port running the vote container"
  type = number
}

variable "result_port" {
  description = "Port running the result container"
  type = number
}

variable "alb_sg_id" {
  description = "ID of the Load Balancer Security Group"
  type = string
}

variable "hosted_zone" {
  type = string
}


