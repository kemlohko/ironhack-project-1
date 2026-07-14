
output "web_public_id" {
    value = aws_instance.web.id
}

output "web_public_ip" {
    value = aws_instance.web.public_ip
}

output "server_private_ip" {
  value = aws_instance.server.private_ip
}

output "db_private_ip" {
  value = aws_instance.database.private_ip
}

output "db_instance_id" {
  value = aws_instance.database.id
}