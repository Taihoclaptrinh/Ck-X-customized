# TLS • Trust, termination and rotation

Sau khi gia hạn, Secret đã đổi nhưng client có thể vẫn thấy chứng chỉ cũ. Phải xác minh cả tên miền và khóa thực trên đường truyền.

Đây là CA tự tạo cho riêng lab, không phải CA của control plane. Làm trong /tmp/exam, giữ ca.key ở đó. Trong probe có /tmp/ca.crt. Không dùng curl -k. Các serial trong đề là số thập phân.

## 1. Ký chứng chỉ server

Dùng ca.crt và ca.key có sẵn ký CSR cho shop.test, serial 101, RSA 2048, hạn 3 ngày, dùng server.ext. Tạo TLS Secret shop-tls. Lưu chứng chỉ ban đầu tại /tmp/exam/first.crt. Từ Pod probe gọi https://kubernetes.default.svc/version với CA được mount trong /var/run/secrets/kubernetes.io/serviceaccount/ca.crt. So sánh với CA lab và ghi tên DNS của API vào ConfigMap trust, key host. HTTP 403 vẫn có thể là một bắt tay TLS thành công.

CSR mang public key. CA ký chứng chỉ có SAN shop.test. Client dùng CA certificate để xác minh chuỗi tin cậy, không cần private key của CA.

~~~bash
cd /tmp/exam
umask 077
openssl req -new -newkey rsa:2048 -nodes -keyout shop.key -out shop.csr -subj /CN=shop.test
openssl x509 -req -in shop.csr -CA ca.crt -CAkey ca.key -set_serial 101 -days 3 -extfile server.ext -out shop.crt
kubectl -n transport create secret tls shop-tls --cert=shop.crt --key=shop.key --dry-run=client -o yaml | kubectl apply -f -
cp shop.crt first.crt
kubectl -n transport exec probe -- curl -sS --cacert /var/run/secrets/kubernetes.io/serviceaccount/ca.crt https://kubernetes.default.svc/version
kubectl -n transport create cm trust --from-literal=host=kubernetes.default.svc
~~~

Secret TLS và SAN phù hợp • CA xác minh đúng tên miền

## 2. Kết thúc TLS tại Ingress

Tạo Ingress shop dùng class traefik, entrypoint websecure và shop-tls cho shop.test. Route prefix / tới shop:80. Thử từ probe qua curl --cacert /tmp/ca.crt --connect-to shop.test:443:traefik.kube-system.svc:443 https://shop.test/.

Client gửi SNI shop.test tới Traefik. Ingress tham chiếu Secret TLS cùng namespace. TLS kết thúc tại proxy, hop đến Service shop vẫn là HTTP.

~~~bash
kubectl -n transport apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
  annotations:
    traefik.ingress.kubernetes.io/router.entrypoints: websecure
    traefik.ingress.kubernetes.io/router.tls: "true"
spec:
  ingressClassName: traefik
  tls:
  - hosts: [shop.test]
    secretName: shop-tls
  rules:
  - host: shop.test
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: shop
            port: {number: 80}
YAML
kubectl -n transport exec probe -- curl -fsS --max-time 6 --cacert /tmp/ca.crt --connect-to shop.test:443:traefik.kube-system.svc:443 https://shop.test/ | grep -i nginx
~~~

Đúng Secret và HTTP backend • TLS thực tế hợp lệ

## 3. Xoay khóa không đổi tên Secret

Tạo key mới, ký lại serial 102 cùng SAN và CA. Cập nhật shop-tls tại chỗ. So sánh public key mới với first.pub và đợi Traefik phục vụ khóa mới. Verify dùng pin SHA256 và kiểm tra CA.

Đổi cặp khóa và chứng chỉ trong cùng Secret. So sánh khóa công khai qua curl --pinnedpubkey để phát hiện proxy còn phục vụ khóa cũ.

~~~bash
cd /tmp/exam
umask 077
openssl req -new -newkey rsa:2048 -nodes -keyout shop.key -out shop.csr -subj /CN=shop.test
openssl x509 -req -in shop.csr -CA ca.crt -CAkey ca.key -set_serial 102 -days 3 -extfile server.ext -out shop.crt
kubectl -n transport create secret tls shop-tls --cert=shop.crt --key=shop.key --dry-run=client -o yaml | kubectl apply -f -
openssl x509 -in shop.crt -noout -serial
openssl x509 -in first.crt -pubkey -noout >first.pub
openssl x509 -in shop.crt -pubkey -noout | diff first.pub -
~~~

Đã cấp lại và đổi khóa • TLS ngoài thực tế khớp khóa trong Secret
