# Docker là gì và tại sao nên sử dụng Docker

---

# Docker là gì?

Docker là một nền tảng giúp đóng gói ứng dụng cùng toàn bộ môi trường cần thiết để chạy ứng dụng đó.

Docker cho phép:

```text
Build Once
Run Anywhere
```

Ứng dụng sẽ chạy giống nhau trên:

- Máy Developer
- Máy Test
- Server Production
- Cloud Environment

---

# Vấn đề Docker giải quyết

Một ứng dụng không chỉ bao gồm source code.

Nó còn phụ thuộc vào:

- Runtime (NodeJS, Python, Java...)
- Thư viện (Libraries)
- Environment Variables
- Cấu hình hệ điều hành
- Các dependency khác

Ví dụ:

```text
Developer:
NodeJS 22

Server:
NodeJS 18
```

Ứng dụng có thể hoạt động trên máy Developer nhưng lỗi trên Server.

Đây chính là tình huống nổi tiếng:

```text
It works on my machine
```

---

# Docker giải quyết như thế nào?

Docker đóng gói:

```text
Application
+
Runtime
+
Libraries
+
Configuration
```

thành một đơn vị duy nhất gọi là:

```text
Container
```

Container mang theo toàn bộ môi trường cần thiết.

Do đó:

```text
Chạy được trên máy Dev
=
Chạy được trên Server
```

---

# Container và Virtual Machine (VM)

Trước Docker, cách phổ biến để cô lập môi trường là:

```text
Virtual Machine
```

---

# Virtual Machine

Kiến trúc:

```text
Hardware
    ↓
Hypervisor
    ↓
VM 1 (OS riêng)
VM 2 (OS riêng)
VM 3 (OS riêng)
```

Mỗi VM có:

- Kernel riêng
- Hệ điều hành riêng
- Thư viện riêng

---

## Ưu điểm

- Cô lập mạnh
- Chạy được nhiều hệ điều hành khác nhau

---

## Nhược điểm

- Dung lượng lớn (GB)
- Tốn RAM
- Khởi động chậm (vài phút)

---

# Container

Kiến trúc:

```text
Hardware
    ↓
Host OS
    ↓
Docker Engine
    ↓
Container 1
Container 2
Container 3
```

Các container:

- Dùng chung Kernel của Host
- Chỉ chứa Application và Libraries

---

## Ưu điểm

### Nhẹ

Dung lượng:

```text
MB thay vì GB
```

### Khởi động nhanh

```text
Giây thay vì phút
```

### Tiết kiệm tài nguyên

Một máy có thể chạy:

```text
Hàng chục hoặc hàng trăm Container
```

---

# So sánh VM và Container

| Tiêu chí           | Virtual Machine | Container |
| ------------------ | --------------- | --------- |
| Virtual hóa        | Hardware        | OS        |
| Hệ điều hành riêng | Có              | Không     |
| Dung lượng         | GB              | MB        |
| Tốc độ khởi động   | Phút            | Giây      |
| Số lượng chạy được | Ít              | Nhiều     |
| Hiệu năng          | Thấp hơn        | Cao hơn   |

---

# Các khái niệm quan trọng

## 1. Image

Image là bản mẫu (Blueprint) của ứng dụng.

Chứa:

- Source Code
- Runtime
- Libraries
- Configuration

Image không chạy trực tiếp.

Ví dụ:

```text
node:22
nginx:latest
mysql:8
```

---

## 2. Container

Container là một instance đang chạy của Image.

Ví dụ:

```text
Image
   ↓
Container A

Image
   ↓
Container B

Image
   ↓
Container C
```

Một Image có thể tạo nhiều Container.

---

## 3. Registry

Registry là nơi lưu trữ Image.

Ví dụ:

```text
Docker Hub
```

Website:

```text
https://hub.docker.com
```

Chức năng:

### Pull

Tải Image về máy.

```bash
docker pull nginx
```

### Push

Đẩy Image của bạn lên Registry.

```bash
docker push my-image
```

---

## 4. Dockerfile

Dockerfile là file mô tả cách build Image.

Ví dụ:

```dockerfile
FROM node:22

WORKDIR /app

COPY . .

RUN npm install

CMD ["npm", "start"]
```

Docker đọc Dockerfile để tạo Image.

---

# Vòng đời cơ bản của Docker

```text
Dockerfile
      ↓
docker build
      ↓
Image
      ↓
docker run
      ↓
Container
      ↓
docker push
      ↓
Registry
```

---

# Docker Swarm là gì?

Khi ứng dụng lớn lên:

- Nhiều người dùng hơn
- Nhiều máy chủ hơn
- Cần mở rộng hệ thống

Một máy không còn đủ.

---

## Ví dụ

Ứng dụng cần:

```text
5 instances
```

thay vì:

```text
1 instance
```

---

# Orchestration

Quản lý nhiều Container trên nhiều máy được gọi là:

```text
Container Orchestration
```

---

# Docker Swarm

Docker Swarm là công cụ Orchestration tích hợp sẵn trong Docker.

Swarm cho phép:

```text
Nhiều máy
=
Một Cluster
```

---

## Swarm tự động

### Phân phối Container

```text
Node A
Node B
Node C
```

---

### Tự động Scale

Ví dụ:

```text
Run 5 containers
```

Swarm tự triển khai.

---

### Tự động phục hồi

Container chết:

```text
Container Crash
```

Swarm tự khởi động lại.

---

### Load Balancing

Tự động cân bằng tải giữa các Container.

---

# Tại sao học Swarm?

Swarm đơn giản hơn Kubernetes.

Giúp hiểu:

- Cluster
- Service Discovery
- Load Balancing
- Rolling Update
- Orchestration

trước khi học Kubernetes.

---

# Lộ trình học trong series

## Phần 1: Docker Fundamentals

### Docker Architecture

Tìm hiểu:

- Docker Client
- Docker Daemon
- containerd
- runc

---

### Container Internals

Tìm hiểu:

- Namespace
- Cgroups
- Union Filesystem

---

### Docker Commands

- Run
- Stop
- Remove

Container

---

### Images

- Pull
- Push
- Tag

---

### Dockerfile

- Build Image
- Build Cache

---

### Storage

- Volumes
- Bind Mounts

---

### Networking

- Bridge Network
- Veth Pair
- Port Mapping

---

### Docker Compose

Quản lý nhiều Container bằng một file.

---

### Image Optimization

- Multi-stage Build
- Small Image
- Secure Image

---

# Phần 2: Docker Swarm

## Cluster Architecture

- Manager Node
- Worker Node
- Raft Consensus

---

## Service & Scaling

```bash
docker service scale
```

---

## Rolling Update

Deploy không downtime.

---

## Overlay Network

Mạng giữa nhiều node.

---

## Routing Mesh

Load Balancing giữa các node.

---

## Stack & Secrets

Triển khai ứng dụng nhiều service.

---

# Điều kiện học Docker

## Cần có

### Máy tính

- Windows
- Linux
- macOS

---

### Kiến thức Terminal cơ bản

Biết:

```bash
cd
ls
mkdir
rm
```

---

## Không cần

- Docker trước đó
- Kubernetes
- DevOps chuyên sâu

---

# Tổng kết

Docker giúp giải quyết vấn đề:

```text
"It works on my machine"
```

bằng cách đóng gói:

```text
Code
+
Runtime
+
Libraries
+
Configuration
```

vào Container.

---

# Công thức ghi nhớ

```text
Dockerfile
    ↓
Image
    ↓
Container
    ↓
Registry
```

---

# So sánh nhanh

```text
Image
=
Bản mẫu

Container
=
Ứng dụng đang chạy
```

---

```text
VM
=
Virtualize Hardware

Container
=
Virtualize Operating System
```

---

# Kiến thức phỏng vấn Docker

### Docker là gì?

Nền tảng đóng gói và chạy ứng dụng bằng Container.

---

### Container khác VM như thế nào?

Container dùng chung Kernel với Host OS nên nhẹ và nhanh hơn VM.

---

### Image là gì?

Bản mẫu dùng để tạo Container.

---

### Container là gì?

Instance đang chạy của Image.

---

### Dockerfile dùng để làm gì?

Mô tả cách build Image.

---

### Docker Hub là gì?

Registry lưu trữ Docker Images.

---

### Docker Swarm là gì?

Công cụ Orchestration tích hợp trong Docker để quản lý Container trên nhiều máy.

---

# Ghi nhớ nhanh

```text
Docker
    ↓
Image
    ↓
Container
    ↓
Swarm
```

Docker giải quyết:

```text
Build Once
Run Anywhere
```
