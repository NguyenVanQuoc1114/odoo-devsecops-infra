resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet-14"
    Tier = "public"
    Role = "controller"
  }
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-private-subnet-14"
    Tier = "private"
    Role = "workers-squid"
  }
}

# Default SG vẫn được giữ và gắn vào cả 3 node EC2 nhưng cố ý để RỖNG.
# Mọi rule thực tế nằm trên các SG chuyên dụng (controller-sg, worker-sg).
# Lưu ý: ingress/egress là Optional+Computed nên phải khai báo rỗng tường minh.
resource "aws_default_security_group" "default" {
  count  = var.enable_default_sg ? 1 : 0
  vpc_id = aws_vpc.main.id

  ingress = []
  egress  = []

  tags = {
    Name = "${var.project_name}-default-sg"
  }
}