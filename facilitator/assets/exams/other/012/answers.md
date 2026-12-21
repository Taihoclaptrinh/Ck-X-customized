# Gateway API • Shared edge and canary

Đội platform chia sẻ một Gateway cho nhiều nhóm. Shop cần mở /orders cho khách và chỉ cho QA xem phiên bản thử qua header.

Làm theo thứ tự. Đã có HTTPRoute shop trong shop. Dùng kubectl -n shop exec probe -- curl -i -H "Host: shop.test" http://traefik.kube-system.svc/orders. Đợi controller cập nhật status. Header dùng để thử routing, không xác thực danh tính.

## 1. 01 · Phân quyền listener

Tạo Gateway edge ở platform, class traefik, listener web HTTP 8000. Chỉ cho namespace có label edge-access=granted gắn route. Không mở cho All. Kiểm tra HTTPRoute shop đã Accepted dù chưa gọi được backend.

Đọc status.parents của HTTPRoute trong shop. Nếu Accepted=False, đối chiếu sectionName, namespace của parentRef và label trên namespace shop.

~~~bash
kubectl -n platform apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: edge}
spec:
  gatewayClassName: traefik
  listeners:
  - name: web
    protocol: HTTP
    port: 8000
    allowedRoutes:
      namespaces:
        from: Selector
        selector:
          matchLabels: {edge-access: granted}
YAML
kubectl -n shop describe httproute shop
~~~

Listener web giới hạn theo label • Traefik chấp nhận route trên edge

## 2. 02 · Gỡ lỗi liên namespace

Đọc lý do ResolvedRefs=False. Tạo ReferenceGrant allow-stable trong backend chỉ cho HTTPRoute từ shop dùng Service stable. Giữ nguyên phạm vi host và path. GET shop.test/orders phải trả stable.

ReferenceGrant nằm ở nơi chứa Service. Nếu ResolvedRefs=True mà HTTP trả 503, kiểm tra EndpointSlice trong backend và readiness của stable.

~~~bash
kubectl -n backend apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1beta1
kind: ReferenceGrant
metadata: {name: allow-stable}
spec:
  from:
  - {group: gateway.networking.k8s.io, kind: HTTPRoute, namespace: shop}
  to:
  - {group: "", kind: Service, name: stable}
YAML
kubectl -n shop describe httproute shop
~~~

Grant đúng nguồn và đích duy nhất • Route resolve được và HTTP trả stable

## 3. 03 · Canary theo header

Sửa HTTPRoute shop. Chỉ khi host shop.test, prefix /orders và X-Preview bằng beta mới chuyển sang Service preview:5678 trong shop. Không có header hoặc giá trị khác phải trả stable. /admin và host khác phải trả 404.

Với cùng path, rule có điều kiện header cụ thể hơn sẽ thắng. Thử beta, off và không gửi header để phát hiện trường hợp default route bị ghi đè.

~~~bash
kubectl -n shop apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: shop}
spec:
  parentRefs: [{name: edge, namespace: platform, sectionName: web}]
  hostnames: [shop.test]
  rules:
  - matches:
    - path: {type: PathPrefix, value: /orders}
      headers: [{name: X-Preview, value: beta, type: Exact}]
    backendRefs: [{name: preview, port: 5678}]
  - matches:
    - path: {type: PathPrefix, value: /orders}
    backendRefs: [{name: stable, namespace: backend, port: 5678}]
YAML
kubectl -n shop exec probe -- curl -fsS --max-time 5 -H 'Host: shop.test' -H 'X-Preview: beta' http://traefik.kube-system.svc/orders | grep -Fx preview
~~~

Phân biệt beta và giá trị khác • Giữ route mặc định và từ chối ngoài phạm vi
