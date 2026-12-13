resource "aws_instance" "controller" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  key_name                    = var.key_name
  vpc_security_group_ids      = var.security_group_ids
  iam_instance_profile        = var.rke2_iam_instance_profile
  associate_public_ip_address = true

  user_data = <<-EOT
    #!/bin/bash
    hostnamectl set-hostname ${var.project_name}-controller
  EOT

  root_block_device {
    volume_size           = var.volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name     = "${var.project_name}-controller"
    Role     = "controller"
    Tier     = "public"
    Schedule = "daily-08-00"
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
    volume_size           = var.volume_size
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
