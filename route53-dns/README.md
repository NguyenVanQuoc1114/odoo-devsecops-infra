# Route 53 DNS (`route53-dns/`)

Thư mục Terraform độc lập (ngang hàng với `terraform/`, không sửa đổi bất kỳ tài nguyên nào trong `terraform/`) dùng để quản lý **AWS Route 53 Public Hosted Zone** và các bản ghi DNS cho cụm RKE2.

State được lưu riêng trên S3 backend tại key `route53-dns/terraform.tfstate`.

## Các bản ghi DNS được tạo

| Loại | Tên bản ghi | Giá trị trỏ tới | Mục đích |
| :--- | :--- | :--- | :--- |
| **Hosted Zone** | `nt548.group14.shop` | 4 AWS Name Servers (`output name_servers`) | Quản lý DNS công khai |
| **A** | `main.nt548.group14.shop` | Public IP hiện tại của EC2 Controller (hoặc EIP nếu bật) | Điểm vào chính của cụm RKE2 |
| **CNAME** | `odoo.nt548.group14.shop` | `main.nt548.group14.shop` | Ứng dụng Odoo ERP |
| **CNAME** | `argocd.nt548.group14.shop` | `main.nt548.group14.shop` | ArgoCD |
| **CNAME** | `grafana.nt548.group14.shop` | `main.nt548.group14.shop` | Grafana Dashboard |
| **CNAME** | `prometheus.nt548.group14.shop` | `main.nt548.group14.shop` | Prometheus |
| **CNAME** | `alertmanager.nt548.group14.shop` | `main.nt548.group14.shop` | Alertmanager |
| **CNAME** | `jenkins.nt548.group14.shop` | `main.nt548.group14.shop` | Jenkins CI/CD |

## Cách sử dụng

### 1. Chuẩn bị biến

```bash
cd route53-dns
cp terraform.tfvars.example terraform.tfvars
```

Chỉnh `domain_name` thành tên miền thật của bạn trong `terraform.tfvars` (file `terraform.tfvars` đã được `.gitignore` bỏ qua).

- **Chế độ IP động (mặc định, `enable_controller_eip = false`):** Đảm bảo EC2 Controller đang `running` để Terraform tự lookup Public IP (hoặc điền tay `controller_public_ip`). Mỗi khi Stop/Start Controller đổi IP, chạy lại `terraform apply` để cập nhật bản ghi `A`.
- **Chế độ IP tĩnh (`enable_controller_eip = true`):** Terraform cấp phát và gắn 1 Elastic IP cho EC2 Controller, bản ghi `A` trỏ thẳng về EIP này (không đổi IP khi Stop/Start).

### 2. Triển khai

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

### 3. Trỏ Name Servers tại nhà cung cấp tên miền (Registrar)

Lấy 4 bản ghi NS sau khi `apply` và cấu hình tại trang quản lý tên miền của bạn:

```bash
terraform output name_servers
```

### 4. Kiểm tra phân giải DNS

```bash
dig +short k8s.<domain_name> A
dig +short odoo.k8s.<domain_name> CNAME
```

### 5. Hủy tài nguyên

```bash
terraform destroy
```

*(Lưu ý: nếu bật `enable_controller_eip = true`, hãy chạy `terraform destroy` trong `route53-dns/` trước khi hủy hạ tầng trong `terraform/`).*

## CI/CD với GitHub Actions

Hai workflow độc lập cho `route53-dns/` (không đụng `terraform/` và dùng concurrency group riêng `route53-dns-main`):

- `.github/workflows/route53-cicd.yml`: Tự động chạy `fmt`, `init`, `validate`, `Checkov`, `plan` trên PR/push `main` (chỉ khi thay đổi `route53-dns/**`) và `apply` khi merge vào `main`. Ngoài ra hỗ trợ **Run workflow (`workflow_dispatch`)** chọn `plan` hoặc `apply` để cập nhật nhanh bản ghi `A` khi Controller đổi Public IP.
- `.github/workflows/route53-destroy.yml`: Destroy thủ công (`workflow_dispatch`, yêu cầu nhập `"destroy"`).

### GitHub Secrets cần cấu hình

Trong **Settings → Secrets and variables → Actions** của repository:

| Secret | Bắt buộc | Mặc định | Mô tả |
| :--- | :---: | :---: | :--- |
| `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION` | Có | — | Dùng lại từ workflow `terraform-cicd.yml` |
| `TF_VAR_ROUTE53_DOMAIN_NAME` | **Có** | — | Tên miền Hosted Zone (ví dụ: `nt548.group14.shop`) |
| `TF_VAR_ROUTE53_K8S_SUBDOMAIN` | Không | `main` | Subdomain cho bản ghi `A` (`main.<domain_name>`) |
| `TF_VAR_ROUTE53_CONTROLLER_TAG_NAME` | Không | `odoo-devsecops-g14-controller` | Tag `Name` của EC2 Controller |
| `TF_VAR_ROUTE53_CONTROLLER_PUBLIC_IP` | Không | `""` | Override IP thủ công (để trống = tự lookup) |
| `TF_VAR_ROUTE53_ENABLE_EIP` | Không | `false` | Đặt `true` để gắn Elastic IP tĩnh cho Controller |
| `TF_VAR_ROUTE53_RECORD_TTL` | Không | `300` | TTL (giây) cho các bản ghi DNS |
