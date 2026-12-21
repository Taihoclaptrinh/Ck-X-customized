Một bản nâng cấp deploy được nhưng readiness luôn lỗi. Đọc lịch sử để chứng minh rollback, sửa cấu hình và tạo kiểm thử HTTP sau triển khai.

1. Diễn tập rollout lỗi có tự phục hồi
2. Sửa values và chuẩn bị test hook
3. Xác minh bản phát hành bằng request qua Service

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng Helm 3, namespace shop. Giữ lại release và file để chấm lại cuối lab. Không dùng kubectl edit để thay đổi tài nguyên do Helm quản lý.

Cần mạng để kéo image. Xem `kubectl -n shop get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
