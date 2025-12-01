# modules/iam/variables.tf

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "s3_bucket_arns" {
  description = "S3 bucket ARNs for access"
  type        = list(string)
  default     = []
}

variable "cloudwatch_logs_enabled" {
  description = "Enable CloudWatch Logs"
  type        = bool
  default     = true
}

variable "ssm_enabled" {
  description = "Enable SSM Session Manager"
  type        = bool
  default     = true
}

variable "create_iam_user" {
  description = "Create IAM user"
  type        = bool
  default     = false
}

variable "additional_policies" {
  description = "Additional IAM policy ARNs"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

