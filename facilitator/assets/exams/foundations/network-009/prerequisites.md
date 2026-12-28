# Network 09 • DNAT, SNAT và conntrack

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

A 198.51.100.10 → R (wan 198.51.100.1, lan 10.20.0.1) → B 10.20.0.20:80. VIP là IP wan của r. Chỉ sửa bảng nat qua `./lab r iptables -t nat`, không thêm route cho b.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “Client ngoài mạng gọi VIP:8080. Backend chỉ nghe 80 và không có route tới mạng client. Cần xử lý cả hai chiều.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
