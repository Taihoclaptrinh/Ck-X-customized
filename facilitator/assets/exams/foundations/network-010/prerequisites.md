# Network 10 • Tự dựng mạng cho hai container

CK-X chuẩn bị 1 worker k3d. Bài chạy trên jumphost Ubuntu 22.04 privileged, Python 3.10, Bash, util-linux, iproute2 và gói trong jumphost/Dockerfile. Không cần CRD, image ứng dụng hay Internet sau khi khởi tạo. Dự trù 256 MiB ngoài cluster cho bài tập. Đây là dự toán, chưa đo peak.

Chưa có red hay blue. Dùng `./lab ip` cho namespace ngoài của bài. Khi tạo xong, dùng `./lab red` hoặc `./lab blue` cho lệnh bên trong. Không sử dụng Docker hay NAT.

Từ /tmp/exam, chạy `./lab true` và đọc setup.txt nếu lệnh lỗi. Nếu không có .ready hoặc không vào được namespace, đây là lỗi setup. Sự cố chủ ý sau khi setup thành công là “Hai tiến trình cần có IP riêng, cùng nghe port 8080 và liên lạc qua bridge. Không dùng Docker để dựng topology bên trong bài.”. Dùng terminal jumphost, không dùng kubeconfig host. Khi phiên kết thúc, sandbox tự thoát theo file .session.

Kịch bản kiểm thử và giới hạn được ghi trong [sổ tay](../../../../../docs/ck-x-hien-tai.md#linux-network).
