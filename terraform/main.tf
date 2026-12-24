data "aws_instances" "non_running_project_instances" {
  filter {
    name   = "tag:Name"
    values = ["${var.project_name}-*"]
  }

  filter {
    name   = "instance-state-name"
    values = ["pending", "stopping", "stopped", "shutting-down"]
  }
}

resource "null_resource" "require_instances_running" {
  lifecycle {
    precondition {
      condition     = length(data.aws_instances.non_running_project_instances.ids) == 0
      error_message = "Phát hiện máy chủ EC2 của dự án đang ở trạng thái stopped/non-running. Vui lòng khởi động (Start) toàn bộ máy chủ EC2 lên trạng thái running trước khi chạy terraform plan/apply."
    }
  }
}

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

  project_name              = var.project_name
  vpc_id                    = module.vpc.vpc_id
  vpc_cidr                  = var.vpc_cidr
  public_ssh_cidr           = "0.0.0.0/0"
  enable_public_ssh         = true
  enable_worker_sg          = var.enable_worker_sg
  squid_proxy_port          = var.squid_proxy_port
  enable_squid_proxy_access = var.enable_squid_proxy_access
  worker_ingress_rules      = var.worker_ingress_rules
  enable_jenkins_sg         = var.enable_jenkins
  jenkins_ssh_cidr          = var.jenkins_ssh_cidr
  jenkins_ui_cidr           = var.jenkins_ui_cidr
  jenkins_ui_port           = var.jenkins_ui_port
  sonarqube_ui_cidr         = var.sonarqube_ui_cidr
  sonarqube_ui_port         = var.sonarqube_ui_port
}

module "ec2" {
  source = "./modules/ec2"

  project_name = var.project_name
  subnet_id    = module.vpc.public_subnet_id
  security_group_ids = [
    module.security_group.controller_sg_id,
    module.vpc.default_security_group_id,
  ]
  ami_id                 = var.controller_ami_id
  instance_type          = var.controller_instance_type
  key_name               = var.controller_key_name
  controller_volume_size = var.controller_volume_size
  worker_volume_size     = var.worker_volume_size

  worker_count     = var.worker_count
  worker_subnet_id = module.vpc.private_subnet_id

  # Worker dùng worker-sg chuyên dụng (nếu bật) + default SG rỗng.
  worker_security_group_ids = concat(
    var.enable_worker_sg ? [module.security_group.worker_sg_id] : [],
    [module.vpc.default_security_group_id],
  )

  # Jenkins EC2 đặt trong Public Subnet dùng jenkins-sg + default SG rỗng.
  enable_jenkins        = var.enable_jenkins
  jenkins_subnet_id     = module.vpc.public_subnet_id
  jenkins_ami_id        = var.jenkins_ami_id
  jenkins_instance_type = var.jenkins_instance_type
  jenkins_key_name      = var.jenkins_key_name
  jenkins_volume_size   = var.jenkins_volume_size
  jenkins_security_group_ids = concat(
    var.enable_jenkins ? [module.security_group.jenkins_sg_id] : [],
    [module.vpc.default_security_group_id],
  )
}
