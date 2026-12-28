# Network 05 • DNS, NSS và TTL

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

Máy a dùng hosts trước DNS. Server .53 cache record từ .20, cùng mạng 192.168.1.0/24. File hosts ở /tmp/exam được mount riêng vào sandbox. Sau khi sửa chạy `cp hosts hosts.active` để nạp lại cấu hình.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “API đã chuyển từ .19 sang .20. Nhóm DNS bảo bản ghi đã đúng nhưng ứng dụng vẫn đi tới địa chỉ cũ.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
