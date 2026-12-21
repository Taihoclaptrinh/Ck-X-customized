Worker rảnh suốt đêm nhưng đơn hàng có thể đến bất cứ lúc nào. Dùng độ dài queue để bật và tắt worker.

1. KEDA theo dõi Redis ngay khi không có Pod. ScaledObject cấu hình trigger và tạo HPA do operator quản lý.
2. KEDA kích hoạt từ 0. HPA điều chỉnh từ 1 trở lên. 12 đơn chia cho mục tiêu 5 cho 3 replica sau làm tròn.
3. Khi queue trống, KEDA đợi cooldown trước khi trả về 0. Xem events để phân biệt mất kết nối với queue rỗng.

Worker dùng pause để độ dài queue đứng yên khi quan sát. Bạn thay worker lấy đơn bằng redis-cli. Verify Q2 khi queue còn dữ liệu. Để chấm lại cả lab, lưu bằng chứng vào ConfigMap như đề.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n queue --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
