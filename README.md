# Odoo DevSecOps Infrastructure (AWS - Terraform)

Hạ tầng AWS cho nền tảng DevSecOps và cụm RKE2 (Odoo ERP) tại region `ap-southeast-2`, được tách thành các thư mục độc lập theo vòng đời vận hành:

## Cấu trúc thư mục

- **`terraform/`** — Hạ tầng lõi (Core Networking & RKE2 Controller):
  - **VPC (`10.0.0.0/16`)**, Public Subnet (`10.0.14.0/24`), Private Subnet (`10.0.114.0/24`), Internet Gateway, Route Tables.
  - **Security Group** và **EC2 Controller** (`m7i-flex.large`, Ubuntu 24.04, EBS `gp3` 50 GiB).
- **`terraform-ci-cd/`** — Hạ tầng CI/CD & Container Registry (độc lập với `terraform/`):
  - Tự động tìm VPC, Public Subnet, Default SG và Controller SG qua `data` source (lọc theo `tag:Name`).
  - **AWS ECR (`odoo-devsecops-g14/odoo-app`):** Bật `scan_on_push`, mã hóa AES256, lifecycle giữ tối đa 15 image.
  - **IAM Role & Instance Profile (`cicd-ec2-profile`):** Quyền push/pull ECR + SSM cho EC2 CI/CD.
  - **Security Group (`cicd-sg`):** Mở port `22`, `8080` (Jenkins), `9000` (SonarQube) và mở port `6443` trên `controller-sg` cho phép Jenkins deploy Helm vào RKE2.
  - **EC2 CI/CD (`m7i-flex.large`, EBS `gp3` 50 GiB):** Chạy Jenkins + SonarQube, gắn sẵn tag `Schedule = "daily-08-00"`.

## Thứ tự triển khai

1. Triển khai tầng lõi (nếu chưa chạy):
   ```bash
   cd terraform
   terraform init && terraform apply
   ```
2. Triển khai tầng CI/CD:
   ```bash
   cd terraform-ci-cd
   cp terraform.tfvars.example terraform.tfvars   # điền cicd_key_name
   terraform init && terraform apply
   ```

## Trạng thái triển khai

- [x] `terraform/`: VPC, Route Tables, Controller SG, EC2 **Controller** (`ap-southeast-2`)
- [x] `terraform-ci-cd/`: AWS ECR, IAM CI/CD, Security Group & EC2 **CI/CD** (Jenkins + SonarQube)
- [ ] Mở rộng Worker SG (Squid / RKE2) và 2 node EC2 **Worker** ở Private Subnet
- [ ] S3 Bucket cho Velero & Lambda + EventBridge Scheduler (`08:00` – `00:00`)
