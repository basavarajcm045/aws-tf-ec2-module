# modules/security_groups/main.tf - Security groups for EC2

#========== EC2 SECURITY GROUP ==========

resource "aws_security_group" "ec2" {
  name_prefix = "${var.project_name}-ec2-sg-"
  description = "Security group for EC2 instances"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-ec2-sg-${var.environment}"
    }
  )
}

#========== INGRESS RULES ==========

# SSH Access
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.ec2.id
  description       = "SSH access"

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  cidr_ipv4   = var.allowed_ssh_cidr

  tags = {
    Name = "${var.project_name}-ssh-rule"
  }
}

# HTTP Access
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.ec2.id
  description       = "HTTP access"

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
  cidr_ipv4   = var.allowed_http_cidr

  tags = {
    Name = "${var.project_name}-http-rule"
  }
}

# HTTPS Access
resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.ec2.id
  description       = "HTTPS access"

  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
  cidr_ipv4   = var.allowed_https_cidr

  tags = {
    Name = "${var.project_name}-https-rule"
  }
}

# Application Port Access
resource "aws_vpc_security_group_ingress_rule" "app_port" {
  security_group_id = aws_security_group.ec2.id
  description       = "Application port access"

  from_port   = var.allowed_app_port
  to_port     = var.allowed_app_port
  ip_protocol = "tcp"
  cidr_ipv4   = var.allowed_app_port_cidr

  tags = {
    Name = "${var.project_name}-app-port-rule"
  }
}

# ICMP (Ping) - Optional
resource "aws_vpc_security_group_ingress_rule" "icmp" {
  count             = var.enable_icmp ? 1 : 0
  security_group_id = aws_security_group.ec2.id
  description       = "ICMP (ping)"

  from_port   = -1
  to_port     = -1
  ip_protocol = "icmp"
  cidr_ipv4   = "0.0.0.0/0"

  tags = {
    Name = "${var.project_name}-icmp-rule"
  }
}

# Self-referencing rule (for inter-instance communication)
resource "aws_vpc_security_group_ingress_rule" "self" {
  security_group_id = aws_security_group.ec2.id
  description       = "Self-referencing rule for inter-instance communication"

  from_port                    = 0
  to_port                      = 65535
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.ec2.id

  tags = {
    Name = "${var.project_name}-self-reference-rule"
  }
}

#========== EGRESS RULES ==========

# All outbound traffic
resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow all outbound traffic"

  from_port   = 0
  to_port     = 0
  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"

  tags = {
    Name = "${var.project_name}-egress-all-rule"
  }
}

#========== OUTPUTS ==========

# Used for external reference
output "security_group_id" {
  value = aws_security_group.ec2.id
}