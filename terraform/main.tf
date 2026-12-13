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
}

module "s3" {
  source = "./modules/s3"

  project_name          = var.project_name
  force_destroy         = var.velero_bucket_force_destroy
  backup_retention_days = var.velero_backup_retention_days
}

module "iam" {
  source = "./modules/iam"

  project_name      = var.project_name
  velero_bucket_arn = module.s3.velero_bucket_arn
}

module "ec2" {
  source = "./modules/ec2"

  project_name = var.project_name
  subnet_id    = module.vpc.public_subnet_id
  security_group_ids = [
    module.security_group.controller_sg_id,
    module.vpc.default_security_group_id,
  ]
  ami_id                = var.controller_ami_id
  instance_type         = var.controller_instance_type
  key_name              = var.controller_key_name
  volume_size           = var.controller_volume_size
  enable_controller_eip = var.enable_controller_eip

  rke2_iam_instance_profile = module.iam.rke2_node_instance_profile_name
  worker_count              = var.worker_count
  private_subnet_id         = module.vpc.private_subnet_id
  worker_security_group_ids = [
    module.security_group.worker_sg_id,
    module.vpc.default_security_group_id,
  ]
  worker_ami_id        = var.worker_ami_id
  worker_instance_type = var.worker_instance_type
  worker_key_name      = var.worker_key_name
  worker_volume_size   = var.worker_volume_size
}