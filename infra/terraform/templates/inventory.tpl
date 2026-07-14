[bastion]
web_1a ansible_host=${web_1a_ip} ansible_user=${ssh_user} redis_host=${server_1a_ip} postgres_read_host=${db_1b_ip}
web_1b ansible_host=${web_1b_ip} ansible_user=${ssh_user} redis_host=${server_1b_ip} postgres_read_host=${db_1b_ip}

[app_servers]
server_1a ansible_host=${server_1a_ip} ansible_user=${ssh_user} postgres_write_host=${db_write_host} ansible_ssh_common_args='-o ProxyJump=${ssh_user}@${web_1a_ip} -o StrictHostKeyChecking=no'
server_1b ansible_host=${server_1b_ip} ansible_user=${ssh_user} postgres_write_host=${db_write_host} ansible_ssh_common_args='-o ProxyJump=${ssh_user}@${web_1b_ip} -o StrictHostKeyChecking=no'

[databases]
db_1a ansible_host=${db_1a_ip} ansible_user=${ssh_user} ansible_ssh_common_args='-o ProxyJump=${ssh_user}@${web_1a_ip} -o StrictHostKeyChecking=no'
db_1b ansible_host=${db_1b_ip} ansible_user=${ssh_user} ansible_ssh_common_args='-o ProxyJump=${ssh_user}@${web_1b_ip} -o StrictHostKeyChecking=no'

[databases:vars]
db_primary_host=db_1a
db_secondary_host=db_1b

[all:vars]
ansible_ssh_private_key_file=${key_path}
