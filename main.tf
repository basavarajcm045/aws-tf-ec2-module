#--------VPC Module---------------#

module "vpc" {
    source = "./modules/vpc"

    project_name = var.project_name
    vpc_cidr = var.cidr_block
    environment = var.environment
    #availibility_zones = var.availibility_zones
    public_subnet_cidrs = var.public_subnet_cidrs
    private_subnet_cidrs = var.private_subnet_cidrs
    enable_nat_gateway = var.enable_nat_gateway
    enable_flow_logs = var.enable_vpc_flow_logs

    tags = 
}

#---------------Security Groups Module--------#

module "security_groups" {
  source = "./modules/security_groups"

  project_name = var.project_name
  environment = var.environment
}