# Packets • NodePort, NAT and traffic policies

Một web server muốn giữ IP nguồn của khách ngoài cluster. Đồng thời client nội bộ chỉ được gọi endpoint cùng node.

Xem /tmp/exam/path.txt theo thứ tự node, NodeIP, NodePort, PodIP. nat.txt và conntrack.txt ghi lúc setup, trước khi đổi policy. Dùng hai Pod ở hai node để so sánh đường đi. Không sửa iptables.

## 1. Lần theo NodePort

Đọc service.json và nat.txt. Tạo ConfigMap trace với nodeport là cổng ngoài, endpoint là IP:port sau DNAT trong chain KUBE-SEP và chain là tên KUBE-SVC liên quan. Đối chiếu với kubectl get endpointslice.

Client trên host Docker của k3d gọi NodeIP:NodePort. Kube-proxy lập trình iptables, chain Service chọn endpoint rồi DNAT đổi đích thành PodIP:80.

~~~bash
read -r node addr port ip </tmp/exam/path.txt
chain=$(grep -o 'KUBE-SVC-[A-Z0-9]*' /tmp/exam/nat.txt | head -1)
kubectl -n packets create cm trace --from-literal=nodeport="$port" --from-literal=endpoint="$ip:80" --from-literal=chain="$chain"
~~~

Đúng cổng và upstream • Chain tồn tại trong bảng NAT

## 2. Giữ IP phía ngoài

Đổi externalTrafficPolicy của edge sang Local. Giữ type NodePort và selector. Sau khi kube-proxy cập nhật, Verify gọi lại từ host k3d tới node đang có endpoint.

Với externalTrafficPolicy Local, chỉ node có endpoint local phục vụ NodePort và tránh bước SNAT của kube-proxy trong đường đi này. Kiểm tra health của node trước khi cân bằng tải.

~~~bash
kubectl -n packets patch svc edge --type=merge -p '{"spec":{"externalTrafficPolicy":"Local"}}'
~~~

NodePort Local • Client ngoài node nhận web

## 3. Có endpoint ở từng node

Bật internalTrafficPolicy Local cho edge. Tạo DaemonSet regional, image nginx:1.27-alpine, matchLabels và template label app=edge để Service có ít nhất một endpoint Ready trên mỗi node. Giữ Deployment cũ.

internalTrafficPolicy Local áp dụng cho ClusterIP. Nếu không có endpoint local, client trên node đó không dùng được Service dù Pod khác vẫn khỏe.

~~~bash
kubectl -n packets patch svc edge --type=merge -p '{"spec":{"internalTrafficPolicy":"Local"}}'
kubectl -n packets apply -f - <<'YAML'
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: regional}
spec:
  selector: {matchLabels: {app: edge}}
  template:
    metadata: {labels: {app: edge}}
    spec:
      containers: [{name: nginx, image: nginx:1.27-alpine}]
YAML
~~~

Local và DaemonSet Ready • Đủ endpoint local
