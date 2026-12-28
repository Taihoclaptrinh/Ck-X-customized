# Linux 04 • Quyền traverse, ACL và SGID

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

Thư mục conf có app.ini. Dùng UID số 2101 cho agent, 2102 và 2103 cho ops, 2104 cho guest. Chạy thử dưới UID bằng `./lab setpriv --reuid=2101 --regid=2101 --clear-groups cat conf/app.ini`. Ops dùng GID 2200. Chỉ sửa trong /tmp/exam.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “Agent cần đọc một file cấu hình đã biết tên. Nhóm vận hành muốn cùng sửa dữ liệu, tài khoản guest không được đọc.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
