# DNS • CoreDNS and StatefulSet identity

Một client không phân giải được tên nội bộ. Cluster cần danh tính DNS riêng cho từng shard khi thay Pod.

Dùng nslookup với tên đầy đủ. Không cần sửa Corefile toàn cluster. Nếu probe cũng lỗi, xem kubectl -n kube-system get svc,endpointslice và logs deploy/coredns.

## 1. Khoanh vùng lỗi resolver

So sánh probe và broken. Sửa /tmp/exam/dns.yaml để Pod broken dùng ClusterFirst, bỏ DNS tùy chỉnh rồi tạo lại. Kiểm tra kubernetes.default.svc.cluster.local.

So sánh resolv.conf của probe và broken. Nếu kube-dns có endpoint và probe tra được tên, hãy kiểm tra cấu hình resolver của client lỗi trước khi sửa CoreDNS.

~~~bash
sed -i '/dnsConfig:/d;s/dnsPolicy: None/dnsPolicy: ClusterFirst/' /tmp/exam/dns.yaml
kubectl -n discovery delete pod broken
kubectl -n discovery apply -f /tmp/exam/dns.yaml
~~~

Dùng DNS cụm • Tra cứu thành công

## 2. Tạo bản ghi theo ordinal

Tạo Service peers headless, selector app=shard, TCP 80 với tên port http. Từ probe tra shard-0 và shard-1 dưới peers.discovery.svc.cluster.local.

Headless Service trả địa chỉ Pod. serviceName của StatefulSet cùng tên Service tạo miền con cho ordinal. Xem cả EndpointSlice lẫn DNS.

~~~bash
kubectl -n discovery apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata: {name: peers}
spec:
  clusterIP: None
  selector: {app: shard}
  ports: [{name: http, port: 80}]
YAML
~~~

Service không có VIP • DNS cả hai shard khớp Pod IP

## 3. Thay Pod nhưng giữ địa chỉ logic

Xóa riêng shard-0, giữ StatefulSet. So sánh UID mới với /tmp/exam/uid. Gọi HTTP tới shard-0.peers.discovery.svc.cluster.local từ probe sau khi Ready.

StatefulSet tạo lại Pod với tên ordinal cũ nhưng UID mới. IP có thể được tái sử dụng. Chờ DNS cache hết hạn nếu nhận NXDOMAIN tạm thời.

~~~bash
kubectl -n discovery delete pod shard-0
kubectl -n discovery rollout status sts/shard
kubectl -n discovery exec probe -- wget -qO- http://shard-0.peers.discovery.svc.cluster.local
~~~

Đúng controller, UID mới • FQDN vẫn phục vụ HTTP
