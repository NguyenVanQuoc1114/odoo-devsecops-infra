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

resource "aws_vpc_security_group_ingress_rule" "controller_kubernetes_api" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow Kubernetes API (6443) from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 6443
  to_port           = 6443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_http" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow HTTP ingress (80) from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_https" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow HTTPS ingress (443) from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# Internal metrics scrapes from Prometheus within the VPC.
resource "aws_vpc_security_group_ingress_rule" "controller_node_exporter_metrics_from_vpc" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow Node Exporter metrics (9100/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 9100
  to_port           = 9100
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_kubelet_metrics_from_vpc" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow Kubelet metrics (10250/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 10250
  to_port           = 10250
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_coredns_metrics_from_vpc" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow CoreDNS metrics (9153/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 9153
  to_port           = 9153
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_etcd_metrics_from_vpc" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow etcd metrics (2381/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 2381
  to_port           = 2381
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_controller_manager_metrics_from_vpc" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow kube-controller-manager metrics (10257/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 10257
  to_port           = 10257
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_scheduler_metrics_from_vpc" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow kube-scheduler metrics (10259/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 10259
  to_port           = 10259
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_rke2_supervisor_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.controller.id
  description                  = "Allow RKE2 Supervisor API (9345) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = 9345
  to_port                      = 9345
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_kubelet_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.controller.id
  description                  = "Allow Kubelet API/metrics (10250) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = 10250
  to_port                      = 10250
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_cilium_vxlan_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.controller.id
  description                  = "Allow Cilium VXLAN (8472/UDP) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = 8472
  to_port                      = 8472
  ip_protocol                  = "udp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_cilium_vxlan_from_vpc" {
  security_group_id = aws_security_group.controller.id
  description       = "Allow Cilium VXLAN (8472/UDP) from the VPC"
  cidr_ipv4         = "10.0.0.0/16"
  from_port         = 8472
  to_port           = 8472
  ip_protocol       = "udp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_cilium_health_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.controller.id
  description                  = "Allow Cilium health checks (4240/TCP) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = 4240
  to_port                      = 4240
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "controller_cilium_icmp_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.controller.id
  description                  = "Allow ICMP from Worker SG for Cilium health checks"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = -1
  to_port                      = -1
  ip_protocol                  = "icmp"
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

resource "aws_vpc_security_group_ingress_rule" "worker_cilium_vxlan_from_controller" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow Cilium VXLAN (8472/UDP) from Controller SG"
  referenced_security_group_id = aws_security_group.controller.id
  from_port                    = 8472
  to_port                      = 8472
  ip_protocol                  = "udp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_cilium_vxlan_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow Cilium VXLAN (8472/UDP) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = 8472
  to_port                      = 8472
  ip_protocol                  = "udp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_cilium_health_from_controller" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow Cilium health checks (4240/TCP) from Controller SG"
  referenced_security_group_id = aws_security_group.controller.id
  from_port                    = 4240
  to_port                      = 4240
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_cilium_health_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow Cilium health checks (4240/TCP) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = 4240
  to_port                      = 4240
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_icmp_from_controller" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow ICMP from Controller SG for Cilium health checks"
  referenced_security_group_id = aws_security_group.controller.id
  from_port                    = -1
  to_port                      = -1
  ip_protocol                  = "icmp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_icmp_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow ICMP from Worker SG for Cilium health checks"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = -1
  to_port                      = -1
  ip_protocol                  = "icmp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_kubelet_from_controller" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow Kubelet API/metrics (10250/TCP) from Controller SG"
  referenced_security_group_id = aws_security_group.controller.id
  from_port                    = 10250
  to_port                      = 10250
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_kubelet_from_workers" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow Kubelet API/metrics (10250/TCP) from Worker SG"
  referenced_security_group_id = aws_security_group.worker[0].id
  from_port                    = 10250
  to_port                      = 10250
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_node_exporter_metrics_from_vpc" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id = aws_security_group.worker[0].id
  description       = "Allow Node Exporter metrics (9100/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 9100
  to_port           = 9100
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_kubelet_metrics_from_vpc" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id = aws_security_group.worker[0].id
  description       = "Allow Kubelet metrics (10250/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 10250
  to_port           = 10250
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_coredns_metrics_from_vpc" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id = aws_security_group.worker[0].id
  description       = "Allow CoreDNS metrics (9153/TCP) from VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 9153
  to_port           = 9153
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "worker_nodeport_from_controller" {
  count = var.enable_worker_sg ? 1 : 0

  security_group_id            = aws_security_group.worker[0].id
  description                  = "Allow Kubernetes NodePort range from Controller SG"
  referenced_security_group_id = aws_security_group.controller.id
  from_port                    = 30000
  to_port                      = 32767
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

# ---------------------------------------------------------------------------
# Jenkins Security Group (Public Subnet)
# ---------------------------------------------------------------------------
resource "aws_security_group" "jenkins" {
  count       = var.enable_jenkins_sg ? 1 : 0
  name        = "${var.project_name}-jenkins-sg"
  description = "Security Group for Jenkins CI/CD EC2 in Public Subnet"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-jenkins-sg"
    Role = "jenkins"
  }
}

resource "aws_vpc_security_group_ingress_rule" "jenkins_ssh" {
  count = var.enable_jenkins_sg ? 1 : 0

  security_group_id = aws_security_group.jenkins[0].id
  description       = "Allow SSH (22) to Jenkins"
  cidr_ipv4         = var.jenkins_ssh_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "jenkins_ui" {
  count = var.enable_jenkins_sg ? 1 : 0

  security_group_id = aws_security_group.jenkins[0].id
  description       = "Allow Jenkins Web UI (${var.jenkins_ui_port})"
  cidr_ipv4         = var.jenkins_ui_cidr
  from_port         = var.jenkins_ui_port
  to_port           = var.jenkins_ui_port
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "sonarqube_ui" {
  count = var.enable_jenkins_sg ? 1 : 0

  security_group_id = aws_security_group.jenkins[0].id
  description       = "Allow SonarQube Web UI (${var.sonarqube_ui_port})"
  cidr_ipv4         = var.sonarqube_ui_cidr
  from_port         = var.sonarqube_ui_port
  to_port           = var.sonarqube_ui_port
  ip_protocol       = "tcp"
}
