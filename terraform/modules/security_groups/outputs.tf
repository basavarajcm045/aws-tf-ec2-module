
# modules/security_groups/outputs.tf

output "ec2_security_group_id" {
  description = "EC2 security group ID"
  value       = aws_security_group.ec2.id
}

output "ec2_security_group_name" {
  description = "EC2 security group name"
  value       = aws_security_group.ec2.name
}

output "ec2_security_group_arn" {
  description = "EC2 security group ARN"
  value       = aws_security_group.ec2.arn
}