Gateway trả 500. Ghép log phản hồi từ ba service theo trace_id và tìm lỗi đầu tiên trong chuỗi.

1. Tìm request lỗi tại biên
2. Sắp xếp theo thứ tự phản hồi
3. Đối chiếu với toàn bộ lưu lượng

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng `./api GET /_cluster/health` hoặc `./api POST /index/_search @query.json`. Đối số thứ ba là JSON hoặc @file. ES single-node chỉ dành cho lab, tắt xác thực và lưu tạm. Không xóa Pod es hoặc mở cổng ra ngoài. Dữ liệu mẫu được nạp vào Elasticsearch. Trace ID giúp liên kết log, chưa thay thế distributed tracing.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
