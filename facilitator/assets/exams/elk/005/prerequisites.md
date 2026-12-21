Đội trực cần một dashboard truy ra lỗi thanh toán thay vì tìm lại từ đầu mỗi ca.

1. Khai báo data view có thời gian
2. Lưu truy vấn Discover cho đội trực
3. Hiển thị bảng sự cố trên dashboard

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng `./api GET /_cluster/health` hoặc `./api POST /index/_search @query.json`. Đối số thứ ba là JSON hoặc @file. ES single-node chỉ dành cho lab, tắt xác thực và lưu tạm. Không xóa Pod es hoặc mở cổng ra ngoài. Dùng API Kibana qua ./api. Muốn xem UI, chạy `kubectl -n logs port-forward --address=0.0.0.0 svc/kibana 5601:5601` trong jumphost trên mạng Compose riêng, mở http://jumphost:5601 trong trình duyệt desktop CK-X rồi Ctrl+C sau khi xem.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
