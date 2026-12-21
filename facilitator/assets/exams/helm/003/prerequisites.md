Pipeline CI phải tái tạo được cùng chart mà không tải dependency từ Internet. Tách cấu hình dùng chung khỏi chart ứng dụng.

1. Khai báo dependency có alias và điều kiện
2. Kiểm soát subchart qua parent values
3. Rebuild từ lock và kiểm tra ngân sách gián đoạn

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng Helm 3, namespace shop. Giữ lại release và file để chấm lại cuối lab. Không dùng kubectl edit để thay đổi tài nguyên do Helm quản lý.

Cần mạng để kéo image. Xem `kubectl -n shop get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
