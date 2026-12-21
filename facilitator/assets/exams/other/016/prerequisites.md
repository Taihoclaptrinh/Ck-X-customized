Proxy đang chạy nhưng khách nhận 503, còn đường dẫn nội bộ lại bị mở ngoài ý muốn.

1. Listener nhận TCP trên 8080. HTTP connection manager chọn virtual host theo Host, rồi chọn route đầu tiên khớp.
2. Route chọn cluster. STRICT_DNS tìm địa chỉ Service. Sai cổng upstream thường gây 503, không có route phù hợp trả 404.
3. Timeout giới hạn thời gian chờ toàn request. Retry có giới hạn giúp tránh nhân tải khi upstream lỗi.

Làm tuần tự. Sửa /tmp/exam/envoy.yaml rồi cập nhật ConfigMap edge với key envoy.yaml và rollout restart deploy/edge. Dùng kubectl -n proxy exec probe -- curl -i -H "Host: catalog.test" http://edge:8080/items. Đợi rollout xong trước khi Verify.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n proxy --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
