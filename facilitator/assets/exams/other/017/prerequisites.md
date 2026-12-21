Billing chỉ được nhận GET /pay từ checkout. Cùng namespace và có TLS vẫn chưa đủ quyền.

1. Istiod cấp danh tính dựa trên ServiceAccount. Injector thêm Envoy khi tạo Pod mới.
2. PeerAuthentication kiểm soát kết nối vào billing. Client trong mesh tự dùng mTLS, Pod plain ở ngoài mesh chỉ gửi HTTP thường.
3. AuthorizationPolicy đối chiếu principal, method và path. Quan sát khác biệt giữa lỗi kết nối và HTTP 403.

Làm theo thứ tự. Giữ plain ngoài mesh và giữ nguyên các ServiceAccount. Dùng kubectl -n mesh exec deploy/checkout -c checkout -- curl -i http://billing:5678/pay. Khi troubleshoot, xác định kết nối TLS có thành công trước khi xem quyền HTTP.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n mesh --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
