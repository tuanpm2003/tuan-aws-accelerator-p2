# Images và Layer Mechanism

---

# 1. Docker Image là gì?

Docker Image là bản đóng gói read-only chứa mọi thứ cần thiết để chạy ứng dụng.

Một Image thường gồm:

- Source code
- Runtime
- Libraries
- System packages
- Environment variables
- Default command

Ví dụ:

```text id="3l98tc"
nginx:alpine
python:3.12-alpine
mysql:8
node:22-alpine
```

Container được tạo ra từ Image.

```text id="c77r1u"
Image
  ↓
Container
```

---

# 2. Cách đọc tên Image

Tên đầy đủ của Image có dạng:

```text id="jiq2vf"
[registry/][namespace/]repository[:tag]
```

Ví dụ đầy đủ:

```text id="o71zfb"
docker.io/library/nginx:alpine
```

---

# Phân tích

```text id="o91kzs"
docker.io / library / nginx : alpine
```

| Thành phần | Ý nghĩa    |
| ---------- | ---------- |
| docker.io  | Registry   |
| library    | Namespace  |
| nginx      | Repository |
| alpine     | Tag        |

---

# 3. Registry

Registry là nơi lưu trữ Docker Images.

Ví dụ:

- Docker Hub
- Amazon ECR
- GitHub Container Registry
- GitLab Container Registry

---

## Registry mặc định

Nếu không ghi registry, Docker dùng:

```text id="x574gc"
docker.io
```

tức Docker Hub.

---

# 4. Namespace

Namespace là tên người dùng hoặc tổ chức sở hữu Image.

Ví dụ:

```text id="o62vj7"
library/nginx
bitnami/postgresql
myteam/backend
```

---

## library namespace

```text id="th88m5"
library
```

là namespace chứa Official Images.

Ví dụ:

```text id="9gjtcu"
nginx
python
mysql
redis
```

Khi bạn gõ:

```bash id="knig71"
docker pull nginx
```

Docker hiểu là:

```text id="dq3bie"
docker.io/library/nginx:latest
```

---

# 5. Repository

Repository là tên Image.

Ví dụ:

```text id="f1gy57"
nginx
python
postgres
redis
```

---

# 6. Tag

Tag dùng để chỉ phiên bản hoặc biến thể của Image.

Ví dụ:

```text id="b0m4x2"
nginx:alpine
python:3.12-alpine
node:22-slim
mysql:8
```

---

## Default Tag

Nếu không ghi tag:

```bash id="acygc8"
docker pull nginx
```

Docker hiểu là:

```text id="lvfvkl"
nginx:latest
```

---

# Lưu ý về latest

```text id="wlfdxs"
latest
```

không chắc chắn là phiên bản mới nhất.

Nó chỉ là tag mặc định nếu bạn không chỉ định tag.

Ví dụ:

```text id="s4vgwl"
myapp:latest
```

có thể là Image cũ.

---

## Best Practice

Trong môi trường thật, nên dùng tag cụ thể:

```text id="iu5ojp"
nginx:1.27-alpine
python:3.12-alpine
node:22-alpine
```

Không nên phụ thuộc vào:

```text id="pl90s9"
latest
```

---

# 7. Pull Image từ Docker Hub

Lệnh:

```bash id="t0fkl8"
docker pull python:3.12-alpine
```

Docker sẽ tải Image từ Docker Hub.

---

# Ví dụ output

```text id="ckzewu"
3.12-alpine: Pulling from library/python
d17f077ada11: Already exists
3124cc6c064b: Pull complete
74bec2074998: Pull complete
05b6ee55fad3: Pull complete
Digest: sha256:...
```

---

# Giải thích

## Pulling from library/python

Image được lấy từ:

```text id="veutcx"
docker.io/library/python
```

---

## Pull complete

Layer được tải thành công.

---

## Already exists

Layer đã có sẵn trên máy.

Docker không tải lại.

---

# 8. Docker Image gồm nhiều Layer

Một Image không phải là một file duy nhất.

Image được tạo từ nhiều:

```text id="h5iz7b"
Read-only Layers
```

Ví dụ:

```text id="lctefn"
Layer 1: Alpine base
Layer 2: Install Python
Layer 3: Set ENV
Layer 4: CMD
```

---

# 9. Layer được chia sẻ giữa nhiều Image

Ví dụ pull:

```bash id="lg33h2"
docker pull python:3.12-alpine
docker pull python:3.13-alpine
```

Cả hai có thể dùng chung:

```text id="gh1y9j"
Alpine base layer
```

---

# Minh họa

```text id="glkox5"
python:3.12-alpine        python:3.13-alpine
        │                          │
        │                          │
   py3.12 layer              py3.13 layer
        │                          │
        └────── Alpine Layer ──────┘
                 Shared
```

---

# Lợi ích của Shared Layers

- Tiết kiệm dung lượng
- Pull nhanh hơn
- Build nhanh hơn
- Cache tốt hơn

---

# 10. Xem Images trên máy

```bash id="5ogru6"
docker images
```

Ví dụ:

```text id="kgorfc"
REPOSITORY   TAG           SIZE
python       3.13-alpine   48.7MB
python       3.12-alpine   48.6MB
```

---

## Lưu ý về SIZE

Cột:

```text id="c9a1yc"
SIZE
```

không phản ánh chính xác tổng dung lượng thật.

Vì shared layer có thể bị tính lặp ở nhiều Image.

---

# Xem dung lượng thật

```bash id="a6t5fl"
docker system df
```

---

# 11. Tag Image

## Tag là gì?

Tag là một nhãn trỏ tới Image.

Lệnh:

```bash id="g6mngi"
docker tag python:3.12-alpine myapp:v1
```

---

# Kiểm tra

```bash id="ju422l"
docker images --format '{{.Repository}}:{{.Tag}} -> {{.ID}}'
```

Kết quả:

```text id="a52lsa"
myapp:v1             -> 2fdd31120aa2
python:3.12-alpine   -> 2fdd31120aa2
```

---

# Ý nghĩa

Cả hai tag trỏ tới cùng một:

```text id="8zbn9y"
IMAGE ID
```

Không copy Image mới.

---

# Một Image có thể có nhiều Tag

Ví dụ:

```text id="ug7n19"
myapp:v1
myapp:latest
myapp:stable
```

đều có thể trỏ tới cùng một Image.

---

# 12. Image ID và Digest

## Image ID

Image ID là định danh Image trên máy local.

Ví dụ:

```text id="sijmgd"
2fdd31120aa2
```

Được tính từ nội dung config của Image.

---

## Digest

Digest là định danh Image trên Registry.

Ví dụ:

```text id="m6d857"
sha256:abc123...
```

Digest là immutable.

Nghĩa là không thay đổi.

---

# Khác nhau giữa Tag và Digest

| Thành phần | Có thể thay đổi? | Dùng ở đâu                    |
| ---------- | ---------------- | ----------------------------- |
| Tag        | Có               | Dễ đọc, dễ dùng               |
| Digest     | Không            | Môi trường cần độ tin cậy cao |

---

# Pull bằng Digest

```bash id="byd2m6"
docker pull python@sha256:<digest>
```

---

## Khi nào dùng Digest?

Dùng khi cần đảm bảo:

```text id="4qph9q"
Pull đúng chính xác Image đó
```

Ví dụ:

- Production
- Security-sensitive environment
- CI/CD strict versioning

---

# 13. Inspect Image

## Xem lịch sử Layer

```bash id="c2emtx"
docker history python:3.12-alpine
```

Cho biết:

- Layer được tạo bởi lệnh nào
- Layer có dung lượng bao nhiêu

---

## Xem chi tiết Image

```bash id="dof7tc"
docker image inspect python:3.12-alpine
```

Trả về JSON gồm:

- RootFS.Layers
- Environment Variables
- Default Command
- OS
- Architecture

---

# Lấy OS/Architecture

```bash id="4uwi6k"
docker image inspect python:3.12-alpine \
  --format '{{.Os}}/{{.Architecture}}'
```

Ví dụ:

```text id="zew4e4"
linux/amd64
```

---

# 14. Tìm Image trên Docker Hub

```bash id="i0smeu"
docker search postgres
```

Hiển thị:

- Tên Image
- Mô tả
- Stars
- Official hay không

---

# Lưu ý

CLI chỉ cung cấp thông tin cơ bản.

Để xem đầy đủ:

- Tags
- Documentation
- Usage
- Dockerfile
- Version

nên xem trên Docker Hub website.

---

# 15. Cách chọn Image an toàn

## Ưu tiên Official Images

Ví dụ:

```text id="v9e9ui"
library/nginx
library/python
library/mysql
```

---

## Ưu tiên Alpine / Slim

Ví dụ:

```text id="pcuzfr"
node:22-alpine
python:3.12-slim
nginx:alpine
```

Lợi ích:

- Nhẹ
- Pull nhanh
- Ít package thừa
- Giảm attack surface

---

## Tránh Image không rõ nguồn gốc

Vì bạn đang chạy:

```text id="f4ypkm"
Code của người khác
```

trên máy hoặc server.

---

# 16. Cleanup

## Xóa Tag / Image

```bash id="mhw60w"
docker rmi myapp:v1 python:3.12-alpine python:3.13-alpine
```

---

# Xóa toàn bộ Image không dùng

```bash id="ms7xn0"
docker image prune -a
```

Lệnh này sẽ hỏi xác nhận trước khi xóa.

---

# Kiểm tra dung lượng Docker

```bash id="mk5bnt"
docker system df
```

---

# Tóm tắt lệnh quan trọng

## Pull Image

```bash id="v41h89"
docker pull python:3.12-alpine
```

---

## Xem Images

```bash id="q2tqqg"
docker images
```

---

## Tag Image

```bash id="h1rg6s"
docker tag python:3.12-alpine myapp:v1
```

---

## Inspect Image

```bash id="1rkgou"
docker image inspect python:3.12-alpine
```

---

## Xem lịch sử Layer

```bash id="ys1q36"
docker history python:3.12-alpine
```

---

## Tìm Image

```bash id="uf2zm8"
docker search postgres
```

---

## Xóa Image

```bash id="34vcz8"
docker rmi image-name:tag
```

---

# Kiến thức phỏng vấn Docker

### Image name đầy đủ gồm những gì?

```text id="ff9k37"
registry/namespace/repository:tag
```

---

### Nếu không ghi registry thì Docker dùng gì?

Docker dùng Docker Hub:

```text id="f0ovij"
docker.io
```

---

### Nếu không ghi tag thì Docker dùng tag nào?

Docker dùng:

```text id="ze79pa"
latest
```

---

### latest có luôn là mới nhất không?

Không.

`latest` chỉ là tag mặc định.

---

### Image gồm những gì?

Image gồm nhiều read-only layers.

---

### Already exists khi pull nghĩa là gì?

Layer đó đã có trên máy nên Docker không tải lại.

---

### Tag Image có copy Image mới không?

Không.

Tag chỉ là nhãn trỏ tới cùng một Image ID.

---

### Image ID khác Digest như thế nào?

Image ID định danh Image local.

Digest định danh Image trên Registry và immutable.

---

### Vì sao nên dùng tag cụ thể?

Để tránh Image thay đổi bất ngờ khi deploy.

---

### Vì sao nên dùng Alpine/Slim?

Để Image nhẹ hơn, pull nhanh hơn và an toàn hơn.

---

# Ghi nhớ nhanh

```text id="dpn4zh"
Image Name
=
registry/namespace/repository:tag
```

---

```text id="8w52f1"
Image
=
Read-only Layers
```

---

```text id="b3zwlr"
Tag
=
Label trỏ tới Image
```

---

```text id="ixth6p"
Digest
=
Immutable ID trên Registry
```

---

```text id="ygnzgn"
Already exists
=
Layer đã có, không cần tải lại
```

---

# Công thức thực tế

```text id="5h4hc9"
docker pull
      ↓
Download Layers
      ↓
docker images
      ↓
docker tag
      ↓
docker push
      ↓
Registry
```
