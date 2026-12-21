Một dịch vụ nội bộ cần chứng chỉ đổi theo tên DNS mới mà không phải tự sửa Secret.

1. CRD đăng ký schema với API server. Webhook kiểm tra yêu cầu, controller theo dõi tài nguyên.
2. Certificate tham chiếu Issuer cùng namespace. Controller tạo CertificateRequest rồi ghi Secret TLS.
3. Thay đổi SAN khiến controller cấp lại. So sánh revision và nội dung chứng chỉ với spec.

Làm tuần tự. Dùng kubectl describe certificate và events để phân biệt lỗi admission với reconcile. SelfSigned chỉ dùng trong lab. Không in tls.key. Nếu revision chưa tăng, xem CertificateRequest và điều kiện Ready.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n pki --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
