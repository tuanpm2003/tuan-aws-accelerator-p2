# Terraform Part 8: Secrets, Sensitive, Ephemeral và Write-Only Arguments

# Tại sao Secret trong Terraform là vấn đề?

Terraform State lưu toàn bộ thuộc tính của resource.

Ví dụ:

- Database Password
- API Key
- Secret Key
- Access Token

Nếu không xử lý đúng cách, các thông tin này sẽ xuất hiện trong:

```text
terraform.tfstate
```

Bất kỳ ai có quyền đọc State File đều có thể lấy được secret.

---

# 1. Sensitive

## Mục đích

Ẩn dữ liệu nhạy cảm khỏi màn hình Terminal.

Ví dụ:

```hcl
variable "db_password" {
  type      = string
  sensitive = true
  default   = "super-secret-123"
}

output "password_echo" {
  value     = var.db_password
  sensitive = true
}
```

Khi chạy:

```bash
terraform apply
```

Terraform hiển thị:

```text
password_echo = (sensitive value)
```

Thay vì:

```text
password_echo = super-secret-123
```

---

## Tính năng lan truyền (Propagation)

Terraform tự động đánh dấu các giá trị được tạo từ secret là Sensitive.

Ví dụ:

```hcl
length(var.db_password)
```

hoặc:

```hcl
"postgres://${var.db_password}"
```

đều được xem là Sensitive.

---

## Lỗi thường gặp

Nếu output chứa secret nhưng không khai báo:

```hcl
sensitive = true
```

Terraform sẽ báo lỗi:

```text
Output refers to sensitive values
```

---

## Xem giá trị thật

```bash
terraform output -raw password_echo
```

Kết quả:

```text
super-secret-123
```

---

## Nhược điểm lớn nhất

Kiểm tra State:

```bash
grep 'super-secret-123' terraform.tfstate
```

Kết quả:

```text
super-secret-123
```

Secret vẫn tồn tại trong State File.

### Kết luận

Sensitive chỉ:

- Ẩn trên màn hình
- Ẩn output

Nhưng:

- Không ẩn trong State
- Không ẩn trong Plan

---

# 2. Ephemeral Resources

## Terraform 1.10+

Terraform giới thiệu:

```hcl
ephemeral
```

Dùng cho dữ liệu chỉ tồn tại trong một lần chạy.

Ví dụ:

```hcl
ephemeral "aws_secretsmanager_secret_version" "db" {
  secret_id = "my-db-secret"
}
```

---

## Đặc điểm

Terraform KHÔNG lưu:

- State
- Plan

Đối với Ephemeral Resource.

Khác với:

```hcl
resource "..."
```

luôn được ghi vào State.

---

## Trường hợp sử dụng

Đọc Secret từ:

- AWS Secrets Manager
- HashiCorp Vault
- External Secret Store

Ví dụ:

```text
Secrets Manager
      ↓
Ephemeral Resource
      ↓
RDS Password
```

Secret được sử dụng nhưng không xuất hiện trong State.

---

# 3. Write-Only Arguments

## Terraform 1.11+

Terraform giới thiệu Write-Only Arguments.

Ý tưởng:

```text
Terraform
   ↓
Provider
   ↓
AWS
```

Sau khi gửi xong:

```text
Terraform quên luôn giá trị đó
```

Không lưu vào State hoặc Plan.

---

## Quy tắc đặt tên

Write-Only thường có:

```text
_wo
```

và:

```text
_wo_version
```

Ví dụ:

```hcl
password_wo
password_wo_version
```

---

## Ví dụ kiểu cũ

```hcl
resource "aws_secretsmanager_secret_version" "legacy" {
  secret_id     = aws_secretsmanager_secret.legacy.id
  secret_string = var.secret_value
}
```

Secret sẽ xuất hiện trong State.

---

## Ví dụ Write-Only

```hcl
resource "aws_secretsmanager_secret_version" "wo" {
  secret_id                = aws_secretsmanager_secret.wo.id
  secret_string_wo         = var.secret_value
  secret_string_wo_version = 1
}
```

Secret không xuất hiện trong State.

---

# Kiểm chứng thực tế

Kiểm tra State:

```bash
grep -o 'p@ssw0rd-bai8-demo' terraform.tfstate | wc -l
```

Kết quả:

```text
1
```

Password chỉ xuất hiện một lần từ:

```hcl
secret_string
```

Không phải từ:

```hcl
secret_string_wo
```

---

# Secret có lên AWS không?

Có.

Kiểm tra:

```bash
aws secretsmanager get-secret-value \
  --secret-id tf-series-bai8-wo
```

Kết quả:

```text
p@ssw0rd-bai8-demo
```

Terraform đã gửi thành công tới AWS nhưng không giữ lại trong State.

---

# Luồng xử lý Secret tốt nhất

## Không nên

Hardcode:

```hcl
default = "my-secret"
```

---

## Nên

### Cách 1: Biến môi trường

```bash
export TF_VAR_secret_value="my-secret"
```

### Cách 2: Khuyến nghị

```text
Secrets Manager
      ↓
Ephemeral Resource
      ↓
Write-Only Argument
      ↓
AWS Service
```

Secret không xuất hiện trong:

- Source Code
- Plan
- State

---

# So sánh 3 cơ chế

| Tính năng             | Sensitive | Ephemeral | Write-Only |
| --------------------- | --------- | --------- | ---------- |
| Ẩn trên CLI           | ✅        | ✅        | ✅         |
| Lưu trong State       | ✅        | ❌        | ❌         |
| Lưu trong Plan        | ✅        | ❌        | ❌         |
| Gửi tới AWS           | ✅        | Gián tiếp | ✅         |
| Terraform nhớ giá trị | ✅        | ❌        | ❌         |
| Terraform Version     | Tất cả    | 1.10+     | 1.11+      |

---

# Câu hỏi phỏng vấn thường gặp

### Sensitive có bảo vệ Secret trong State không?

Không.

Sensitive chỉ ẩn trên CLI.

---

### Cách tốt nhất để tránh Secret xuất hiện trong State?

Sử dụng:

- Ephemeral Resources
- Write-Only Arguments

---

### Ephemeral hỗ trợ từ phiên bản nào?

```text
Terraform 1.10+
```

---

### Write-Only hỗ trợ từ phiên bản nào?

```text
Terraform 1.11+
```

---

### \_wo_version dùng để làm gì?

Kiểm soát thời điểm cập nhật Secret.

Ví dụ:

```hcl
password_wo_version = 2
```

Terraform hiểu cần ghi lại giá trị mới.

---

# Best Practices

1. Không hardcode password trong file `.tf`.
2. Lưu Terraform State trên S3 có mã hóa KMS.
3. Bật Versioning cho S3 Bucket chứa State.
4. Sử dụng AWS Secrets Manager hoặc Vault.
5. Dùng Ephemeral để đọc Secret.
6. Dùng Write-Only để ghi Secret.
7. Không xem Sensitive là giải pháp bảo mật hoàn chỉnh.

---

# Ghi nhớ nhanh

```text
Sensitive  = Hide On Screen
Ephemeral  = Read Without Storing
Write-Only = Write Without Storing
```

## Công thức bảo mật hiện đại

```text
Secrets Manager
      ↓
Ephemeral Resource
      ↓
Write-Only Argument
      ↓
AWS Resource

=> Secret không xuất hiện trong State
```
