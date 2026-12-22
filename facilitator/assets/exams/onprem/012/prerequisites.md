Đi từ DNS và EndpointSlice tới quyền file trong container. Dùng bằng chứng để rollback đúng revision rồi xác minh từ client.

1. Từ DNS đến EndpointSlice
2. Từ HTTP status xuống Linux
3. Phục hồi và chứng minh đúng nội dung

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Các lỗi nằm trong workload thật. Setup tạo lần lượt hai revision. Đợi file incident.json xuất hiện.
