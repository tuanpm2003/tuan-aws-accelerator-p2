# Terraform Fundamentals - Tổng hợp kiến thức cơ bản

## 1. Terraform là gì?

Terraform là công cụ **Infrastructure as Code (IaC)** của HashiCorp, cho phép định nghĩa và quản lý hạ tầng bằng code thay vì thao tác thủ công trên giao diện web.

Ví dụ thay vì:

- Tạo EC2 bằng AWS Console
- Tạo Security Group
- Tạo S3 Bucket

Ta mô tả bằng code:

```hcl
resource "aws_s3_bucket" "demo" {
  bucket = "tuan-demo-bucket"
}
```

Sau đó Terraform sẽ tự động triển khai lên AWS.

---

# 2. Vấn đề Terraform giải quyết

## 2.1 Không thể tái sử dụng (Reproducibility)

Nếu tạo môi trường Production bằng tay:

- Khó nhớ toàn bộ các bước
- Dễ cấu hình sai khi dựng môi trường Staging

Terraform cho phép tái tạo chính xác môi trường:

```bash
terraform apply
```

---

## 2.2 Configuration Drift

Ví dụ:

- Dev sửa Security Group trực tiếp trên AWS
- Không cập nhật tài liệu

Sau một thời gian:

- Không ai biết cấu hình thực tế đã thay đổi như thế nào

Terraform có thể phát hiện drift:

```bash
terraform plan
```

---

## 2.3 Không thể Review

Khi thao tác trên Console:

- Không có lịch sử thay đổi
- Không có Pull Request
- Không có người review

Terraform lưu hạ tầng dưới dạng code:

```git
+ ingress = ["0.0.0.0/0"]
```

Có thể review như source code thông thường.

---

# 3. Infrastructure as Code (IaC)

IaC là phương pháp quản lý hạ tầng bằng code.

Ví dụ:

- EC2
- VPC
- S3
- RDS
- IAM

được định nghĩa trong file:

```text
main.tf
```

Lợi ích:

- Version Control
- Review
- Audit
- Rollback
- Automation

---

# 4. Terraform là Declarative

## Imperative

Ra lệnh từng bước:

```text
1. Tạo Security Group
2. Tạo EC2
3. Attach Security Group
4. Gán Elastic IP
```

## Declarative

Chỉ mô tả trạng thái mong muốn:

```text
Tôi muốn:

- 1 EC2
- 1 Security Group
- 1 Elastic IP
```

Terraform sẽ tự quyết định thứ tự thực hiện.

---

# 5. Ba khái niệm quan trọng nhất

## 5.1 Provider

Provider là plugin giúp Terraform giao tiếp với nền tảng bên ngoài.

Ví dụ:

```hcl
provider "aws" {
  region = "us-west-2"
}
```

Các provider phổ biến:

- AWS
- Azure
- Google Cloud
- Kubernetes
- GitHub
- Cloudflare

---

## 5.2 Resource

Resource là đơn vị hạ tầng Terraform quản lý.

Ví dụ:

```hcl
resource "aws_instance" "web" {}
```

```hcl
resource "aws_s3_bucket" "data" {}
```

```hcl
resource "aws_security_group" "web_sg" {}
```

---

## 5.3 State

Terraform lưu trạng thái trong:

```text
terraform.tfstate
```

State chứa:

- Resource ID

* Thuộc tính Resource

- Mapping giữa Terraform và tài nguyên thật trên AWS

Ví dụ:

```json
{
  "id": "i-0123456789"
}
```

---

# 6. Terraform Workflow

```text
Write
 ↓
Plan
 ↓
Apply
 ↓
Destroy
```

---

## 6.1 Write

Viết file Terraform:

```hcl
resource "aws_s3_bucket" "demo" {
  bucket = "my-demo-bucket"
}
```

---

## 6.2 Plan

```bash
terraform plan
```

Hiển thị:

```text
+ create aws_s3_bucket.demo
```

Chưa tạo tài nguyên.

---

## 6.3 Apply

```bash
terraform apply
```

Triển khai tài nguyên thật lên AWS.

---

## 6.4 Destroy

```bash
terraform destroy
```

Xóa toàn bộ tài nguyên đã tạo.

Rất hữu ích cho:

- Lab AWS
- Sandbox
- Demo

* Tiết kiệm chi phí

---

# 7. Kiến trúc Terraform

```text
Terraform Core
       │
       │ gRPC
       ▼
AWS Provider
       │
       │ HTTPS
       ▼
AWS API
```

---

## Terraform Core

Chức năng:

- Đọc file .tf
- Đọc State

* Tạo Dependency Graph

- So sánh sự khác biệt
- Sinh Execution Plan

---

## Provider

Ví dụ:

```text
hashicorp/aws
```

Provider biết:

- Schema của Resource
- AWS API nào cần gọi

---

## AWS API

Provider sử dụng AWS SDK để gọi:

```text
RunInstances
CreateBucket
CreateRole
CreateVpc
```

---

# 8. Terraform hoạt động như thế nào?

Bước 1:

```hcl
resource "aws_instance" "web" {}
```

↓

Terraform Core phân tích cấu hình

↓

Gửi yêu cầu cho AWS Provider

↓

Provider gọi API AWS

↓

AWS trả về:

```text
i-1234567890
```

↓

Terraform lưu vào:

```text
terraform.tfstate
```

---

# 9. Các lệnh Terraform quan trọng

## terraform init

Khởi tạo project.

```bash
terraform init
```

Tác dụng:

- Download Provider
- Download Module

* Tạo thư mục `.terraform`

---

## terraform validate

Kiểm tra cú pháp.

```bash
terraform validate
```

Không gọi API AWS.

---

## terraform plan

Xem trước thay đổi.

```bash
terraform plan
```

---

## terraform apply

Triển khai thay đổi.

```bash
terraform apply
```

---

## terraform destroy

Xóa tài nguyên.

```bash
terraform destroy
```

---

# 10. Các lệnh nâng cao

## terraform fmt

Format code.

```bash
terraform fmt
```

---

## terraform console

Thử biểu thức HCL.

```bash
terraform console
```

Ví dụ:

```hcl
upper("aws")
```

Kết quả:

```text
AWS
```

---

## terraform graph

Sinh Dependency Graph.

```bash
terraform graph
```

---

## terraform import

Đưa tài nguyên có sẵn vào Terraform.

```bash
terraform import aws_s3_bucket.demo my-bucket
```

---

## terraform output

Hiển thị Output.

```bash
terraform output
```

---

## terraform state

Quản lý State.

```bash
terraform state list
```

---

# 11. State Management

State là thành phần quan trọng nhất của Terraform.

Nếu mất file State:

```text
terraform.tfstate
```

Terraform sẽ không biết:

- Resource nào đã tồn tại
- Resource nào do Terraform tạo

Trong môi trường Production nên dùng:

## Remote Backend

Ví dụ:

- Amazon S3

* Terraform Cloud

Ví dụ backend S3:

```hcl
terraform {
  backend "s3" {
    bucket = "terraform-state-prod"
    key    = "networking/terraform.tfstate"
    region = "us-west-2"
  }
}
```

---

# 12. Terraform trong AWS

- Core chịu trách nhiệm phân tích cấu hình và tạo kế hoạch thực thi
- Provider chịu trách nhiệm giao tiếp với nền tảng đích (AWS, Azure, GCP...)
- State lưu lại trạng thái thực tế của hạ tầng

Terraform thường dùng để quản lý:

## Networking

- VPC
- Subnet
- Route Table
- NAT Gateway
- Internet Gateway

## Compute

- EC2
- Auto Scaling Group
- ECS
- EKS

## Storage

- S3
- EBS

## Database

- RDS
- DynamoDB

## Security

- IAM
- KMS
- Security Group

## Monitoring

- CloudWatch
- SNS

---

# 13. Kiến thức tổng hợp cần nhớ

## Terraform là gì?

Công cụ Infrastructure as Code dùng để quản lý hạ tầng bằng code.

---

## Terraform là Declarative hay Imperative?

Declarative.

---

## Provider là gì?

Plugin giúp Terraform giao tiếp với AWS, Azure, GCP,... qua API

---

## Resource là gì?

Một tài nguyên hạ tầng Terraform quản lý.

Ví dụ:

- EC2
- S3
- IAM Role

---

## State là gì?

File lưu trạng thái thực tế của hạ tầng.

---

## Workflow của Terraform?

```text
Write
→ Plan
→ Apply
→ Destroy
```

---

## Lệnh xem trước thay đổi?

```bash
terraform plan
```

---

## Lệnh triển khai?

```bash
terraform apply
```

---

## Lệnh tải Provider?

```bash
terraform init
```

---

## Tại sao cần Remote State?

- Tránh mất State

* Hỗ trợ làm việc nhóm
* Hỗ trợ State Locking
* Dễ backup

---

# 14. Cài đặt Terraform

## macOS

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

## Ubuntu/Debian

```bash
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list

sudo apt update
sudo apt install terraform
```
