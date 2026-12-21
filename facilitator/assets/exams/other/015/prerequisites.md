Một tiến trình hỗ trợ chạy mãi làm ứng dụng kẹt ở Init hoặc khiến Job không bao giờ Complete.

1. Kubelet đợi init container thường kết thúc. Với native sidecar, kubelet đợi container khởi động rồi tiếp tục.
2. Các container dùng chung mạng localhost. Muốn dùng chung file, phải mount cùng volume. startupProbe có thể chặn bước khởi động kế tiếp.
3. Khi app trong Job kết thúc, kubelet dừng native sidecar. Kiểm tra cả trạng thái Job và log app.

Ba manifest lỗi nằm trong /tmp/exam. Sửa bản sao rồi xóa và tạo lại đúng Pod hoặc Job vì nhiều trường của Pod là bất biến. Giữ nguyên tên và lệnh của ứng dụng.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n companions --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
