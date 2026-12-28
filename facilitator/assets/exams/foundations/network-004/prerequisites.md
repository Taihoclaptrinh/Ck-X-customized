# Network 04 • TCP, UDP và vòng đời socket

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

A .10 và B .20 trong 192.168.1.0/24. TCP ban đầu bind loopback trên b. UDP echo chạy cổng 8080 LAN. Các script client, restart và udp chạy qua ./lab.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “API TCP chạy trên 8080. Client từ máy khác nhận connection refused. Dịch vụ UDP echo dùng cùng số cổng vẫn hoạt động.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
