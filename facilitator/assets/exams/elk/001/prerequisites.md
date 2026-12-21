Báo cáo lỗi đếm cả 404 và sắp xếp thời gian xử lý theo chuỗi. Thiết kế lại kiểu dữ liệu trước khi nạp log.

1. Định nghĩa mapping trước khi ingest
2. Nạp lại log mà không tăng số document
3. Phân biệt 5xx và lỗi phía client

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng `./api GET /_cluster/health` hoặc `./api POST /index/_search @query.json`. Đối số thứ ba là JSON hoặc @file. ES single-node chỉ dành cho lab, tắt xác thực và lưu tạm. Không xóa Pod es hoặc mở cổng ra ngoài.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
