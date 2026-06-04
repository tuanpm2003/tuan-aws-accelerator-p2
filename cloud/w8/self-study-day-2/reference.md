# Reference

---

# Docker

Link: https://kkloudtarus.net/en/blog/what-docker-is-and-why-you-should-use-it

---

# Kiến thức cần nhớ

---

## Terraform

### Sensitive, Ephemeral and Write-Only Arguments

Sensitive:

- Giúp Ẩn dữ liệu nhạy cảm khỏi màn hình Terminal. (Giá trị vẫn nằm trong State)
- Tự động lan truyền sensitive.

Ephemeral Resources:

- Dùng cho dữ liệu tạm, không lưu vào State hay Plan
- Mục đích là đọc rồi truyền cho resouce khác

Write-Only Arguments:

- Gửi Secrets lên AWS nhưng không lưu trên State

Best Practices:

1. Không hardcode password trong .tf.
2. Lưu Terraform State trên S3 được mã hóa bằng KMS.
3. Bật Versioning cho bucket chứa State.
4. Dùng Secrets Manager hoặc Vault để lưu secret.
5. Dùng Ephemeral để đọc secret.
6. Dùng Write-Only để ghi secret.
7. Chỉ dùng Sensitive khi muốn ẩn khỏi màn hình, không xem nó là giải pháp bảo mật hoàn chỉnh.

---

## Docker

Namespaces :

- Cho phép Container nhìn thấy cái gì.

Cgroups :

- Container được sử dụng bao nhiêu tài nguyên. Giới hạn CPU, Ram, Disk I/O, Network cho từng container.

Union Filesystem :

- Filesystem dạng nhiều lớp (Layer).
