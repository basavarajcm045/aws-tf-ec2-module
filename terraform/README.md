# EC2 Terraform Module - Complete Deployment Guide

## Table of Contents

1. [Repository Structure](#repository-structure)
2. [Prerequisites](#prerequisites)
3. [Quick Start](#quick-start)
4. [Deployment Guide](#deployment-guide)
5. [Module Details](#module-details)
6. [Configuration](#configuration)
7. [Troubleshooting](#troubleshooting)

## Repository Structure

```
terraform/
├── main.tf                          # Root orchestration
├── variables.tf                     # Root variables
├── outputs.tf                       # Root outputs
├── providers.tf                     # Provider configuration
├── terraform.tfvars                 # Default values
│
├── environments/
│   ├── dev.tfvars                  # Development config
│   ├── staging.tfvars              # Staging config
│   └── prod.tfvars                 # Production config
│
├── modules/
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── security_groups/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── iam/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── s3/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── ec2/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── user_data.sh
│
└── README.md                        # This file
```

## Prerequisites

### Required
- AWS Account with appropriate IAM permissions
- Terraform >= 1.0 installed
- AWS CLI v2 configured with credentials
- SSH key pair created in AWS (EC2 > Key Pairs)

### Verify Installation

```bash
# Check Terraform
terraform version

# Check AWS CLI
aws --version

# Verify AWS credentials
aws sts get-caller-identity
```

## Quick Start

### Step 1: Clone Repository

```bash
git clone <repository-url>
cd terraform
```

### Step 2: Initialize Terraform

```bash
terraform init
```

### Step 3: Create SSH Key Pair (if not exists)

```bash
# List existing key pairs
aws ec2 describe-key-pairs --region us-east-1

# Create new key pair (if needed)
aws ec2 create-key-pair \
  --key-name dev-key-pair \
  --region us-east-1 \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/dev-key-pair.pem

chmod 600 ~/.ssh/dev-key-pair.pem
```

### Step 4: Select Environment

```bash
# Plan for development
terraform plan -var-file="environments/dev.tfvars"

# Plan for staging
terraform plan -var-file="environments/staging.tfvars"

# Plan for production
terraform plan -var-file="environments/prod.tfvars"
```

### Step 5: Review and Apply

```bash
# Apply development configuration
terraform apply -var-file="environments/dev.tfvars"

# Or save plan first (recommended)
terraform plan -var-file="environments/dev.tfvars" -out=tfplan
terraform apply tfplan
```

## Deployment Guide

### Environment Comparison

| Aspect | Development | Staging | Production |
|--------|-------------|---------|-----------|
| Instance Type | t3.micro | t3.small | t3.medium |
| Instance Count | 1 | 2 | 3 |
| Subnet | Public | Private | Private |
| SSH CIDR | 0.0.0.0/0 | Internal | Internal |
| Monitoring | Disabled | Enabled | Enabled |
| Logging | Disabled | Enabled | Enabled |
| Multi-AZ | No | No | Yes |

### Development Deployment

```bash
# Set environment variable
export TF_VAR_environment=dev

# Plan
terraform plan -var-file="environments/dev.tfvars" -out=dev.tfplan

# Review the plan output
terraform show dev.tfplan

# Apply
terraform apply dev.tfplan

# Get outputs
terraform output
```

### Staging Deployment

```bash
# Plan
terraform plan -var-file="environments/staging.tfvars" -out=staging.tfplan

# Apply
terraform apply staging.tfplan
```

### Production Deployment

**IMPORTANT**: Always do a dry run first!

```bash
# Plan and save to file
terraform plan \
  -var-file="environments/prod.tfvars" \
  -out=prod.tfplan

# Review carefully
terraform show prod.tfplan

# Apply with approval
terraform apply prod.tfplan
```

## Module Details

### VPC Module
Creates Virtual Private Cloud with:
- Public subnets (for EC2 with internet access)
- Private subnets (for EC2 without direct internet)
- Internet Gateway (IGW)
- NAT Gateway (for private subnet outbound access)
- Route tables and associations
- Optional VPC Flow Logs

**Key Outputs:**
- `vpc_id` - VPC ID
- `public_subnet_ids` - Public subnet IDs
- `private_subnet_ids` - Private subnet IDs
- `nat_gateway_ids` - NAT Gateway IDs

### Security Groups Module
Creates security group with ingress/egress rules:
- SSH (port 22)
- HTTP (port 80)
- HTTPS (port 443)
- Application port (configurable)
- ICMP/Ping (optional)
- Self-referencing for inter-instance communication
- All outbound traffic allowed

**Key Outputs:**
- `ec2_security_group_id` - Security group ID
- `ec2_security_group_name` - Security group name

### IAM Module
Creates IAM roles and policies:
- EC2 instance role with S3, CloudWatch, SSM permissions
- Instance profile for EC2 attachment
- CloudWatch Logs permissions
- AWS Systems Manager (SSM) Session Manager access
- Optional IAM user for programmatic access
- Credentials stored in AWS Secrets Manager

**Key Outputs:**
- `ec2_iam_role_arn` - IAM role ARN
- `ec2_instance_profile_name` - Instance profile name

### S3 Module
Creates S3 bucket with:
- Versioning support
- Server-side encryption (AES256)
- Public access blocking
- Access logging
- Lifecycle policies (auto-archival)
- Metrics and monitoring

**Key Outputs:**
- `s3_bucket_name` - Bucket name
- `s3_bucket_arn` - Bucket ARN

### EC2 Module
Creates EC2 instances with:
- Auto-AMI selection (latest Amazon Linux 2)
- EBS volume configuration
- CloudWatch monitoring
- IMDSv2 enforcement
- User data script support
- CloudWatch alarms
- Additional EBS volumes

**Key Outputs:**
- `ec2_instance_ids` - Instance IDs
- `ec2_instance_public_ips` - Public IPs (if applicable)
- `ec2_instance_private_ips` - Private IPs

## Configuration

### Customizing Variables

#### VPC Configuration

```hcl
vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b"]
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
enable_nat_gateway = true
```

#### Security Configuration

```hcl
allowed_ssh_cidr = "203.0.113.0/32"  # Your IP
allowed_http_cidr = "0.0.0.0/0"
allowed_https_cidr = "0.0.0.0/0"
allowed_app_port = 8080
allowed_app_port_cidr = "0.0.0.0/0"
enable_icmp = false
```

#### EC2 Configuration

```hcl
instance_type = "t3.micro"
instance_count = 1
key_pair_name = "dev-key-pair"
root_volume_size = 20
root_volume_type = "gp3"
enable_imdsv2 = true
```

#### S3 Configuration

```hcl
s3_bucket_name = "myapp-dev-bucket"
s3_enable_versioning = true
s3_enable_sse = true
s3_lifecycle_transition_days = 90
s3_lifecycle_expiration_days = 365
```

## Connecting to Instances

### Method 1: SSH (if public IP assigned)

```bash
# Get instance IP from output
INSTANCE_IP=$(terraform output -raw ec2_instance_public_ips | head -1)

# SSH into instance
ssh -i ~/.ssh/dev-key-pair.pem ec2-user@$INSTANCE_IP
```

### Method 2: AWS Systems Manager Session Manager (recommended)

```bash
# Get instance ID
INSTANCE_ID=$(terraform output -raw ec2_instance_ids | head -1)

# Start session (no SSH key needed!)
aws ssm start-session --target $INSTANCE_ID --region us-east-1
```

## Scaling

### Increase Instance Count

```bash
# Edit environment file
vim environments/dev.tfvars

# Change instance_count from 1 to 3
instance_count = 3

# Apply changes
terraform apply -var-file="environments/dev.tfvars"
```

### Change Instance Type

```bash
# Edit environment file
vim environments/dev.tfvars

# Change instance_type
instance_type = "t3.small"

# Apply changes (requires recreation)
terraform apply -var-file="environments/dev.tfvars"
```

## Monitoring & Maintenance

### View Logs

```bash
# Get instance ID
INSTANCE_ID=$(terraform output -raw ec2_instance_ids | head -1)

# View CloudWatch Logs
aws logs tail /aws/ec2/myapp-dev --follow
```

### Check Instance Status

```bash
# List instances
aws ec2 describe-instances \
  --filters "Name=tag:Environment,Values=dev" \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress]'
```

### Update Security Group

```bash
# Add new ingress rule
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxxx \
  --protocol tcp \
  --port 3306 \
  --cidr 10.0.0.0/16
```

## Cleanup

### Destroy All Resources

```bash
# Destroy (requires confirmation)
terraform destroy -var-file="environments/dev.tfvars"

# Force destroy (no confirmation)
terraform destroy -auto-approve -var-file="environments/dev.tfvars"
```

### Destroy Specific Resource

```bash
# Destroy only EC2 instances
terraform destroy -target module.ec2 -var-file="environments/dev.tfvars"

# Destroy S3 bucket
terraform destroy -target module.s3 -var-file="environments/dev.tfvars"
```

## Troubleshooting

### Issue: Key Pair Not Found

**Error:** `InvalidKeyPair.NotFound`

**Solution:**
```bash
# Create the key pair
aws ec2 create-key-pair --key-name dev-key-pair \
  --query 'KeyMaterial' --output text > ~/.ssh/dev-key-pair.pem
chmod 600 ~/.ssh/dev-key-pair.pem
```

### Issue: Insufficient Capacity

**Error:** `InsufficientInstanceCapacity`

**Solution:**
- Try different instance type
- Try different availability zone
- Wait and try again later

### Issue: Cannot Connect via SSH

**Solution:**
```bash
# Verify security group allows SSH
aws ec2 describe-security-groups --group-ids sg-xxxxx

# Verify key pair permissions
ls -la ~/.ssh/dev-key-pair.pem  # Should show 600

# Test connectivity
ssh -vvv -i ~/.ssh/dev-key-pair.pem ec2-user@IP
```

### Issue: S3 Bucket Name Already Exists

**Error:** `BucketAlreadyExists`

**Solution:**
```bash
# Leave bucket_name empty to auto-generate
s3_bucket_name = ""
```

## Best Practices

1. **Always use -var-file** for environment-specific configs
2. **Save plans** before applying (terraform plan -out=file)
3. **Use SSM Session Manager** instead of SSH when possible
4. **Enable detailed monitoring** in production
5. **Restrict SSH CIDR** to your IP address
6. **Use private subnets** for production EC2 instances
7. **Enable VPC Flow Logs** in staging/production
8. **Rotate credentials** regularly
9. **Tag all resources** for cost tracking
10. **Backup Terraform state** regularly

## Support & Resources

- **Terraform Docs**: https://www.terraform.io/docs
- **AWS Provider**: https://registry.terraform.io/providers/hashicorp/aws/latest
- **AWS Documentation**: https://docs.aws.amazon.com
- **EC2 Best Practices**: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-best-practices.html