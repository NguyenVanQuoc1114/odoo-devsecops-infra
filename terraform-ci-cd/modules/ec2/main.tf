resource "aws_instance" "cicd" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  key_name                    = var.key_name
  iam_instance_profile        = var.iam_instance_profile
  vpc_security_group_ids      = var.security_group_ids
  associate_public_ip_address = true

  root_block_device {
    volume_size           = var.volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name     = "${var.project_name}-cicd"
    Role     = "cicd"
    Tier     = "public"
    Schedule = "daily-08-00"
  }

  volume_tags = {
    Name = "${var.project_name}-cicd-root-vol"
    Role = "cicd"
  }
}

resource "aws_eip" "cicd" {
  count = var.enable_eip ? 1 : 0

  domain   = "vpc"
  instance = aws_instance.cicd.id

  tags = {
    Name = "${var.project_name}-cicd-eip"
    Role = "cicd"
  }
}
