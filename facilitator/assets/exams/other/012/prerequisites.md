Đội platform chia sẻ một Gateway cho nhiều nhóm. Shop cần mở /orders cho khách và chỉ cho QA xem phiên bản thử qua header.

1. GatewayClass chọn Traefik. Listener web nhận HTTP ở cổng nội bộ 8000, Service traefik nhận cổng 80.
2. Gateway cho phép namespace gắn route qua allowedRoutes. HTTPRoute chọn listener bằng parentRefs. Xem Accepted trên đúng parent.
3. Backend khác namespace cần ReferenceGrant do đội backend cấp. ResolvedRefs cho biết tham chiếu hợp lệ. Sau đó thử host, path và header.

Làm theo thứ tự. Đã có HTTPRoute shop trong shop. Dùng kubectl -n shop exec probe -- curl -i -H "Host: shop.test" http://traefik.kube-system.svc/orders. Đợi controller cập nhật status. Header dùng để thử routing, không xác thực danh tính.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n shop --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
