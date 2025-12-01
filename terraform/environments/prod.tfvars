# environments/prod.tfvars - Production environment configuration

#========== GENERAL ==========
project_name = "myapp"
environment  = "prod"
aws_region   = "us-east-1"

tags = {
  Team        = "Engineering"
  CostCenter  = "Production"
  Tier        = "Production"
  Compliance  = "Required"
  Criticality = "Critical"
}

#========== VPC ==========
vpc_cidr             = "10.2.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
public_subnet_cidrs  = ["10.2.1.0/24", "10.2.2.0/24", "10.2.3.0/24"]
private_subnet_cidrs = ["10.2.10.0/24", "10.2.11.0/24", "10.2.12.0/24"]
enable_nat_gateway   = true
enable_vpc_flow_logs = true

#========== SECURITY GROUPS ==========
allowed_ssh_cidr        = "10.2.0.0/16"     # Internal VPN access only
allowed_http_cidr       = "0.0.0.0/0"
allowed_https_cidr      = "0.0.0.0/0"
allowed_app_port        = 8080
allowed_app_port_cidr   = "10.0.0.0/8"      # Internal network only
enable_icmp             = false

#========== EC2 ==========
instance_type              = "t3.medium"     # Production-grade
instance_count             = 3               # Multi-instance for HA
key_pair_name              = "prod-key-pair"
ami_filter                 = "amzn2-ami-hvm-*-x86_64-gp2"
ami_owner                  = "137112412989"  # Amazon Linux 2
ec2_in_private_subnet      = true            # Always private in prod
associate_public_ip        = false
instance_name_prefix       = "prod-app-server"
root_volume_size           = 50
root_volume_type           = "gp3"
root_volume_iops           = 5000            # Higher for production
root_volume_throughput     = 250             # Higher for production
enable_ebs_optimization    = true
enable_detailed_monitoring = true
enable_imdsv2              = true
user_data_script           = ""

#========== S3 ==========
s3_bucket_name                = "myapp-prod-bucket"
s3_enable_versioning          = true
s3_enable_sse                 = true
s3_enable_public_access_block = true
s3_enable_logging             = true
s3_log_bucket_name            = "myapp-prod-logs-bucket"
s3_lifecycle_transition_days  = 90
s3_lifecycle_expiration_days  = 2555         # 7 years for compliance

#========== IAM ==========
create_iam_user       = true
enable_cloudwatch_logs = true
enable_ssm            = true
additional_iam_policies = [
  "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
  "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
  "arn:aws:iam::aws:policy/CloudWatchLogsAgentServerPolicy"
]