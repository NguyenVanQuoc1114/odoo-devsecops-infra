# Tìm các tài nguyên mạng đã được khởi tạo bởi tầng core (terraform/)
data "aws_vpc" "core" {
  filter {
    name   = "tag:Name"
    values = ["${var.project_name}-vpc"]
  }
}

data "aws_subnet" "public" {
  vpc_id = data.aws_vpc.core.id

  filter {
    name   = "tag:Name"
    values = ["${var.project_name}-public-subnet-14"]
  }
}

data "aws_security_group" "default" {
  vpc_id = data.aws_vpc.core.id

  filter {
    name   = "tag:Name"
    values = ["${var.project_name}-default-sg"]
  }
}

data "aws_security_group" "controller" {
  count  = var.enable_controller_k8s_rule ? 1 : 0
  vpc_id = data.aws_vpc.core.id

  filter {
    name   = "tag:Name"
    values = ["${var.project_name}-controller-sg"]
  }
}
