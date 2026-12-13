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

module "security_group" {
  source = "./modules/security_group"

  project_name     = var.project_name
  vpc_id           = data.aws_vpc.core.id
  allowed_cidr     = var.cicd_allowed_cidr
  controller_sg_id = var.enable_controller_k8s_rule ? data.aws_security_group.controller[0].id : null
}

module "ec2" {
  source = "./modules/ec2"

  project_name         = var.project_name
  subnet_id            = data.aws_subnet.public.id
  iam_instance_profile = module.iam.cicd_instance_profile_name
  security_group_ids = [
    module.security_group.cicd_sg_id,
    data.aws_security_group.default.id,
  ]
  ami_id        = var.cicd_ami_id
  instance_type = var.cicd_instance_type
  key_name      = var.cicd_key_name
  volume_size   = var.cicd_volume_size
  enable_eip    = var.enable_cicd_eip
}
