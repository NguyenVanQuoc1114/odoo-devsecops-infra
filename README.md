# Odoo DevSecOps Infrastructure (AWS - Terraform)

Repository hạ tầng AWS cấp phát VPC, Subnets, Route Tables, Security Groups, EC2 và Route 53 DNS bằng Terraform tại region `ap-southeast-2`; Terraform state được lưu trên S3 backend.

Repository này không chịu trách nhiệm cấu hình OS, cài đặt Squid/RKE2, triển khai Kubernetes, Odoo hay các platform add-ons. Các công việc cấu hình và triển khai nằm ở repository `odoo-devsecops-platform`.

## Kiến trúc

```text
Internet
   │
   ▼
Internet Gateway (IGW)
   │
   ├── Public Route Table (0.0.0.0/0 → IGW)
   │      └── Public Subnet 10.0.14.0/24
   │             ├── Controller  (SSH 22, K8s 6443, HTTP/HTTPS 80/443, Squid 3128)
   │             └── Jenkins     (SSH 22, Jenkins 8080, SonarQube 9000)
   │                    │  SSH / HTTP proxy (Controller → Workers)
   │                    ▼
   └── Private Route Table (không NAT Gateway)
          └── Private Subnet 10.0.114.0/24
                 ├── worker-1
                 └── worker-2  (số lượng = var.worker_count)
```

- **VPC:** `10.0.0.0/16`, bật DNS support + DNS hostnames.
- **Public Subnet (`10.0.14.0/24`):** gắn Public Route Table (`0.0.0.0/0` → IGW),
  chứa node **Controller**, tự gán Public IP.
- **Private Subnet (`10.0.114.0/24`):** gắn Private Route Table (không route ra
  Internet, không NAT Gateway), chứa các node **Worker**, không gán Public IP.
  Traffic outbound của Worker dự kiến đi qua **Squid proxy** trên Controller.
- **EC2:** Controller và Worker dùng chung cấu hình `m7i-flex.large`, Ubuntu
  và root EBS `gp3` được **encrypted**. Controller dùng 50 GiB; mỗi Worker dùng
  100 GiB. Hostname được đặt tự động lúc boot bằng `user_data`
  (`hostnamectl set-hostname`).

### Thành phần

| Thành phần | Số lượng | Cấu hình |
|---|---|---|
| VPC | 1 | `10.0.0.0/16` |
| Internet Gateway | 1 | gắn vào VPC |
| Public Subnet | 1 | `10.0.14.0/24`, `ap-southeast-2a` |
| Private Subnet | 1 | `10.0.114.0/24`, `ap-southeast-2a` |
| Route Table | 2 | Public → IGW; Private → chỉ route nội bộ |
| EC2 Controller | 1 | `m7i-flex.large`, Public IP, `gp3` 50 GiB |
| EC2 Worker | `var.worker_count` (mặc định 2) | Private Subnet, không Public IP, `gp3` 100 GiB mỗi node |
| EC2 Jenkins | 1 (`var.enable_jenkins`) | Public Subnet, `m7i-flex.large`, Public IP, `gp3` 50 GiB |
| Security Group | 4 | `default` (rỗng), `controller-sg`, `worker-sg`, `jenkins-sg` |

## Security Groups

Thiết kế: **default SG vẫn gắn vào cả 3 node nhưng để rỗng hoàn toàn**
(không ingress, không egress). Mọi rule thực tế nằm trên SG chuyên dụng.

| Security Group | Gắn vào | Ingress | Egress |
|---|---|---|---|
| `odoo-devsecops-g14-controller-sg` | Controller | TCP 22, 6443, 80, 443 từ `0.0.0.0/0`; TCP 3128, 9345, 10250, 4240 từ `worker-sg`; UDP 8472 từ `worker-sg` và `10.0.0.0/16`; ICMP từ `worker-sg` | All |
| `odoo-devsecops-g14-worker-sg` | Worker-1, Worker-2 | TCP 22, 4240, 10250 từ `controller-sg`; TCP 30000-32767 từ `controller-sg`; UDP 8472, TCP 4240, TCP 10250 và ICMP từ chính `worker-sg` | All |
| `odoo-devsecops-g14-jenkins-sg` | Jenkins | TCP 22 (SSH), TCP 8080 (Jenkins UI), TCP 9000 (SonarQube UI) | All |
| `default` | tất cả node | không rule | không rule |

- **SSH Controller:** trực tiếp từ Internet (nên siết CIDR khi lên production).
- **Kubernetes API:** TCP `6443` hiện được mở từ `0.0.0.0/0` theo yêu cầu lab; nên giới hạn về public IP/CIDR của WSL khi có thể.
- **HTTP/HTTPS ingress:** TCP `80`/`443` mở từ Internet để phục vụ ứng dụng qua Cilium Ingress.
- **SSH Worker:** chỉ từ Controller (dùng ProxyJump).
- **RKE2/Cilium:** TCP `9345` cho worker đăng ký; TCP `10250`, TCP `4240`, ICMP và UDP `8472` phục vụ kubelet/Cilium health/VXLAN giữa các node.
- **NodePort:** TCP `30000-32767` chỉ cho phép từ `controller-sg` tới workers.
- **Worker → Controller:** cổng Squid `3128` đã mở ở tầng Security Group; phần cài đặt Squid trên OS do Ansible đảm nhận.

## Cấu trúc repo

```text
.
├── .github/workflows/
│   ├── terraform-cicd.yml      # CI/CD: fmt, init, validate, checkov, plan, apply
│   └── terraform-destroy.yml   # Destroy thủ công (workflow_dispatch)
├── README.md
├── terraform/                  # Hạ tầng EC2/VPC/Security Groups
│   ├── backend.tf              # S3 backend (bucket có sẵn, không tạo mới)
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── terraform.tfvars.example
│   ├── outputs.tf
│   └── modules/
│       ├── vpc/                # VPC, IGW, subnets, default SG rỗng
│       ├── routetable/         # Public/Private route table + association
│       ├── security_group/     # Controller SG, Worker SG, rule SSH/Squid
│       └── ec2/                # 1 Controller + N Worker
└── route53-dns/                # Hosted Zone và DNS records độc lập
    ├── backend.tf
    ├── main.tf
    ├── providers.tf
    ├── variables.tf
    └── outputs.tf
```

## How To Use (local)

### 1. Yêu cầu

- Terraform `>= 1.10` (S3 backend dùng `use_lockfile = true`)
- AWS CLI đã cấu hình credentials có quyền EC2/VPC/S3 cho state backend
- EC2 Key Pair đã tồn tại (mặc định `keypair-rke2-cluster`) và private key `.pem`
  tương ứng ở máy local
- AMI Ubuntu hợp lệ tại `ap-southeast-2`
- S3 bucket trong `backend.tf` đã tồn tại (workflow **không** tạo bucket)

### 2. Chuẩn bị biến

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Chỉnh `terraform.tfvars` cho phù hợp (AMI, key pair, instance type, CIDR...).

### 3. Triển khai

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

> **Safety Guard:** Terraform kiểm tra EC2 có `Name` bắt đầu bằng `project_name` trước khi lập kế hoạch. Nếu còn máy chủ không ở trạng thái `running`, `plan`/`apply` sẽ bị chặn; chỉ tiếp tục khi chưa có EC2 dự án hoặc tất cả đều đang chạy.

### 4. Xem output

```bash
terraform output
terraform output -raw controller_public_ip
terraform output -json worker_private_ips
terraform output -json worker_instance_ids
```

### 5. SSH vào các node

```bash
# Controller (public IP động, lấy từ output)
ssh -i ~/.ssh/keypair-rke2-cluster.pem ubuntu@$(terraform output -raw controller_public_ip)

# Worker qua Controller (ProxyJump)
ssh -i ~/.ssh/keypair-rke2-cluster.pem -A \
  -J ubuntu@<controller_public_ip> ubuntu@<worker_private_ip>
```

> Public IP của Controller là IP động: sẽ đổi mỗi lần stop/start instance.
> Nếu cần IP cố định, cân nhắc gắn Elastic IP.

### 6. Hủy tài nguyên

```bash
terraform destroy
```

> **Cảnh báo:** `destroy` sẽ xóa toàn bộ EC2 và root EBS (`delete_on_termination = true`),
> mất dữ liệu trên máy. Với các node có dữ liệu (etcd, Odoo DB...), cần backup trước.

## Biến đầu vào

Các biến không có default bắt buộc phải khai báo trong `terraform.tfvars`
(hoặc qua `TF_VAR_*` khi chạy CI).

| Biến | Mô tả | Giá trị đang dùng |
|---|---|---|
| `aws_region` | Region AWS | `ap-southeast-2` |
| `project_name` | Tiền tố tên/tag tài nguyên | `odoo-devsecops-g14` |
| `vpc_cidr` | CIDR của VPC | `10.0.0.0/16` |
| `public_subnet_cidr` | CIDR Public Subnet | `10.0.14.0/24` |
| `private_subnet_cidr` | CIDR Private Subnet | `10.0.114.0/24` |
| `availability_zone` | AZ triển khai | `ap-southeast-2a` |
| `enable_default_sg` | Quản lý default SG (để rỗng) | `true` |
| `controller_ami_id` | AMI cho Controller/Worker | `ami-053ba1bd74519b67b` |
| `controller_instance_type` | Instance type | `m7i-flex.large` |
| `controller_key_name` | Tên EC2 Key Pair | `keypair-rke2-cluster` |
| `controller_volume_size` | Root EBS size cho Controller (GiB) | `50` |
| `worker_count` | Số lượng Worker | `2` |
| `worker_volume_size` | Root EBS size cho mỗi Worker (GiB) | `100` |
| `enable_worker_sg` | Gắn Worker SG riêng | `true` |
| `squid_proxy_port` | Cổng Squid trên Controller | `3128` |
| `enable_squid_proxy_access` | Mở rule Worker → Controller:3128 | `true` |
| `worker_ingress_rules` | Rule ingress bổ sung cho Worker SG (RKE2/etcd) | `[]` |
| `enable_jenkins` | Bật/tắt tạo EC2 Jenkins & `jenkins-sg` | `true` |
| `jenkins_ami_id` | AMI cho Jenkins (để trống dùng chung `controller_ami_id`) | `""` |
| `jenkins_instance_type` | Instance type cho Jenkins | `m7i-flex.large` |
| `jenkins_key_name` | Tên EC2 Key Pair cho Jenkins | `keypair-ci-cd-instance` |
| `jenkins_volume_size` | Root EBS size cho Jenkins (GiB) | `50` |
| `jenkins_ssh_cidr` | CIDR được phép SSH (TCP 22) vào Jenkins | `0.0.0.0/0` |
| `jenkins_ui_cidr` | CIDR được phép truy cập Jenkins Web UI | `0.0.0.0/0` |
| `jenkins_ui_port` | Cổng Jenkins Web UI | `8080` |
| `sonarqube_ui_cidr` | CIDR được phép truy cập SonarQube Web UI | `0.0.0.0/0` |
| `sonarqube_ui_port` | Cổng SonarQube Web UI | `9000` |

## Outputs

| Output | Ý nghĩa |
|---|---|
| `vpc_id` | ID VPC |
| `igw_id` | ID Internet Gateway |
| `public_subnet_id` / `private_subnet_id` | ID 2 subnet |
| `public_route_table_id` / `private_route_table_id` | ID 2 route table |
| `default_security_group_id` | ID default SG (rỗng) |
| `controller_instance_id` | Instance ID Controller |
| `controller_private_ip` / `controller_public_ip` | IP Controller |
| `worker_instance_ids` | Danh sách Instance ID Worker |
| `worker_private_ips` | Danh sách Private IP Worker |
| `worker_security_group_id` | ID Worker SG |
| `jenkins_instance_id` | Instance ID Jenkins |
| `jenkins_private_ip` / `jenkins_public_ip` | IP Jenkins |
| `jenkins_security_group_id` | ID Jenkins SG |
| `jenkins_url` / `sonarqube_url` | URL truy cập Jenkins (`:8080`) và SonarQube (`:9000`) |

## GitHub Actions (CI/CD)

### Workflow Deploy — `.github/workflows/terraform-cicd.yml`

- **Trigger:** `push` hoặc `pull_request` vào nhánh `main`, chỉ khi thay đổi
  `terraform/**` hoặc chính file workflow.
- **Các bước:** `terraform fmt -check -recursive` → `terraform init` (S3 backend
  từ `backend.tf`) → `terraform validate` → **Checkov** (soft fail) →
  `terraform plan -no-color` → **`terraform apply -auto-approve`** (chỉ khi
  `push` vào `main`).
- Plan được lưu thành artifact `tfplan` để truy vết.

### Workflow Destroy — `.github/workflows/terraform-destroy.yml`

- **Chỉ chạy thủ công** qua `workflow_dispatch`.
- Bắt buộc nhập chính xác chữ `destroy` ở input xác nhận; nếu sai, workflow
  dừng ngay và không xóa gì.
- Chạy `terraform init` (đọc state từ S3 backend) rồi
  `terraform destroy -auto-approve`.

**Cách chạy Destroy thủ công:**

1. Vào repo trên GitHub → tab **Actions**.
2. Chọn workflow **Terraform Destroy (Manual)** ở cột trái.
3. Bấm **Run workflow**, chọn nhánh `main`.
4. Nhập `destroy` vào ô xác nhận → **Run workflow**.
5. Theo dõi log; kiểm tra lại AWS Console sau khi chạy xong.

### GitHub Secrets cần cấu hình

Vào **Settings → Secrets and variables → Actions → New repository secret**
và thêm các secret sau:

**AWS credentials:**

| Secret | Mô tả |
|---|---|
| `AWS_ACCESS_KEY_ID` | Access key ID của IAM user/role có quyền EC2/VPC/S3 |
| `AWS_SECRET_ACCESS_KEY` | Secret access key tương ứng |
| `AWS_REGION` | `ap-southeast-2` |

**Terraform variables (`TF_VAR_*`):**

| Secret | Giá trị ví dụ |
|---|---|
| `TF_VAR_PROJECT_NAME` | `odoo-devsecops-g14` |
| `TF_VAR_VPC_CIDR` | `10.0.0.0/16` |
| `TF_VAR_PUBLIC_SUBNET_CIDR` | `10.0.14.0/24` |
| `TF_VAR_PRIVATE_SUBNET_CIDR` | `10.0.114.0/24` |
| `TF_VAR_AVAILABILITY_ZONE` | `ap-southeast-2a` |
| `TF_VAR_ENABLE_DEFAULT_SG` | `true` |
| `TF_VAR_CONTROLLER_AMI_ID` | `ami-053ba1bd74519b67b` |
| `TF_VAR_CONTROLLER_INSTANCE_TYPE` | `m7i-flex.large` |
| `TF_VAR_CONTROLLER_KEY_NAME` | `keypair-rke2-cluster` |
| `TF_VAR_CONTROLLER_VOLUME_SIZE` | `50` |
| `TF_VAR_WORKER_COUNT` | `2` |
| `TF_VAR_WORKER_VOLUME_SIZE` | `100` |
| `TF_VAR_ENABLE_WORKER_SG` | `true` |
| `TF_VAR_SQUID_PROXY_PORT` | `3128` |
| `TF_VAR_ENABLE_SQUID_PROXY_ACCESS` | `true` |
| `TF_VAR_ENABLE_JENKINS` *(tùy chọn)* | `true` |
| `TF_VAR_JENKINS_AMI_ID` *(tùy chọn)* | `""` (dùng chung `controller_ami_id`) |
| `TF_VAR_JENKINS_INSTANCE_TYPE` *(tùy chọn)* | `m7i-flex.large` |
| `TF_VAR_JENKINS_KEY_NAME` *(tùy chọn)* | `keypair-ci-cd-instance` |
| `TF_VAR_JENKINS_VOLUME_SIZE` *(tùy chọn)* | `50` |
| `TF_VAR_JENKINS_SSH_CIDR` *(tùy chọn)* | `0.0.0.0/0` |
| `TF_VAR_JENKINS_UI_CIDR` *(tùy chọn)* | `0.0.0.0/0` |
| `TF_VAR_JENKINS_UI_PORT` *(tùy chọn)* | `8080` |
| `TF_VAR_SONARQUBE_UI_CIDR` *(tùy chọn)* | `0.0.0.0/0` |
| `TF_VAR_SONARQUBE_UI_PORT` *(tùy chọn)* | `9000` |

> `TF_VAR_aws_region` được workflow gán tự động từ secret `AWS_REGION`.
> `worker_ingress_rules` không truyền qua secret (mặc định `[]`); nếu cần thì
> khai báo trong `terraform.tfvars` khi chạy local hoặc bổ sung biến môi trường.

### Lưu ý về S3 backend

- `terraform/backend.tf` trỏ tới bucket `odoo-devsecops-tfstate-22521215-ap-southeast-2`,
  key `odoo-infra/terraform.tfstate`, region `ap-southeast-2`, `encrypt = true`,
  `use_lockfile = true`.
- **Bucket và quyền truy cập phải được chuẩn bị trước**; workflow không tạo bucket.
- IAM credentials dùng trong CI cần quyền đọc/ghi bucket này để đọc và cập nhật state.

## Phạm vi triển khai của repo infra

- [x] Khởi tạo cấu trúc Terraform (`vpc`, `routetable`, `security_group`, `ec2`)
- [x] Cung cấp VPC, public/private subnet, IGW và route tables
- [x] Cung cấp EC2 **Controller** trong public subnet với Public IP động
- [x] Cung cấp `var.worker_count` EC2 **Worker** trong private subnet, không Public IP
- [x] Tách Security Group chuyên dụng cho Controller, Worker và Jenkins
- [x] Quản lý default Security Group ở trạng thái không ingress/egress
- [x] Cung cấp rule mạng cho Squid `3128` và các cổng RKE2/Cilium giữa các node
- [x] Tự động đặt hostname EC2 bằng `user_data`
- [x] Tách dung lượng root EBS: Controller 50 GiB, mỗi Worker 100 GiB
- [x] Cấu hình Safety Guard chặn Terraform khi EC2 dự án ở trạng thái non-running
- [x] Cấp phát Route 53 Hosted Zone và DNS records qua module `route53-dns`
- [x] Lưu Terraform state trên S3 với lockfile
- [x] GitHub Actions: CI (fmt/init/validate/checkov/plan), CD (apply) và destroy thủ công

## Ghi chú

- **State trên S3**, không commit `terraform.tfstate` (đã nằm trong `.gitignore`).
- Không có NAT Gateway: Worker không có Internet trực tiếp, phụ thuộc Squid proxy
  trên Controller.
- Public IP của Controller là IP động, thay đổi khi stop/start.
- `terraform.tfvars` bị `.gitignore`; dùng `terraform.tfvars.example` làm mẫu.
- `.gitignore` ở thư mục gốc bỏ qua `.terraform/`, `*.tfstate`, `*.tfstate.*`,
  `terraform.tfvars`, `*.pem`, `*.key`, `.env`, `tfplan`/`*.tfplan`.
