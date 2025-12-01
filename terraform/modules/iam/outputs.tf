# modules/iam/outputs.tf

output "ec2_iam_role_arn" {
  description = "EC2 IAM role ARN"
  value       = aws_iam_role.ec2.arn
}

output "ec2_iam_role_name" {
  description = "EC2 IAM role name"
  value       = aws_iam_role.ec2.name
}

output "ec2_iam_role_id" {
  description = "EC2 IAM role ID"
  value       = aws_iam_role.ec2.id
}

output "ec2_instance_profile_arn" {
  description = "EC2 instance profile ARN"
  value       = aws_iam_instance_profile.ec2.arn
}

output "ec2_instance_profile_name" {
  description = "EC2 instance profile name"
  value       = aws_iam_instance_profile.ec2.name
}

output "iam_user_name" {
  description = "IAM user name"
  value       = try(aws_iam_user.ec2_user[0].name, "")
}

output "iam_user_arn" {
  description = "IAM user ARN"
  value       = try(aws_iam_user.ec2_user[0].arn, "")
}

output "iam_user_access_key_id" {
  description = "IAM user access key ID"
  value       = try(aws_iam_access_key.ec2_user[0].id, "")
  sensitive   = true
}

output "iam_user_secret_access_key" {
  description = "IAM user secret access key"
  value       = try(aws_iam_access_key.ec2_user[0].secret, "")
  sensitive   = true
}

output "iam_user_credentials_secret_arn" {
  description = "Secrets Manager secret ARN for credentials"
  value       = try(aws_secretsmanager_secret.ec2_user_credentials[0].arn, "")
}