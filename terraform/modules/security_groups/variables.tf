# modules/security_groups/variables.tf

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed for SSH"
  type        = string
}

variable "allowed_http_cidr" {
  description = "CIDR block allowed for HTTP"
  type        = string
}

variable "allowed_https_cidr" {
  description = "CIDR block allowed for HTTPS"
  type        = string
}

variable "allowed_app_port" {
  description = "Application port"
  type        = number
}

variable "allowed_app_port_cidr" {
  description = "CIDR block allowed for app port"
  type        = string
}

variable "enable_icmp" {
  description = "Enable ICMP (ping)"
  type        = bool
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}

