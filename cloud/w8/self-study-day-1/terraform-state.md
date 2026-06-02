# Terraform State – What Terraform Stores, Why It's Needed, and Drift

## Nội dung đã học

### 1. Terraform State là gì?

Terraform State là tệp lưu trữ thông tin về các tài nguyên mà Terraform đang quản lý. State đóng vai trò là cầu nối giữa cấu hình Terraform và tài nguyên thực tế trên AWS.

Thông thường State được lưu trong:

```text
terraform.tfstate
```

Terraform sử dụng State để xác định tài nguyên nào đang được quản lý và thực hiện các thay đổi phù hợp khi chạy Plan hoặc Apply.

---

### 2. Vì sao Terraform cần State?

Terraform cần State vì các lý do sau:

#### Mapping tài nguyên

Terraform cần lưu mối liên hệ giữa:

```text
aws_s3_bucket.demo
```

và bucket thực tế trên AWS:

```text
tf-series-bai4-xxxxxxxx
```

Nếu không có State, Terraform sẽ không biết tài nguyên nào trên AWS tương ứng với Resource trong code.

#### Lưu thông tin Dependency

State lưu metadata về quan hệ phụ thuộc giữa các tài nguyên để Terraform có thể xác định đúng thứ tự tạo hoặc xóa tài nguyên.

#### Tăng hiệu năng

State lưu cache các thuộc tính của tài nguyên, giúp Terraform không phải gọi AWS API liên tục cho toàn bộ hạ tầng.

#### Hỗ trợ làm việc nhóm

Khi sử dụng Remote State, nhiều thành viên có thể cùng làm việc trên một hạ tầng và chia sẻ cùng một nguồn dữ liệu State.

---

### 3. Các lệnh làm việc với State

Liệt kê các Resource đang được quản lý:

```bash
terraform state list
```

Ví dụ:

```text
aws_s3_bucket.demo
```

Xem chi tiết một Resource trong State:

```bash
terraform state show aws_s3_bucket.demo
```

Lệnh này đọc trực tiếp từ State thay vì gọi AWS API.

---

### 4. Refresh Mechanism

Trước mỗi lần Plan hoặc Apply, Terraform thực hiện bước Refresh.

Terraform sẽ so sánh:

```text
Configuration (.tf)
        ↓
Terraform State
        ↓
AWS Reality
```

Quá trình này giúp Terraform xác định sự khác biệt giữa cấu hình mong muốn và trạng thái thực tế.

---

### 5. Configuration Drift

Drift xảy ra khi tài nguyên bị thay đổi bên ngoài Terraform.

Ví dụ:

- Chỉnh sửa Tag trên AWS Console
- Thay đổi Security Group bằng AWS CLI
- Một công cụ khác thay đổi tài nguyên

Terraform sẽ phát hiện sự khác biệt trong lần Plan tiếp theo.

Ví dụ:

```text
Env = production
↓
Env = dev
```

Terraform đề xuất đưa tài nguyên trở về trạng thái được định nghĩa trong code.

---

### 6. Refresh Only Mode

Terraform hỗ trợ chế độ:

```bash
terraform plan -refresh-only
```

Mục đích:

- Đồng bộ State với thực tế
- Không thay đổi hạ tầng trên AWS

Sử dụng khi thay đổi thủ công là hợp lệ và muốn cập nhật lại State.

Khác biệt:

| Chế độ                       | Nguồn sự thật |
| ---------------------------- | ------------- |
| terraform plan               | Configuration |
| terraform plan -refresh-only | AWS Reality   |

---

### 7. Bảo mật Terraform State

Terraform State lưu toàn bộ thuộc tính của tài nguyên dưới dạng Plain Text.

Có thể chứa:

- Database Password
- Secret Key
- Access Key
- Private Key

Vì vậy:

- Không commit terraform.tfstate lên Git
- Không chia sẻ State cho người không liên quan
- Nên lưu State trên Remote Backend được bảo vệ

---

## Kiến thức quan trọng cần ghi nhớ

- Terraform State là thành phần trung tâm của Terraform.
- State dùng để mapping Resource trong code với Resource thực tế trên AWS.
- Terraform thực hiện Refresh trước mỗi lần Plan hoặc Apply.
- Drift xảy ra khi tài nguyên bị thay đổi bên ngoài Terraform.
- terraform plan sẽ đưa hạ tầng về đúng cấu hình trong code.
- terraform plan -refresh-only sẽ cập nhật State theo trạng thái thực tế.
- Terraform State chứa dữ liệu nhạy cảm và cần được bảo vệ cẩn thận, không public.

---

# Remote State on S3 With use_lockfile

---

## Nội dung đã học

### 1. Vấn đề của Local State

Mặc định Terraform lưu State tại:

```text
terraform.tfstate
```

trong thư mục làm việc.

Điều này phù hợp khi học tập hoặc làm việc cá nhân nhưng tồn tại nhiều hạn chế.

#### Không thể chia sẻ

Mỗi người có một bản State riêng.

Khi nhiều người cùng quản lý hạ tầng:

- Không đồng bộ dữ liệu.
- Dễ gây xung đột.

#### Không an toàn

State chứa:

- Password
- Secret
- Access Key
- Private Key

Nếu lưu trên máy cá nhân hoặc commit lên Git sẽ gây rủi ro bảo mật.

#### Không chống ghi đồng thời

Nếu hai người cùng chạy:

```bash
terraform apply
```

có thể ghi đè State của nhau và gây sai lệch giữa hạ tầng thực tế với Terraform State.

---

### 2. Remote State là gì?

Remote State là việc lưu Terraform State trên một hệ thống lưu trữ tập trung.

Trong bài học sử dụng:

```text
Amazon S3
```

Lợi ích:

- Chia sẻ State cho nhiều người.
- Tăng tính bảo mật.
- Hỗ trợ State Locking.
- Dễ backup và phục hồi.

---

### 3. Backend là gì?

Backend là nơi Terraform lưu State.

Mặc định:

```text
Local Backend
```

Lưu trên máy.

Sau bài học:

```text
S3 Backend
```

Lưu trên Amazon S3.

---

### 4. Bài toán Chicken and Egg

Muốn dùng S3 làm Backend thì:

```text
Bucket phải tồn tại trước
```

Nhưng lại muốn dùng Terraform để tạo Bucket.

Đây gọi là:

```text
Chicken and Egg Problem
```

Giải pháp:

Tách thành 2 giai đoạn:

#### Bootstrap

Tạo S3 Bucket bằng Local State.

#### Main Infrastructure

Sử dụng chính Bucket đó làm Remote Backend.

---

### 5. Bootstrap State Bucket

Terraform tạo một S3 Bucket chuyên dùng để lưu State.

Bucket được cấu hình với:

#### Versioning

```hcl
resource "aws_s3_bucket_versioning" "state"
```

Cho phép:

- Lưu lịch sử State.
- Khôi phục phiên bản cũ nếu State bị lỗi.

---

#### Server Side Encryption

```hcl
resource "aws_s3_bucket_server_side_encryption_configuration" "state"
```

Sử dụng:

```text
AES256
```

Mã hóa State khi lưu trên S3.

---

#### Public Access Block

```hcl
resource "aws_s3_bucket_public_access_block" "state"
```

Ngăn Bucket bị public ngoài Internet.

---

### 6. Cấu hình S3 Backend

Ví dụ:

```hcl
terraform {

  backend "s3" {

    bucket = "tf-series-state-xxxxx"

    key = "app/terraform.tfstate"

    region = "ap-southeast-1"

    encrypt = true

    use_lockfile = true
  }

}
```

---

### Ý nghĩa các tham số

#### bucket

Tên S3 Bucket chứa State.

#### key

Đường dẫn file State trong Bucket.

Ví dụ:

```text
app/terraform.tfstate
```

#### region

Region của Bucket.

#### encrypt

Bật mã hóa State.

#### use_lockfile

Bật State Locking trên S3.

---

### 7. terraform init khi dùng Backend

Sau khi cấu hình Backend:

```bash
terraform init
```

Terraform sẽ:

- Khởi tạo Backend.
- Kết nối S3.
- Di chuyển Local State lên S3 (nếu có).

Kết quả:

State không còn nằm trên máy:

```text
terraform.tfstate
```

mà được lưu trên:

```text
s3://bucket-name/app/terraform.tfstate
```

---

### 8. State Locking

State Locking ngăn nhiều người chỉnh sửa State cùng lúc.

Ví dụ:

```text
User A
terraform apply
```

↓

Terraform tạo:

```text
terraform.tfstate.tflock
```

trên S3.

---

Nếu User B chạy:

```bash
terraform plan
```

hoặc

```bash
terraform apply
```

Terraform sẽ từ chối và báo lỗi:

```text
412 PreconditionFailed
```

Điều này đảm bảo:

```text
Chỉ một người được phép thay đổi State tại một thời điểm.
```

---

### 9. use_lockfile

Bài học nhấn mạnh:

Trước đây Terraform thường sử dụng:

```text
DynamoDB Table
```

để lock State.

Ví dụ:

```hcl
dynamodb_table = "terraform-lock"
```

Tuy nhiên:

```text
DynamoDB-based locking
đã bị Deprecate
```

và sẽ bị loại bỏ trong tương lai.

---

Cách mới:

```hcl
use_lockfile = true
```

Terraform sử dụng trực tiếp S3 để tạo lock file.

Ưu điểm:

- Không cần DynamoDB.
- Giảm chi phí.
- Triển khai đơn giản hơn.

---

### 10. force-unlock

Nếu tiến trình Terraform bị lỗi giữa chừng:

```text
.tflock
```

có thể bị giữ lại.

Khi đó sử dụng:

```bash
terraform force-unlock <LOCK_ID>
```

để giải phóng Lock.

Chỉ nên dùng khi chắc chắn không còn ai đang thao tác với State.

---

## Kiến thức quan trọng cần ghi nhớ

### Local State có nhược điểm gì?

- Không chia sẻ được.
- Không an toàn.
- Không hỗ trợ Locking.

---

### Backend là gì?

Nơi Terraform lưu State.

---

### Remote State phổ biến nhất?

```text
Amazon S3
```

---

### State Bucket nên có gì?

- Versioning
- Encryption
- Public Access Block

---

### Backend S3 cần những gì?

```hcl
bucket
key
region
encrypt
use_lockfile
```

---

### use_lockfile dùng để làm gì?

Bật cơ chế State Locking trên S3.

---

### DynamoDB Locking hiện tại thế nào?

Đã bị Deprecate.

Khuyến nghị sử dụng:

```hcl
use_lockfile = true
```

---

### force-unlock dùng khi nào?

Khi Lock bị treo và chắc chắn không còn tiến trình Terraform nào đang chạy.
