Ứng dụng chỉ ghi stdout. Thu log trên từng node mà không thêm sidecar vào mỗi Pod.

1. Cho agent đọc cả symlink và file đích
2. Giới hạn phạm vi đọc theo Pod và namespace
3. Giải mã JSON bên trong message

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng `./api GET /_cluster/health` hoặc `./api POST /index/_search @query.json`. Đối số thứ ba là JSON hoặc @file. ES single-node chỉ dành cho lab, tắt xác thực và lưu tạm. Không xóa Pod es hoặc mở cổng ra ngoài.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
