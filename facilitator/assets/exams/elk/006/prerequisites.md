Log tăng liên tục. Ứng dụng phải ghi qua một alias cố định dù index thay đổi.

1. Đặt giới hạn kích thước và tuổi lưu
2. Gắn policy vào thế hệ index tiếp theo
3. Kiểm chứng đường ghi trước và sau rollover

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng `./api GET /_cluster/health` hoặc `./api POST /index/_search @query.json`. Đối số thứ ba là JSON hoặc @file. ES single-node chỉ dành cho lab, tắt xác thực và lưu tạm. Không xóa Pod es hoặc mở cổng ra ngoài.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
