# Network 03 • SYN tới đích nhưng thiếu đường về

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

A 10.10.1.10/24 → R .1 mỗi LAN → B 10.10.2.20/24. HTTP 8080 mở trên cả hai. Không dùng NAT. Chỉ sửa route trên b ở Q3.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “Client A gọi B qua router R. SYN tới B nhưng không có phản hồi về A. Không được dùng NAT.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
