Checkout ghi JSON vào file. Đội trực cần gom đúng lỗi từ nhiều Pod mà không sửa ứng dụng.

1. Writer ghi hai mức log vào emptyDir. Fluentd dùng pos_file để theo dõi vị trí đọc.
2. Parser tách trường level. Tag chọn filter rồi chọn output đầu tiên khớp.
3. Forward gửi từng batch đến Service sink. Khi đích lỗi, buffer giữ dữ liệu chờ thử lại.

Ba Deployment độc lập. Sửa bản sao /tmp/exam/{read,filter,ship}.conf, tạo lại ConfigMap cùng tên Deployment với key fluent.conf rồi rollout restart. File buffer trong /tmp chỉ giúp khi mất kết nối, không bảo đảm qua lần thay Pod.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n orders --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
