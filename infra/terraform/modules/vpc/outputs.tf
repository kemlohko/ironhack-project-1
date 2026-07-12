# This file contains outputs

output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_rt_id" {
  value = aws_route_table.public_rt.id
}
