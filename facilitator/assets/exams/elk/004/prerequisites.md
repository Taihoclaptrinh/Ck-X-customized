Cùng một input nhận access log, JSON và dòng hỏng. Phân luồng trước khi đưa dữ liệu vào index.

1. Tách access log và ép kiểu
2. Đọc sự kiện JSON riêng
3. Định tuyến và cách ly dòng lỗi

Làm lần lượt trong `/tmp/exam` trên ckad9999.  Job dùng stdout để kiểm tra routing, không cần chạy Elasticsearch.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
