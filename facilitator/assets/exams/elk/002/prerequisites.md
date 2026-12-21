Fluentd phát cả INFO và ERROR nhưng Kibana trống. Lần theo đường đi từ tag tới index và data view.

1. Lọc trước khi ghi để tránh rác trong index
2. Khôi phục output HTTP của Fluentd
3. Kết nối Discover với index

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng `./api GET /_cluster/health` hoặc `./api POST /index/_search @query.json`. Đối số thứ ba là JSON hoặc @file. ES single-node chỉ dành cho lab, tắt xác thực và lưu tạm. Không xóa Pod es hoặc mở cổng ra ngoài. Dùng API Kibana qua ./api. Muốn xem UI, chạy `kubectl -n logs port-forward --address=0.0.0.0 svc/kibana 5601:5601` trong jumphost trên mạng Compose riêng, mở http://jumphost:5601 trong trình duyệt desktop CK-X rồi Ctrl+C sau khi xem.

Cần mạng để kéo image. Xem `kubectl -n logs get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
