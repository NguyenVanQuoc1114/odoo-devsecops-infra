# Odoo DevSecOps Infrastructure (AWS - Terraform)

Hạ tầng AWS cho nền tảng DevSecOps và cụm RKE2 (Odoo ERP) tại region `ap-southeast-2`.

## Kiến trúc hiện tại (tới node Controller)

- **VPC:** `10.0.0.0/16` (`ap-southeast-2`)
- **Public Subnet (`10.0.14.0/24`):** Gắn Public Route Table (`0.0.0.0/0` -> Internet Gateway), chứa node **Controller** (`m7i-flex.large`, Ubuntu `ami-053ba1bd74519b67b`, On-Demand, EBS `gp3` 50 GiB).
- **Private Subnet (`10.0.114.0/24`):** Gắn Private Route Table (không NAT Gateway; traffic outbound của các node Worker đi qua Squid proxy trên Controller).
- **Security Group:** Tách module riêng cho Controller (mở SSH port `22`, cho phép outbound).

## Trạng thái triển khai

- [x] Khởi tạo cấu trúc Terraform (`vpc`, `routetable`, `security_group`, `ec2`)
- [x] Triển khai mạng và node EC2 **Controller** (`ap-southeast-2`)
- [ ] Triển khai Security Group mở rộng (Squid / RKE2) và 2 node EC2 **Worker** ở Private Subnet
- [ ] Cài đặt RKE2 bằng Ansible và các thành phần tiếp theo
