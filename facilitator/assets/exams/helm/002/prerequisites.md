Một override sai kiểu đã lọt vào bản production. Chặn lỗi ở bước render rồi triển khai cùng chart cho hai môi trường.

1. Đặt hợp đồng cho values
2. Phát hiện giá trị bị hardcode bằng render
3. Promote phiên bản đã đóng gói

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng Helm 3, namespace shop. Giữ lại release và file để chấm lại cuối lab. Không dùng kubectl edit để thay đổi tài nguyên do Helm quản lý.

Cần mạng để kéo image. Xem `kubectl -n shop get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
