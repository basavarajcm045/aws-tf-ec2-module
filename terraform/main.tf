#--------VPC Module---------------#

module "vpc" {
    source = "./modules/vpc"

    project_name         = var.project_name
    vpc_cidr             = var.cidr_block
    environment          = var.environment
    #availibility_zones  = var.availibility_zones
    public_subnet_cidrs  = var.public_subnet_cidrs
    private_subnet_cidrs = var.private_subnet_cidrs
    enable_nat_gateway   = var.enable_nat_gateway
    enable_flow_logs     = var.enable_vpc_flow_logs

    #tags = local.common_tags
}

#---------------Security Groups Module--------#

module "security_groups" {
  source = "./modules/security_groups"

  project_name           = var.project_name
  environment            = var.environment
  vpc_id                 = module.vpc.vpc_id
  allowed_ssh_cidr       = var.allowed_ssh_cidr
  allowed_http_cidr      = var.allowed_http_cidr
  allowed_https_cidr     = var.allowed_https_cidr
  allowed_app_port       = var.allowed_app_port
  allowed_app_port_cidr  = var.allowed_app_port_cidr
  enable_icmp            = var.enable_icmp

  tags = local.common_tags

}

#--------------IAM Module------------------#

module "iam" {
  source = "./modules/iam"

  project_name      = var.project_name
  environment       = var.environment
  s3_bucket_arns    = [module.s3.s3_bucket_arn]
  cloudwatch_logs_enabled = var.enable_cloudwatch_logs
  ssm_enabled       = var.enable_ssm
  create_iam_user   = var.create_iam_user
  additional_policies = var.additional_iam_policies

  tags = local.common_tags
}

#========== S3 MODULE ==========

module "s3" {
  source = "./modules/s3"

  project_name              = var.project_name
  environment               = var.environment
  bucket_name               = var.s3_bucket_name
  enable_versioning         = var.s3_enable_versioning
  enable_server_side_encryption = var.s3_enable_sse
  enable_public_access_block = var.s3_enable_public_access_block
  enable_logging            = var.s3_enable_logging
  log_bucket_name           = var.s3_log_bucket_name
  lifecycle_transition_days = var.s3_lifecycle_transition_days
  lifecycle_expiration_days = var.s3_lifecycle_expiration_days

  tags = local.common_tags
}

#========== EC2 MODULE ==========

module "ec2" {
  source = "./modules/ec2"

  project_name              = var.project_name
  environment               = var.environment
  instance_type             = var.instance_type
  instance_count            = var.instance_count
  key_pair_name             = var.key_pair_name
  ami_filter                = var.ami_filter
  ami_owner                 = var.ami_owner
  
  # Network configuration
  subnet_ids                = var.ec2_in_private_subnet ? module.vpc.private_subnet_ids : module.vpc.public_subnet_ids
  security_group_ids        = [module.security_groups.ec2_security_group_id]
  associate_public_ip       = var.associate_public_ip
  
  # IAM configuration
  iam_instance_profile_name = module.iam.ec2_instance_profile_name
  iam_instance_profile_arn  = module.iam.ec2_instance_profile_arn
  
  # Storage configuration
  root_volume_size          = var.root_volume_size
  root_volume_type          = var.root_volume_type
  root_volume_iops          = var.root_volume_iops
  root_volume_throughput    = var.root_volume_throughput
  enable_ebs_optimization   = var.enable_ebs_optimization
  
  # Monitoring & Metadata
  enable_detailed_monitoring = var.enable_detailed_monitoring
  enable_imdsv2             = var.enable_imdsv2
  
  # User data
  user_data_script          = var.user_data_script
  
  # Tags & Name
  instance_name_prefix      = var.instance_name_prefix
  
  tags = local.common_tags

  depends_on = [
    module.iam,
    module.vpc,
    module.security_groups
  ]
}
#========== RDS MODULE ==========#

#========== LOCAL VARIABLES ==========

locals {
  common_tags = merge(
    var.tags,
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      CreatedAt   = timestamp()
    }
  )
}