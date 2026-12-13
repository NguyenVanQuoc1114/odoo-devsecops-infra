# Odoo DevSecOps Infrastructure (AWS - Terraform)

Hạ tầng AWS cho nền tảng DevSecOps và cụm RKE2 (Odoo ERP) tại region `ap-southeast-2`, được tách thành **3 thư mục Terraform độc lập** theo vòng đời vận hành:

## Cấu trúc thư mục

1. **`terraform/`** — Hạ tầng lõi & cụm RKE2:
   - **VPC (`10.0.0.0/16`)**, Public Subnet (`10.0.14.0/24`), Private Subnet (`10.0.114.0/24`), Internet Gateway, Route Tables.
   - **Security Groups:** `controller-sg` (`22`, `80`, `443`, `3128` Squid, `6443`, `9345`) và `worker-sg` (giao tiếp nội bộ RKE2/VXLAN/Longhorn).
   - **S3 Bucket (`velero-backup`):** Lưu trữ backup Velero & Kanister (chặn public access, versioning, AES256, lifecycle 30 ngày).
   - **IAM (`rke2-node-profile`):** Quyền pull AWS ECR, SSM và đọc/ghi S3 Bucket cho Velero.
   - **EC2:** 1 **Controller** (Public Subnet, `m7i-flex.large`) + 2 **Workers** (Private Subnet, `m7i-flex.large`), gắn tag `Schedule = "daily-08-00"`.

2. **`terraform-ci-cd/`** — Hạ tầng CI/CD & Container Registry:
   - Tự động lookup VPC, Public Subnet, Default SG và Controller SG từ `terraform/`.
   - **AWS ECR (`odoo-devsecops-g14/odoo-app`):** `scan_on_push = true`, AES256, lifecycle giữ 15 image.
   - **IAM (`cicd-ec2-profile`):** Quyền push/pull ECR + SSM.
   - **Security Group (`cicd-sg`):** Mở `22`, `8080` (Jenkins), `9000` (SonarQube) và mở `6443` trên `controller-sg` cho Jenkins deploy Helm.
   - **EC2 CI/CD (`m7i-flex.large`, EBS `gp3` 50 GiB):** Chạy Jenkins + SonarQube, gắn tag `Schedule = "daily-08-00"`.

3. **`terraform-cost-optimization/`** — Tối ưu chi phí theo lịch:
   - **AWS Lambda (Python 3.12):** Lọc EC2 theo tag `Schedule = "daily-08-00"` để Start/Stop.
   - **Amazon EventBridge Scheduler:** Tự động bật EC2 lúc **`08:00`** và tắt lúc **`00:00`** hằng ngày (`Asia/Ho_Chi_Minh`).

## Thứ tự triển khai

```powershell
# 1. Hạ tầng lõi (VPC, Controller, Workers, S3, IAM)
cd terraform
terraform init -upgrade; terraform apply

# 2. Hạ tầng CI/CD (ECR, Jenkins/SonarQube EC2)
cd ..\terraform-ci-cd
terraform init; terraform apply

# 3. Tối ưu chi phí (Lambda + EventBridge Scheduler)
cd ..\terraform-cost-optimization
terraform init; terraform apply
```

## Trạng thái triển khai

- [x] `terraform/`: VPC, Route Tables, Controller + 2 Workers, SGs (Squid/RKE2), S3 Velero, IAM RKE2
- [x] `terraform-ci-cd/`: AWS ECR, IAM CI/CD, Security Group & EC2 CI/CD
- [x] `terraform-cost-optimization/`: Lambda + EventBridge Scheduler (`08:00` – `00:00` `Asia/Ho_Chi_Minh`)
