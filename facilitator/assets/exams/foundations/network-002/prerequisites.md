# Network 02 • Subnet, ARP và đường đi tới checkout

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

Máy a, b và gw nối cùng br0. Gateway không forward. Chạy `./lab a ip -br addr` rồi so với b. Chỉ sửa a ở Q3.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “A phải gọi được checkout trên B qua cùng bridge. Sơ đồ chuẩn là 192.168.1.0/24. A dùng .10, B dùng .20, gateway .1. Chỉ được đổi cấu hình IP trên A.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
