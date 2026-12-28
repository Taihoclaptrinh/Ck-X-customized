# Pod, namespace và luồng docker run

[← Nhật ký học](../README.md)

**23–24/12/2026 · [On-prem 01 Q2](../linux/onprem-001.md) và câu hỏi về Docker**

## Năm câu mình đã trả lời

Tình huống gồm Pod A chạy nginx và backend, Pod B chạy Redis. Giả sử các Pod thông thường, không dùng hostNetwork.

| Câu | Cách mình trả lời | Chốt lại |
|---|---|---|
| 1. Nginx gọi backend qua localhost:8080? | Được vì chung port trong Pod | Cùng network namespace nên chung loopback. Backend cần listen trên địa chỉ phù hợp. |
| 2. Nginx gọi Redis ở Pod B qua localhost? | Không vì khác mạng | Đúng kết luận. Hai Pod có thể liên lạc qua mạng cluster nhưng localhost là của từng Pod. Dùng IP hoặc Service của Redis. |
| 3. Redis dùng port 80 được không? | Được vì hai mạng khác nhau | Hai network namespace tách biệt có thể dùng cùng port. |
| 4. Nginx có thấy process backend? | Mặc định không, vì PID namespace khác | Đúng. Pod có thể được cấu hình `shareProcessNamespace` để chia sẻ. |
| 5. Cơ chế giới hạn nginx ở 512 MiB? | Cgroup | Đúng. Đối chiếu `memory.max` trên cgroup v2. |

Trong output mình gửi từ Pod collector, hai container cùng `net:[4026533692]` nhưng có PID namespace khác nhau. Đây là lý do cả hai có thể có PID 1 riêng trên cùng một network stack.

## Khi mình chạy docker run, ai làm gì?

Mình muốn đi từ lệnh tạo container đến Linux kernel. Đây là luồng minh họa phổ biến trên Linux với runtime runc.

~~~text
docker CLI → dockerd → containerd → containerd-shim → runc → Linux kernel
~~~

1. CLI gửi yêu cầu tới Docker Engine. Dockerd điều phối image, cấu hình, mount và network.
2. Containerd quản lý vòng đời container và task. Với runtime này, shim làm trung gian giữa containerd và tiến trình container.
3. Runc đọc OCI spec và yêu cầu kernel thiết lập namespace, cgroup, root filesystem cùng các ràng buộc rồi thực thi tiến trình.
4. Sau khi tạo và start, runc thường thoát. Shim tiếp tục theo dõi quá trình chạy, I/O và trạng thái thoát. Kernel lập lịch CPU và quản lý bộ nhớ.
5. Image mang userspace của ứng dụng. Container Linux sử dụng kernel của môi trường host chạy container.

**Mình hỏi thêm về Docker Q5** — `systemd` trong đề thuộc máy đích. Terminal CK-X nằm trong container. Chuẩn bị file cấu hình mẫu và validate cấu hình daemon là bước riêng, chưa áp dụng cấu hình lên máy đích.

**Tự kiểm tra** — Nếu runc đã thoát mà nginx vẫn chạy, ai giữ thông tin thoát của tiến trình? Vì sao giới hạn CPU vẫn có hiệu lực?

[Xem lại quota và cgroup](tai-nguyen.md)
