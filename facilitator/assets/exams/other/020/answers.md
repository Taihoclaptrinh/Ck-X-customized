# Network • DNS, EndpointSlice and isolation

Frontend không kết nối được API. Sau khi phục hồi, cần giới hạn cả hai chiều mà vẫn cho phép DNS.

Làm tuần tự. Đã có front và guest trong clients, impostor trong services. front và impostor có role=frontend. Dùng kubectl -n clients exec front -- curl -v --max-time 4 http://api.services.svc.cluster.local:5678. Đợi vài giây để CNI áp dụng policy.

## 1. DNS đúng nhưng gọi thất bại

So sánh Service api, Pod labels và EndpointSlice trong services. Sửa selector của Service để chọn app=api, giữ cổng 5678. Từ clients/front kiểm tra response api qua FQDN.

~~~bash
kubectl -n services patch service api -p '{"spec":{"selector":{"app":"api"}}}'
kubectl -n services get endpointslice -l kubernetes.io/service-name=api
~~~

Có endpoint Ready • Front gọi API bằng tên DNS

## 2. Chặn nhầm namespace

Tạo NetworkPolicy protect ở services, chọn app=api. Chỉ cho role=frontend từ clients vào TCP 5678. Guest đúng namespace nhưng sai role, impostor đúng role nhưng sai namespace đều phải bị chặn.

~~~bash
kubectl -n services apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: protect}
spec:
  podSelector: {matchLabels: {app: api}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: clients}}
      podSelector: {matchLabels: {role: frontend}}
    ports: [{protocol: TCP, port: 5678}]
YAML
~~~

Front được phép và policy chọn api • Chặn cả hai đối chứng

## 3. Giữ DNS khi khóa egress

Tạo outbound tại clients cho role=frontend. Chỉ cho TCP 5678 đến app=api trong services và DNS UDP/TCP 53 tới k8s-app=kube-dns ở kube-system. front không được gọi other. guest vẫn phải gọi được other để loại trừ lỗi backend.

~~~bash
kubectl -n clients apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: outbound}
spec:
  podSelector: {matchLabels: {role: frontend}}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
      podSelector: {matchLabels: {k8s-app: kube-dns}}
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: services}}
      podSelector: {matchLabels: {app: api}}
    ports: [{protocol: TCP, port: 5678}]
YAML
~~~

Có cả hai giao thức DNS và vẫn gọi được API • Chỉ front bị chặn tới other
