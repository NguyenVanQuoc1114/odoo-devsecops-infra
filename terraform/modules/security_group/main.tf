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

resource "aws_vpc_security_group_ingress_rule" "controller_http" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow HTTP (80) for NGINX Ingress"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_https" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow HTTPS (443) for NGINX Ingress"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# Security Group cho 2 node Worker trong Private Subnet
resource "aws_security_group" "worker" {
  name        = "${var.project_name}-worker-sg"
  description = "Security Group for RKE2 Worker nodes in Private Subnet"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic (via Squid / VPC)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-worker-sg"
    Role = "worker"
  }
}

# Cho phép Worker truy cập Squid Proxy (3128) và các cổng RKE2 trên Controller
resource "aws_vpc_security_group_ingress_rule" "controller_squid_from_worker" {
  security_group_id            = aws_security_group.controller.id
  description                  = "Allow Squid Proxy (3128) from RKE2 Workers"
  referenced_security_group_id = aws_security_group.worker.id
  from_port                    = 3128
  to_port                      = 3128
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_k8s_api_from_worker" {
  security_group_id            = aws_security_group.controller.id
  description                  = "Allow Kubernetes API (6443) from RKE2 Workers"
  referenced_security_group_id = aws_security_group.worker.id
  from_port                    = 6443
  to_port                      = 6443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_rke2_supervisor_from_worker" {
  security_group_id            = aws_security_group.controller.id
  description                  = "Allow RKE2 Supervisor (9345) from RKE2 Workers"
  referenced_security_group_id = aws_security_group.worker.id
  from_port                    = 9345
  to_port                      = 9345
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_all_from_worker" {
  security_group_id            = aws_security_group.controller.id
  description                  = "Allow internal RKE2/CNI/Longhorn traffic from Workers"
  referenced_security_group_id = aws_security_group.worker.id
  ip_protocol                  = "-1"
}

# Cho phép Controller và các Worker giao tiếp nội bộ (SSH, Kubelet, VXLAN, Longhorn, Pod-to-Pod)
resource "aws_vpc_security_group_ingress_rule" "worker_from_controller" {
  security_group_id            = aws_security_group.worker.id
  description                  = "Allow SSH, Kubelet, VXLAN, and Pod traffic from Controller"
  referenced_security_group_id = aws_security_group.controller.id
  ip_protocol                  = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "worker_from_self" {
  security_group_id            = aws_security_group.worker.id
  description                  = "Allow internal Pod, VXLAN, and Longhorn traffic between Workers"
  referenced_security_group_id = aws_security_group.worker.id
  ip_protocol                  = "-1"
}