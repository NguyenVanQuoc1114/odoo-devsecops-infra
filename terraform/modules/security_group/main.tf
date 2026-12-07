resource "aws_security_group" "controller" {
  name        = "${var.project_name}-controller-sg"
  description = "Security Group for Controller node in Public Subnet"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-controller-sg"
    Role = "controller"
  }
}

resource "aws_vpc_security_group_ingress_rule" "controller_ssh" {
  count = var.enable_public_ssh ? 1 : 0

  security_group_id = aws_security_group.controller.id
  description       = "Allow SSH (22) to Controller"
  cidr_ipv4         = var.public_ssh_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}