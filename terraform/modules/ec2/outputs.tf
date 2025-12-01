# modules/ec2/outputs.tf - EC2 module outputs

output "instance_ids" {
  description = "EC2 instance IDs"
  value       = aws_instance.main[*].id
}

output "instance_arns" {
  description = "EC2 instance ARNs"
  value       = aws_instance.main[*].arn
}

output "instance_public_ips" {
  description = "EC2 instance public IP addresses"
  value       = aws_instance.main[*].public_ip
}

output "instance_private_ips" {
  description = "EC2 instance private IP addresses"
  value       = aws_instance.main[*].private_ip
}

output "instance_public_dns" {
  description = "EC2 instance public DNS names"
  value       = aws_instance.main[*].public_dns
}

output "instance_private_dns" {
  description = "EC2 instance private DNS names"
  value       = aws_instance.main[*].private_dns
}

output "primary_network_interface_ids" {
  description = "Primary network interface IDs"
  value       = aws_instance.main[*].primary_network_interface_id
}

output "instance_state" {
  description = "EC2 instance state"
  value       = aws_instance.main[*].instance_state
}

output "ami_id" {
  description = "AMI ID used for instances"
  value       = data.aws_ami.main.id
}

output "elastic_ip_addresses" {
  description = "Elastic IP addresses"
  value       = aws_eip.main[*].public_ip
}

output "ebs_volume_ids" {
  description = "EBS volume IDs"
  value       = aws_ebs_volume.app_data[*].id
}