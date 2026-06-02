# Reference

---

## Terraform

### Terraform Documentation

Link: https://developer.hashicorp.com/terraform/docs

### Install Terraform

Link: https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli

### Create infrastructure with Terraform

Link: https://developer.hashicorp.com/terraform/tutorials/aws-get-started/aws-create

### Terraform best practice example

Link: https://github.com/antonbabenko/terraform-best-practices/tree/master/examples

---

# Kiến thức cần nhớ

## Terraform là nơi theo dõi tài nguyên

Vai trò của Terraform State trong việc quản lý hạ tầng, cách Terraform theo dõi tài nguyên thông qua State và cơ chế phát hiện Drift. Ngoài ra, tôi cũng nhận thức được tầm quan trọng của việc bảo vệ State vì đây là nơi chứa toàn bộ thông tin về hạ tầng và các dữ liệu nhạy cảm của hệ thống.

## Terraform xây dựng Dependency Graph

Terraform xây dựng Dependency Graph để tự động xác định thứ tự tạo và xóa tài nguyên. Tôi cũng nắm được cơ chế Implicit Dependency, cách sử dụng depends_on trong các trường hợp phụ thuộc ẩn và hiểu rằng -target chỉ nên được sử dụng như một công cụ hỗ trợ xử lý sự cố thay vì sử dụng thường xuyên trong quá trình triển khai hạ tầng.
