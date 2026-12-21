Buffer đầy sau đợt deploy. Phân loại lỗi retry được và lỗi dữ liệu, phục hồi log mà không ghi trùng.

1. Phân biệt backpressure và lỗi vĩnh viễn
2. Tách bản ghi sai kiểu trước khi retry
3. Replay có thể chạy lại nhiều lần

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng `./api GET /_cluster/health` hoặc `./api POST /index/_search @query.json`. Đối số thứ ba là JSON hoặc @file. ES single-node chỉ dành cho lab, tắt xác thực và lưu tạm. Không xóa Pod es hoặc mở cổng ra ngoài. Sự cố buffer dùng log mẫu. Cách ly và replay thao tác trên Elasticsearch thật.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
