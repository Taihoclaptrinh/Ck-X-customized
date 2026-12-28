# Network 08 • Firewall giữa hai LAN

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

A 10.10.1.10 và guest .99 → R (eth0 10.10.1.1, lan1 10.10.2.1) → B 10.10.2.20. B mở 8080 và 9090. Chỉ sửa iptables trên r qua `./lab r iptables`. Dùng curl -m 2 cho mọi thử nghiệm.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “Router R gọi được B:8080. A đi qua R lại timeout. Guest cùng LAN A phải tiếp tục bị chặn.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
