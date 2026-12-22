resource "aws_instance" "controller" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  key_name                    = var.key_name
  vpc_security_group_ids      = var.security_group_ids
  associate_public_ip_address = true

  user_data = <<-EOT
    #!/bin/bash
    hostnamectl set-hostname ${var.project_name}-controller
  EOT

  root_block_device {
    volume_size           = var.controller_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-controller"
    Role = "controller"
    Tier = "public"
  }

  volume_tags = {
    Name = "${var.project_name}-controller-root-vol"
    Role = "controller"
  }
}

resource "aws_instance" "worker" {
  count = var.worker_count

  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.worker_subnet_id
  key_name                    = var.key_name
  vpc_security_group_ids      = var.worker_security_group_ids
  associate_public_ip_address = false

  user_data = <<-EOT
    #!/bin/bash
    hostnamectl set-hostname ${var.project_name}-worker-${count.index + 1}
  EOT

  root_block_device {
    volume_size           = var.worker_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-worker-${count.index + 1}"
    Role = "worker"
    Tier = "private"
  }

  volume_tags = {
    Name = "${var.project_name}-worker-${count.index + 1}-root-vol"
    Role = "worker"
  }
}

resource "aws_instance" "jenkins" {
  count = var.enable_jenkins ? 1 : 0

  ami                         = var.jenkins_ami_id != "" ? var.jenkins_ami_id : var.ami_id
  instance_type               = var.jenkins_instance_type
  subnet_id                   = var.jenkins_subnet_id
  key_name                    = var.jenkins_key_name != "" ? var.jenkins_key_name : var.key_name
  vpc_security_group_ids      = var.jenkins_security_group_ids
  associate_public_ip_address = true

  user_data = <<-EOT
    #!/bin/bash
    hostnamectl set-hostname ${var.project_name}-jenkins
  EOT

  root_block_device {
    volume_size           = var.jenkins_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-jenkins"
    Role = "jenkins"
    Tier = "public"
  }

  volume_tags = {
    Name = "${var.project_name}-jenkins-root-vol"
    Role = "jenkins"
  }
}
