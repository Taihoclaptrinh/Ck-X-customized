# Network 11 • HTTPS treo khi tải file lớn

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

A 10.1.0.10 → R1 → R2 → B 10.2.0.20. Hai LAN MTU 1500, hai đầu link giữa router tên mid. Dùng `./lab a bash get health` hoặc `./lab a bash get report` để kiểm tra HTTPS với DNS cố định qua --resolve. Chỉ sửa firewall trên r2 tại Q3.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “Client mở được /health qua HTTPS nhưng tải /report bị timeout. Mục tiêu là tìm đúng đoạn mạng và phục hồi mà vẫn giữ firewall.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
