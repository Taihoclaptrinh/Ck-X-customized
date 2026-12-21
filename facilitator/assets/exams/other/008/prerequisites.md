Dashboard trống dù cả hai Pod đang chạy. Tách lỗi lấy mẫu, xử lý nhãn và đánh giá rule.

1. Để lab gọn, Prometheus cũng là ứng dụng mẫu. Collector scrape /metrics của prom:9090 mỗi 5 giây.
2. Processor thêm nhãn vào điểm dữ liệu trước khi batch. Exporter mở endpoint mới trên collector:8889.
3. Prometheus scrape endpoint đó, lưu chuỗi thời gian và chạy PromQL định kỳ.

Làm theo thứ tự. Sửa /tmp/exam/otel.yml hoặc rules.yml, cập nhật ConfigMap tương ứng rồi restart Deployment. Chờ 30–60 giây sau rollout. up chỉ nói lần scrape có thành công, chưa chứng minh dữ liệu đầu nguồn đúng.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n metrics --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
