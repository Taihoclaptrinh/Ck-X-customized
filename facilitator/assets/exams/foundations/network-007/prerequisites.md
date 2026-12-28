# Network 07 • TLS, SNI và CA

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

B 192.168.1.20:443 có admin và checkout dưới shop.test. Dùng CA tạm ca.pem. Chỉ sửa proxy.conf. Không in key. Sau mỗi lần sửa proxy.conf chạy `./lab b nginx -p /tmp/exam/ -c proxy.conf -t` rồi `./lab b nginx -p /tmp/exam/ -c proxy.conf -s reload`. Xem `tail access.txt` (connection, host, method, URI, status, upstream_status).

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “Khi client dùng tên checkout.shop.test, server trả chứng chỉ mặc định. Team đề xuất tắt xác minh TLS.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
