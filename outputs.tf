output "instance_public_ip" {
  description = "Public IP of builder (on Floci: the container's address, or 127.0.0.1)"
  value       = aws_instance.builder.public_ip
}

output "ssh_private_key_path" {
  description = "Location of the private SSH key on this machine (the key itself is not in Terraform's state)"
  value       = pathexpand(var.private_key_path)
}

output "ssh_key_name" {
  description = "Name of the AWS key pair"
  value       = aws_key_pair.builder.key_name
}

output "security_group_id" {
  description = "ID of the builder's security group"
  value       = aws_security_group.builder.id
}

output "instance_id" {
  description = "ID of the builder instance"
  value       = aws_instance.builder.id
}