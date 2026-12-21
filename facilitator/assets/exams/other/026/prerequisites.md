Một slot duy nhất đang bận. Batch quan trọng có được phép đẩy workload cũ đi hay chỉ đứng đầu hàng chờ?

1. PriorityClass là tài nguyên toàn cluster. Điểm cao hơn đứng trước trong hàng đợi. Các mức âm giữ ưu tiên dưới Pod hệ thống thông thường.
2. HostPort giống nhau trên cùng node gây xung đột scheduler mà không cần tiêu thụ nhiều RAM. Never không chủ động đẩy Pod khác đi.
3. PreemptLowerPriority cho phép giải phóng slot. Pod không có controller sẽ không được tái tạo. Xem sự kiện trên Pod nạn nhân trước khi event hết hạn.

Làm đúng thứ tự, giữ waiting trong hàng đợi và không tự xóa low. Hai manifest đã có trong /tmp/exam. Pod pause chỉ chiếm slot scheduler, không chạy server.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n priority --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
