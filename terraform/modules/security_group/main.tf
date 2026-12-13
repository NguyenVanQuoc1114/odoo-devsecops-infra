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

# ---------------------------------------------------------------------------
# Worker Security Group (Private Subnet)
# ---------------------------------------------------------------------------
resource "aws_security_group" "worker" {
  count       = var.enable_worker_sg ? 1 : 0
  name        = "${var.project_name}-worker-sg"
  description = "Security Group for Worker nodes in Private Subnet"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic"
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

# Chỉ Controller (là member của controller-sg) được SSH vào Worker.
resource "aws_vpc_security_group_ingress_rule" "worker_ssh_from_controller" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow SSH (22) to Worker from Controller SG"
  referenced_security_group_id = aws_security_group.controller.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

# Worker được phép gọi Squid proxy trên Controller.
resource "aws_vpc_security_group_ingress_rule" "controller_squid_from_workers" {
  count = var.enable_worker_sg && var.enable_squid_proxy_access ? 1 : 0

  security_group_id            = aws_security_group.controller.id
  description                  = "Allow Squid proxy (${var.squid_proxy_port}) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = var.squid_proxy_port
  to_port                      = var.squid_proxy_port
  ip_protocol                  = "tcp"
}

# Rule ingress bổ sung cho Worker (ví dụ RKE2/etcd), khai báo qua biến.
resource "aws_vpc_security_group_ingress_rule" "worker_extra" {
  for_each = var.enable_worker_sg ? {
    for idx, rule in var.worker_ingress_rules : tostring(idx) => rule
  } : {}

  security_group_id            = aws_security_group.worker[0].id
  description                  = each.value.description
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.ip_protocol
  cidr_ipv4                    = each.value.cidr_ipv4
  referenced_security_group_id = each.value.source_security_group_id
}
