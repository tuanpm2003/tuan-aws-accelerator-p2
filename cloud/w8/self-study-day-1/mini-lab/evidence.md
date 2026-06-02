# Mini Lab: Terraform Provider, Resource và vòng đời init/plan/apply/destroy

## Tạo main.tf

Tạo file cấu hình chính:

```bash
main.tf
```

File này dùng để khai báo phiên bản Terraform, provider AWS, resource S3 bucket và các output cần hiển thị sau khi apply.

## Khai báo Terraform và AWS Provider

Trong file `main.tf`, khai báo block `terraform` như sau:

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

Ý nghĩa:

- `required_version = ">= 1.10"` yêu cầu máy chạy Terraform phiên bản 1.10 trở lên.
- `required_providers` khai báo provider cần dùng là AWS.
- `source = "hashicorp/aws"` cho biết provider được lấy từ Terraform Registry.
- `version = "~> 6.0"` cho phép dùng các phiên bản AWS provider thuộc nhánh 6.x, nhưng không tự động nâng lên 7.x để tránh lỗi do thay đổi lớn.

Tiếp theo, khai báo provider AWS:

```hcl
provider "aws" {
  region = "ap-southeast-1"
}
```

Provider được cấu hình để thao tác với AWS region `ap-southeast-1`. Thông tin credential không được ghi trực tiếp vào file Terraform. Terraform sẽ tự đọc credential từ môi trường, AWS CLI profile hoặc các cơ chế xác thực hợp lệ khác.

## Chạy terraform init

Sau khi viết cấu hình provider, chạy lệnh:

```bash
terraform init
```

![terraform-init](images/terraform-init.png)

Kết quả mong đợi:

- Terraform đọc block `required_providers`.
- Terraform tải AWS provider phù hợp với constraint `~> 6.0`.
- Thư mục `.terraform/` được tạo để lưu provider đã tải về.
- File `.terraform.lock.hcl` được tạo để khóa chính xác phiên bản provider và checksum.

File `.terraform.lock.hcl` nên được commit lên git để đảm bảo các thành viên khác hoặc CI/CD dùng cùng phiên bản provider. Ngược lại, thư mục `.terraform/` không nên commit vì chỉ là thư mục cài đặt cục bộ.

## Kiểm tra định dạng và cấu hình

Trước khi tạo resource thật trên AWS, chạy các lệnh kiểm tra:

```bash
terraform fmt -check
terraform validate
```

Ý nghĩa:

- `terraform fmt -check` kiểm tra file `.tf` có đúng định dạng chuẩn của Terraform hay không.
- `terraform validate` kiểm tra cú pháp HCL và tính hợp lệ cơ bản của cấu hình.

Nếu cấu hình hợp lệ, Terraform sẽ báo validate thành công.

## Khai báo resource S3 bucket

Trong file `main.tf`, khai báo resource:

```hcl
resource "aws_s3_bucket" "first" {
  bucket_prefix = "tf-series-bai2-"

  force_destroy = true

  tags = {
    Project = "tf-series"
    Bai     = "02"
  }
}
```

Ý nghĩa:

- `aws_s3_bucket` là loại resource cần tạo.
- `first` là tên local trong Terraform, dùng để tham chiếu resource này trong cấu hình.
- `bucket_prefix = "tf-series-bai2-"` cho phép AWS tạo tên bucket bắt đầu bằng prefix này và tự thêm hậu tố ngẫu nhiên để tránh trùng tên toàn cục.
- `force_destroy = true` cho phép Terraform xóa bucket ngay cả khi bên trong có object. Thiết lập này chỉ nên dùng trong môi trường lab.
- `tags` dùng để gắn nhãn cho resource, giúp nhận diện project và bài thực hành.

Sau đó khai báo output:

```hcl
output "bucket_name" {
  value = aws_s3_bucket.first.id
}

output "bucket_arn" {
  value = aws_s3_bucket.first.arn
}
```

Hai output này giúp hiển thị tên bucket và ARN sau khi resource được tạo thành công.

## Chạy terraform plan

Chạy lệnh:

```bash
terraform plan
```

![terraform-plan](images/terraform-plan.png)

Terraform sẽ so sánh cấu hình hiện tại với state và hạ tầng thực tế trên AWS để tạo kế hoạch thay đổi.

Kết quả cần chú ý:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

Ý nghĩa:

- `1 to add`: Terraform sẽ tạo mới 1 resource.
- `0 to change`: Không có resource nào cần cập nhật.
- `0 to destroy`: Không có resource nào bị xóa.

Trong phần chi tiết plan, các dòng bắt đầu bằng dấu `+` thể hiện resource hoặc thuộc tính sẽ được tạo. Một số giá trị như `bucket`, `arn`, `id` hiển thị là `(known after apply)` vì AWS chỉ sinh ra giá trị thật sau khi resource được tạo.

## Chạy terraform apply

Sau khi kiểm tra plan, chạy lệnh:

```bash
terraform apply
```

Nếu không dùng `-auto-approve`, Terraform sẽ yêu cầu xác nhận. Nhập:

```text
yes
```

![terraform-apply](images/terrraform-apply.png)

Sau khi apply thành công, Terraform tạo S3 bucket trên AWS và hiển thị output:

```text
bucket_name = "<ten-bucket-duoc-tao>"
bucket_arn  = "arn:aws:s3:::<ten-bucket-duoc-tao>"
```

Lúc này các giá trị từng là `(known after apply)` đã có giá trị thật do AWS trả về.

## Quan sát Terraform state

Sau khi apply, Terraform tạo hoặc cập nhật file:

```bash
terraform.tfstate
```

File state lưu mapping giữa resource trong cấu hình Terraform và resource thật trên AWS.

Có thể kiểm tra danh sách resource Terraform đang quản lý bằng lệnh:

```bash
terraform state list
```

Kết quả mong đợi:

```text
aws_s3_bucket.first
```

Có thể xem chi tiết state ở dạng dễ đọc hơn:

```bash
terraform show
```

State giúp Terraform biết resource `aws_s3_bucket.first` đang tương ứng với bucket thật nào trên AWS, bao gồm các thông tin như bucket name, ARN, region, tags và các thuộc tính khác.

Lưu ý quan trọng: file `terraform.tfstate` có thể chứa thông tin nhạy cảm ở dạng plain text, vì vậy không nên commit file này lên git trong project thật.

## Chạy lại terraform plan để kiểm tra tính idempotent

Sau khi apply thành công và không thay đổi file cấu hình, chạy lại:

```bash
terraform plan
```

Kết quả mong đợi:

```text
No changes. Your infrastructure matches the configuration.
```

Điều này cho thấy Terraform có tính idempotent: nếu cấu hình không đổi và hạ tầng thực tế vẫn khớp với state, Terraform sẽ không tạo thêm bucket mới.

Terraform thực hiện việc này bằng cách:

- Đọc cấu hình mong muốn trong file `.tf`.
- Đọc state hiện tại.
- Refresh thông tin resource thật từ AWS.
- So sánh ba nguồn thông tin trên để tính toán thay đổi cần thực hiện.

## Xóa resource bằng terraform destroy

Sau khi hoàn thành bài thực hành, chạy lệnh:

```bash
terraform destroy
```

Terraform sẽ hiển thị plan xóa resource:

```text
Plan: 0 to add, 0 to change, 1 to destroy.
```

Nhập `yes` để xác nhận xóa.

![terraform-destroy](images/terraform-destroy.png)

Sau khi destroy thành công:

```text
Destroy complete! Resources: 1 destroyed.
```

S3 bucket đã được xóa khỏi AWS. State cũng được cập nhật để phản ánh việc resource không còn tồn tại.

## Terraform remote state

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}
```

Tiếp theo tạo S3 Bucket chứa State

```hcl
resource "aws_s3_bucket" "state" {
  bucket_prefix = "tuan-tf-state-"

  force_destroy = true
}
```

Bật version để lưu lịch sử phiên bản State và khôi phục nếu lỗi:

```hcl
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}
```

Bật Encryption để mã hóa State khi lưu trên S3:

```hcl
resource "aws_s3_bucket_server_side_encryption_configuration" "state" {

  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
```

Chặn Public Access để không thể truy cập trực tiếp S3:

```hcl
resource "aws_s3_bucket_public_access_block" "state" {

  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

Apply Terraform:

- Terraform init
- Terraform plan
- Terraform apply

Sau khi xong thì

- Terraform state list

![applied-state](images/terraform-applied-state.png)

kết quả:

```text
aws_s3_bucket.state
aws_s3_bucket_versioning.state
aws_s3_bucket_server_side_encryption_configuration.state
aws_s3_bucket_public_access_block.state
```

### Khai báo S3 Backend

Tạo file main.tf bên trong thư mục terraform-app

```hcl
terraform {

  required_version = ">= 1.10"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {

    bucket = "tuan-tf-state-abc123xyz"

    key = "app/terraform.tfstate"

    region = "us-west-2"

    encrypt = true

    use_lockfile = true
  }
}

provider "aws" {
  region = "us-west-2"
}
```

### Tạo Resource Test

```hcl
resource "aws_s3_bucket" "app" {
  bucket_prefix = "tuan-app-"

  force_destroy = true
}
```

chạy: terraform init -> terraform plan -> terraform apply

![remote-state](images/terraform-remote-state.png)
