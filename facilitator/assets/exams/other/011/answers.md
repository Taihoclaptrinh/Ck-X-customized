# Operator & CRD • Certificate lifecycle

Một dịch vụ nội bộ cần chứng chỉ đổi theo tên DNS mới mà không phải tự sửa Secret.

Làm tuần tự. Dùng kubectl describe certificate và events để phân biệt lỗi admission với reconcile. SelfSigned chỉ dùng trong lab. Không in tls.key. Nếu revision chưa tăng, xem CertificateRequest và điều kiện Ready.

## 1. Khám phá API mới

Đọc kubectl explain issuer.spec và kiểm tra CRD. Tạo Issuer sandbox kiểu selfSigned trong pki. Giải thích vì sao Issuer Ready vẫn chưa sửa được Certificate api.

~~~bash
kubectl -n pki apply -f - <<'YAML'
apiVersion: cert-manager.io/v1
kind: Issuer
metadata: {name: sandbox}
spec:
  selfSigned: {}
YAML
kubectl -n pki describe certificate api
~~~

Issuer đúng loại • Issuer Ready

## 2. Sửa vòng reconcile

Sửa issuerRef của Certificate api dùng Issuer sandbox, giữ DNS api.pki.svc, Secret api-tls, duration 72h và renewBefore 24h. Đợi Ready và kiểm tra SAN bằng openssl trước khi sang bước kế.

~~~bash
kubectl -n pki apply -f - <<'YAML'
apiVersion: cert-manager.io/v1
kind: Certificate
metadata: {name: api}
spec:
  secretName: api-tls
  issuerRef: {name: sandbox, kind: Issuer}
  dnsNames: [api.pki.svc]
  privateKey: {rotationPolicy: Always}
  duration: 72h
  renewBefore: 24h
YAML
kubectl -n pki wait certificate/api --for=condition=Ready --timeout=90s
kubectl -n pki get secret api-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -ext subjectAltName
~~~

Certificate đúng cấu hình • Ready và Secret TLS có đủ key

## 3. Tái cấp khi đổi SAN

Ghi lại revision. Thêm api.pki.svc.cluster.local vào dnsNames, giữ DNS cũ và rotationPolicy Always. Quan sát revision tăng và kiểm tra cả hai SAN trên chứng chỉ thật. Không xóa Secret.

~~~bash
kubectl -n pki apply -f - <<'YAML'
apiVersion: cert-manager.io/v1
kind: Certificate
metadata: {name: api}
spec:
  secretName: api-tls
  issuerRef: {name: sandbox, kind: Issuer}
  dnsNames: [api.pki.svc, api.pki.svc.cluster.local]
  privateKey: {rotationPolicy: Always}
  duration: 72h
  renewBefore: 24h
YAML
kubectl -n pki get certificaterequests -w
~~~

Đã tái cấp và có lịch gia hạn • Secret có cả hai DNS SAN
