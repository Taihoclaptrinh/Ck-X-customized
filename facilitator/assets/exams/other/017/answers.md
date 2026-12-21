# Istio • Workload identity and mTLS

Billing chỉ được nhận GET /pay từ checkout. Cùng namespace và có TLS vẫn chưa đủ quyền.

Làm theo thứ tự. Giữ plain ngoài mesh và giữ nguyên các ServiceAccount. Dùng kubectl -n mesh exec deploy/checkout -c checkout -- curl -i http://billing:5678/pay. Khi troubleshoot, xác định kết nối TLS có thành công trước khi xem quyền HTTP.

## 1. Đưa workload vào mesh

Bật injection trên namespace mesh. Recreate Pod của billing, checkout và audit bằng rollout restart. Xác nhận proxy Ready và checkout gọi được billing. Giữ plain không có proxy.

~~~bash
kubectl label namespace mesh istio-injection=enabled --overwrite
kubectl -n mesh rollout restart deployment billing checkout audit
kubectl -n mesh get pods -w
~~~

Mỗi Deployment có proxy Ready • Checkout gọi được API

## 2. Bắt buộc mTLS

Tạo PeerAuthentication billing chỉ chọn app=billing và đặt STRICT. Checkout phải nhận 200. Dùng Pod plain gọi cùng URL và quan sát kết nối HTTP bị đóng.

~~~bash
kubectl -n mesh apply -f - <<'YAML'
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata: {name: billing}
spec:
  selector:
    matchLabels: {app: billing}
  mtls: {mode: STRICT}
YAML
kubectl -n mesh exec plain -- curl -v http://billing:5678/pay
~~~

STRICT áp dụng cho billing • Client mesh thành công, HTTP thường bị ngắt

## 3. Giới hạn theo danh tính

Tạo AuthorizationPolicy billing cho app=billing. Chỉ principal cluster.local/ns/mesh/sa/checkout được GET /pay. Audit gọi cùng URL, checkout POST /pay hoặc GET /admin đều phải nhận 403.

~~~bash
kubectl -n mesh apply -f - <<'YAML'
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata: {name: billing}
spec:
  selector:
    matchLabels: {app: billing}
  action: ALLOW
  rules:
  - from:
    - source:
        principals: ["cluster.local/ns/mesh/sa/checkout"]
    to:
    - operation:
        methods: ["GET"]
        paths: ["/pay"]
YAML
kubectl -n mesh exec deploy/audit -c audit -- curl -i http://billing:5678/pay
~~~

Đúng danh tính được phép • Chặn sai danh tính, method và path
