module "vpc" {
  source = "./modules/vpc"

  project_name        = var.project_name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
  enable_default_sg   = var.enable_default_sg
}

module "routetable" {
  source = "./modules/routetable"

  project_name      = var.project_name
  vpc_id            = module.vpc.vpc_id
  igw_id            = module.vpc.igw_id
  public_subnet_id  = module.vpc.public_subnet_id
  private_subnet_id = module.vpc.private_subnet_id
}

module "security_group" {
  source = "./modules/security_group"

  project_name      = var.project_name
  vpc_id            = module.vpc.vpc_id
  public_ssh_cidr   = "0.0.0.0/0"
  enable_public_ssh = true
  cicd_allowed_cidr = var.cicd_allowed_cidr
}

module "ecr" {
  source = "./modules/ecr"

  project_name    = var.project_name
  repository_name = var.ecr_repository_name
  max_image_count = var.ecr_max_image_count
  force_delete    = var.ecr_force_delete
}

module "iam" {
  source = "./modules/iam"

  project_name       = var.project_name
  ecr_repository_arn = module.ecr.repository_arn
}

module "ec2" {
  source = "./modules/ec2"

  project_name = var.project_name
  subnet_id    = module.vpc.public_subnet_id
  security_group_ids = [
    module.security_group.controller_sg_id,
    module.vpc.default_security_group_id,
  ]
  ami_id        = var.controller_ami_id
  instance_type = var.controller_instance_type
  key_name      = var.controller_key_name
  volume_size   = var.controller_volume_size

  enable_cicd_instance      = var.enable_cicd_instance
  cicd_ami_id               = var.cicd_ami_id
  cicd_instance_type        = var.cicd_instance_type
  cicd_key_name             = var.cicd_key_name
  cicd_volume_size          = var.cicd_volume_size
  cicd_iam_instance_profile = module.iam.cicd_instance_profile_name
  cicd_security_group_ids = [
    module.security_group.cicd_sg_id,
    module.vpc.default_security_group_id,
  ]
}