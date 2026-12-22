# On-prem 07 • Network • Điều tra 503 qua Ingress

Khôi phục đường từ DNS tới Pod qua Traefik, EndpointSlice và NetworkPolicy. Chứng minh client ngoài phạm vi bị chặn.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Dùng Traefik và network policy controller mặc định của k3s. Đợi kube-system/traefik Ready.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n edge "$@"; }
```

## Q1. Service có DNS nhưng không có backend

Từ visitor chạy nslookup api.edge.svc.cluster.local. Đối chiếu selector, label, port Service, targetPort và socket nginx. Sửa Service api giữ 8080, chuyển đúng cổng số trên Pod. Giữ nguyên policy isolate. Chưa cần HTTP thành công.

```bash
k exec visitor -- nslookup api.edge.svc.cluster.local
k get pod --show-labels
k get svc api -o yaml
k exec deploy/api -- netstat -lnt
k patch svc api --type=json -p='[{"op":"replace","path":"/spec/selector/app","value":"api"},{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
k get endpointslice -l kubernetes.io/service-name=api -o yaml
```

**CoreDNS → ClusterIP | selector → EndpointSlice → TCP 80**

DNS vẫn trả ClusterIP khi selector sai. EndpointSlice phản ánh backend cho controller và dataplane, gói tin không đi qua API object này.

**Nếu chỉ sửa selector, rất có thể bạn thấy địa chỉ Ready nhưng HTTP vẫn lỗi. Vì sao?**

EndpointSlice có thể chứa đúng IP và sai port. Readiness của Pod không tự kiểm tra targetPort khai báo trên Service. Ngoài ra policy isolate vẫn chưa mở đường cho Traefik.

## Q2. Đưa route về đúng controller

Kiểm tra IngressClass, Deployment và Service LoadBalancer của Traefik trong kube-system. Sửa Ingress orders dùng class traefik, giữ host và path / Prefix, trỏ đúng port của Service api. Ghi `controller` từ spec.controller của class và `type` của Service traefik vào `q2.txt`.

```bash
kubectl get ingressclass
kubectl -n kube-system get deploy,svc -l app.kubernetes.io/name=traefik
k patch ingress orders --type=json -p='[{"op":"replace","path":"/spec/ingressClassName","value":"traefik"},{"op":"replace","path":"/spec/rules/0/http/paths/0/backend/service/port/number","value":8080}]'
echo "controller=$(kubectl get ingressclass traefik -o jsonpath='{.spec.controller}')" > q2.txt
echo "type=$(kubectl -n kube-system get svc traefik -o jsonpath='{.spec.type}')" >> q2.txt
```

**IngressClass → Traefik → Service port → endpoint port**

Ingress chỉ mô tả luật. Controller phải theo dõi class phù hợp. Traefik có thể gọi thẳng endpoint lấy từ Service. Bước tiếp theo kiểm tra nguồn kết nối mà policy nhìn thấy.

**Request đến đúng IP Traefik nhưng không có Host của bài thì sao?**

Traefik xét điều kiện Host. Nếu không có route khác phù hợp, thường nhận 404 từ controller và chưa có request đến nginx. Đây là điểm khác với route khớp nhưng upstream lỗi.

## Q3. Mở đúng một đường HTTP

Giữ isolate và thêm một policy `from-edge` cho app=api. Chỉ cho Pod có app.kubernetes.io/name=traefik trong kube-system vào TCP 80. Từ visitor gọi http://traefik.kube-system.svc.cluster.local với Host orders.lab.test phải thấy Welcome to nginx, gọi trực tiếp api:8080 phải timeout.

```bash
kubectl -n kube-system get pods --show-labels
k apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: from-edge}
spec:
  podSelector: {matchLabels: {app: api}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
      podSelector: {matchLabels: {app.kubernetes.io/name: traefik}}
    ports:
    - {port: 80, protocol: TCP}
EOF
k exec visitor -- wget -T 5 -O- --header='Host: orders.lab.test' http://traefik.kube-system.svc.cluster.local
k exec visitor -- wget -T 3 -O- http://api:8080
```

**visitor → Traefik → NetworkPolicy → Pod**

Hai selector trong cùng peer là AND. Tách thành hai mục sẽ mở rộng nguồn. K3s mặc định dùng controller dựa trên kube-router để áp policy, Flannel lo mạng Pod. Request này kiểm tra phần trong cluster, chưa đo VIP bên ngoài.

**Nếu chỉ xét namespaceSelector, điều gì thay đổi?**

Mọi Pod trong kube-system đều có thể vào backend qua port cho phép. Kiểm tra dương tính từ Traefik sẽ vẫn pass. Kiểm tra phạm vi của rule giúp phát hiện quyền mở rộng quá mức.
