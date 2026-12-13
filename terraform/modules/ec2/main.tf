resource "aws_instance" "controller" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  key_name                    = var.key_name
  vpc_security_group_ids      = var.security_group_ids
  iam_instance_profile        = var.rke2_iam_instance_profile
  associate_public_ip_address = true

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

resource "aws_eip" "controller" {
  count = var.enable_controller_eip ? 1 : 0

  domain   = "vpc"
  instance = aws_instance.controller.id

  tags = {
    Name = "${var.project_name}-controller-eip"
    Role = "controller"
  }
}

resource "aws_instance" "workers" {
  count = var.worker_count

  ami                         = coalesce(var.worker_ami_id, var.ami_id)
  instance_type               = var.worker_instance_type
  subnet_id                   = var.private_subnet_id
  key_name                    = coalesce(var.worker_key_name, var.key_name)
  vpc_security_group_ids      = var.worker_security_group_ids
  iam_instance_profile        = var.rke2_iam_instance_profile
  associate_public_ip_address = false

  root_block_device {
    volume_size           = var.worker_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name     = "${var.project_name}-worker-${count.index + 1}"
    Role     = "worker"
    Tier     = "private"
    Schedule = "daily-08-00"
  }

  volume_tags = {
    Name = "${var.project_name}-worker-${count.index + 1}-root-vol"
    Role = "worker"
  }
}