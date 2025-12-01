# environments/dev.tfvars - Development environment configuration

#========== GENERAL ==========
project_name = "myapp"
environment  = "dev"
aws_region   = "us-east-1"

tags = {
  Team       = "Engineering"
  CostCenter = "Development"
  Tier       = "Development"
}

#========== VPC ==========
vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b"]
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
enable_nat_gateway   = true
enable_vpc_flow_logs = false

#========== SECURITY GROUPS ==========
allowed_ssh_cidr        = "0.0.0.0/0"        # WARNING: Allow from your IP only!
allowed_http_cidr       = "0.0.0.0/0"
allowed_https_cidr      = "0.0.0.0/0"
allowed_app_port        = 8080
allowed_app_port_cidr   = "0.0.0.0/0"
enable_icmp             = true

#========== EC2 ==========
instance_type              = "t3.micro"      # Cost-effective for dev
instance_count             = 1               # Single instance for dev
key_pair_name              = "dev-key-pair"  # Must exist in AWS
ami_filter                 = "amzn2-ami-hvm-*-x86_64-gp2"
ami_owner                  = "137112412989"  # Amazon Linux 2
ec2_in_private_subnet      = false           # Public for easy access
associate_public_ip        = true
instance_name_prefix       = "dev-app-server"
root_volume_size           = 20
root_volume_type           = "gp3"
root_volume_iops           = 3000
root_volume_throughput     = 125
enable_ebs_optimization    = false
enable_detailed_monitoring = false
enable_imdsv2              = true
user_data_script           = ""

#========== S3 ==========
s3_bucket_name                = "myapp-dev-bucket"
s3_enable_versioning          = true
s3_enable_sse                 = true
s3_enable_public_access_block = true
s3_enable_logging             = false        # Disable for dev to reduce costs
s3_log_bucket_name            = ""
s3_lifecycle_transition_days  = 60
s3_lifecycle_expiration_days  = 180

#========== IAM ==========
create_iam_user       = false
enable_cloudwatch_logs = true
enable_ssm            = true
additional_iam_policies = []