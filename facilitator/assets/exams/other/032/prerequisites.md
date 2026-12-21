Sau khi gia hạn, Secret đã đổi nhưng client có thể vẫn thấy chứng chỉ cũ. Phải xác minh cả tên miền và khóa thực trên đường truyền.

1. CSR mang public key. CA ký chứng chỉ có SAN shop.test. Client dùng CA certificate để xác minh chuỗi tin cậy, không cần private key của CA.
2. Client gửi SNI shop.test tới Traefik. Ingress tham chiếu Secret TLS cùng namespace. TLS kết thúc tại proxy, hop đến Service shop vẫn là HTTP.
3. Đổi cặp khóa và chứng chỉ trong cùng Secret. So sánh khóa công khai qua curl --pinnedpubkey để phát hiện proxy còn phục vụ khóa cũ.

Đây là CA tự tạo cho riêng lab, không phải CA của control plane. Làm trong /tmp/exam, giữ ca.key ở đó. Trong probe có /tmp/ca.crt. Không dùng curl -k. Các serial trong đề là số thập phân.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n transport --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
