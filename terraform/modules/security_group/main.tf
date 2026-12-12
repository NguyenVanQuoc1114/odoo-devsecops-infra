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

resource "aws_security_group" "cicd" {
  name        = "${var.project_name}-cicd-sg"
  description = "Security Group for Jenkins and SonarQube EC2 in Public Subnet"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-cicd-sg"
    Role = "cicd"
  }
}

resource "aws_vpc_security_group_ingress_rule" "cicd_ssh" {
  count = var.enable_public_ssh ? 1 : 0

  security_group_id = aws_security_group.cicd.id
  description       = "Allow SSH (22) to CI/CD EC2"
  cidr_ipv4         = var.cicd_allowed_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "cicd_jenkins" {
  security_group_id = aws_security_group.cicd.id
  description       = "Allow Jenkins Web UI and Git Webhook (8080)"
  cidr_ipv4         = var.cicd_allowed_cidr
  from_port         = 8080
  to_port           = 8080
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "cicd_sonarqube" {
  security_group_id = aws_security_group.cicd.id
  description       = "Allow SonarQube Web UI and Scanner (9000)"
  cidr_ipv4         = var.cicd_allowed_cidr
  from_port         = 9000
  to_port           = 9000
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_k8s_from_cicd" {
  security_group_id            = aws_security_group.controller.id
  description                  = "Allow Kubernetes API (6443) from CI/CD EC2 for Helm deploy"
  referenced_security_group_id = aws_security_group.cicd.id
  from_port                    = 6443
  to_port                      = 6443
  ip_protocol                  = "tcp"
}