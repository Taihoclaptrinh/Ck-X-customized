# Ôn mạng qua 12 bài thực hành Linux và Kubernetes

**Tình huống xuyên suốt** · Bạn trực ca. Một đồng nghiệp báo “Pod vẫn xanh, DNS vẫn ra IP, sao gọi API lại lỗi?”. Cuối bộ bài, bạn sẽ chỉ được kết nối nào hỏng, mất ở đâu và cần phép thử nào để phân biệt hai nguyên nhân gần giống nhau.

| Buổi | Bài | Kết quả cần tự làm được |
|---|---|---|
| [1 · Gói tin rời máy thế nào?](#buoi-1) | 01–03 · 30 phút | Tính subnet, chọn next hop, tìm MAC đích, đọc socket Linux |
| [2 · Kết nối hỏng ở đâu?](#buoi-2) | 04–06 · 35 phút | Đọc TCP, lần đường về qua NAT, tính MTU và đối chiếu với On-prem 06 |
| [3 · Từ Pod tới Service](#buoi-3) | 07–09 · 40 phút | Tự dựng hai Pod, kiểm tra loopback, DNS, EndpointSlice rồi sửa một Service |
| [4 · Từ client tới backend](#buoi-4) | 10–12 · 40 phút | Thử policy, tách mạng Pod và node, điều tra HTTP qua Ingress trong On-prem 07 |

Đây là bản thực hành tự học. Các đáp án nằm trong mục gập của từng bài. Bài 01–06 dùng dữ liệu cho sẵn và một thí nghiệm trên Linux/WSL. Bài 07–10 dùng chung một namespace tạm trên cluster thực hành. Bài 11 dùng hồ sơ mẫu. Bài 12 nối sang [CK-X](http://localhost:30080/) → **Start Practice → Other → On-prem 07** có chấm điểm. Không cần mở hai lab CK-X cùng lúc.

**Cách ghi chép** · Trước mỗi phép thử, viết một dòng theo mẫu này. Mỗi lần chỉ thay một yếu tố.

| Đang đứng ở đâu? | Gọi tới đâu? | Dự đoán | Thực tế | Điều đã chứng minh | Còn nghi ngờ gì? |
|---|---|---|---|---|---|
| Pod client | IP backend, TCP 80 | Có HTTP | 200 | Client tới được socket HTTP đó | Service có trỏ đúng cổng không? |

<a id="buoi-1"></a>

## Buổi 1 · Gói tin rời máy thế nào?

### 01 · Hai IP cùng bắt đầu bằng 10.20.30 có cùng subnet?

**Đề** · Máy A có IPv4 `10.20.30.78/26`, gateway `10.20.30.65`. Không có route đặc biệt. B ở `10.20.30.120`, C ở `10.20.30.130`. Dùng giấy tính trước khi mở đáp án.

1. Viết subnet mask, địa chỉ mạng, broadcast, dải host và số host dùng được của mạng A.
2. A gửi trực tiếp tới máy nào? Để đến máy còn lại, A phải biết MAC của ai?
3. Nếu A bị cấu hình nhầm thành `/24` còn C nằm ở VLAN khác, A sẽ thử làm gì? Giả sử không có proxy ARP.

<details>
<summary>Đối chiếu phép tính và giải thích sự cố</summary>

IPv4 có 32 bit. Với /26, còn 6 bit cho phần host, nên mỗi khối có 2⁶ = 64 địa chỉ. Mask là 255.255.255.192. Các khối trong octet cuối bắt đầu ở 0, 64, 128 và 192.

- 78 thuộc khối 64–127. Network là `10.20.30.64`, broadcast là `10.20.30.127`, host từ .65 tới .126, tổng 62 địa chỉ host cho subnet thông thường này.
- .120 cùng mạng nên A tìm MAC của B. .130 thuộc khối kế tiếp nên A tìm MAC của gateway .65. IP đích vẫn là .130.
- Với /24, A tưởng .130 ở cùng đường link và gửi ARP trực tiếp cho .130. Broadcast ARP không qua router. Gateway có thể hoàn toàn khỏe mà A vẫn không tới được C.

**Thử biến thể** · Đổi A thành .126/27. Bây giờ khối là .96–.127. B vẫn cùng mạng nhưng gateway .65 nằm ngoài prefix kết nối trực tiếp. Kiểm tra lại cả địa chỉ lẫn gateway khi đổi mask.

</details>

Đọc thêm về [CIDR và độ dài prefix trong RFC 4632](https://www.rfc-editor.org/rfc/rfc4632.html) và [ARP trong RFC 826](https://www.rfc-editor.org/rfc/rfc826.html).

### 02 · Switch nhìn MAC, router chọn đường nào?

**Đề** · A có hai NIC ghép thành bond. VLAN 217 chạy trên bond. Giả sử bảng main được chọn và không có NAT. Đọc ảnh chụp sau.

```text
eno1 + eno2 → bond0 → ops@bond0 (VLAN 217) → 10.20.30.78/26

10.20.30.64/26 dev ops scope link src 10.20.30.78
10.42.0.0/16   via 10.20.30.66 dev ops metric 10
10.42.7.0/24   via 10.20.30.67 dev ops metric 200
default        via 10.20.30.65 dev ops

10.20.30.65 dev ops lladdr 02:00:00:00:00:65 REACHABLE
10.20.30.66 dev ops lladdr 02:00:00:00:00:66 REACHABLE
10.20.30.67 dev ops lladdr 02:00:00:00:00:67 STALE
```

Với ba đích `10.42.7.9`, `10.42.8.9`, `192.0.2.10`, ghi route trúng, IP next hop và MAC đích của frame đầu tiên. Route có metric 10 có luôn thắng không?

**Trên Linux/WSL** · Xem quyết định thật của kernel trong môi trường đang đứng. Các IP minh họa sẽ cho kết quả khác hồ sơ trên. `ip route get` chỉ tra đường đi.

```bash
ip -br link
ip -br -4 addr
ip -4 rule
ip -4 route show
ip -4 route get 10.42.7.9
ip -4 neigh show
```

<details>
<summary>Đối chiếu và đọc các trường via, dev, src</summary>

| Đích IP | Prefix thắng | Next hop | MAC đích |
|---|---|---|---|
| 10.42.7.9 | /24 | .67 | 02:00:00:00:00:67 |
| 10.42.8.9 | /16 | .66 | 02:00:00:00:00:66 |
| 192.0.2.10 | /0 | .65 | 02:00:00:00:00:65 |

Trong bảng này, prefix dài nhất thắng trước khi so metric giữa các route cùng prefix. `via` chỉ next hop, `dev` là interface đi ra, `src` là IP nguồn được chọn. `STALE` nghĩa là còn ánh xạ nhưng cần xác nhận lại tính khả dụng. Nếu thấy `INCOMPLETE` kéo dài rồi `FAILED`, xem VLAN, link và phản hồi ARP.

Bond ghép đường vật lý. VLAN phân chia miền broadcast lớp 2. Switch học MAC nguồn theo VLAN và chuyển frame theo MAC đích. Khi router chuyển tiếp qua một đường Ethernet khác, nó tạo header lớp 2 mới và giảm TTL IPv4. Nếu không có NAT, hai IP nguồn và đích vẫn giữ nguyên.

</details>

Tra cứu [ip-route(8)](https://man7.org/linux/man-pages/man8/ip-route.8.html), [ip-neighbour(8)](https://man7.org/linux/man-pages/man8/ip-neighbour.8.html) và [quy tắc chọn route trong RFC 1812](https://www.rfc-editor.org/rfc/rfc1812.html#section-5.2.4.3).

### 03 · Có process đang chạy, tại sao vẫn Connection refused?

**Thí nghiệm Linux/WSL** · Cần Python 3, curl và iproute2. Dùng hai terminal trong cùng môi trường Linux. Terminal A mở HTTP chỉ trên loopback, phục vụ một thư mục tạm trống. Nếu cổng bận, đổi 18080 ở cả hai cửa sổ.

```bash
(
  empty_dir=$(mktemp -d) || exit 1
  trap 'rmdir "$empty_dir"' EXIT
  python3 -m http.server 18080 --bind 127.0.0.1 --directory "$empty_dir"
)
```

Terminal B chạy lần lượt. Đoán trước kết quả hai lệnh curl. Nếu máy không có IPv4 scope global, bỏ qua lần gọi thứ hai.

```bash
ss -lnt 'sport = :18080'
ip -br -4 addr
my_ip=$(ip -o -4 addr show scope global | awk 'NR==1 {split($4,a,"/"); print a[1]}')
curl --noproxy '*' -sv --max-time 3 http://127.0.0.1:18080/ -o /dev/null
if [ -n "$my_ip" ]; then
  ip route get "$my_ip"
  curl --noproxy '*' -sv --max-time 3 "http://$my_ip:18080/" -o /dev/null
fi
```

Dừng server bằng **Ctrl+C** ở A. Chạy lại `ss` và lệnh curl đầu ở B. Dòng nào trong output đã thay đổi?

<details>
<summary>Giải thích bind, LISTEN và đường local</summary>

Khi server chạy, `ss` hiện `127.0.0.1:18080` ở trạng thái LISTEN. Lần gọi đầu nhận HTTP 200. Lần gọi tới IP interface thường bị từ chối vì socket chỉ nhận IP đích 127.0.0.1. Sau khi dừng server, cả listener và HTTP 200 đều biến mất.

Linux có thể trả route `local ... dev lo` cho chính IP interface của máy. Gói đi qua đường local vẫn giữ IP đích bạn đã gọi. Đây là lý do cùng một máy, cùng cổng nhưng hai kết quả khác nhau. Bind `0.0.0.0` sẽ nhận trên mọi địa chỉ IPv4 local trong namespace đó, tùy các luật lọc. Bài này chỉ mở loopback.

</details>

Tra cứu [Linux ip(7)](https://man7.org/linux/man-pages/man7/ip.7.html), [ss(8)](https://man7.org/linux/man-pages/man8/ss.8.html) và [Python http.server](https://docs.python.org/3/library/http.server.html#command-line-interface).

<a id="buoi-2"></a>

## Buổi 2 · Kết nối hỏng ở đâu?

### 04 · Đọc TCP, UDP và HTTP từ một đoạn trace

**Đề** · Bốn phiên độc lập được ghi tại client. `S` là SYN, `S.` là SYN-ACK, `.` là ACK, `R.` là RST-ACK. Tìm bước cuối thành công và nêu phép đo tiếp theo cho mỗi phiên.

```text
A  client:51001 → api:80   [S]
   api:80 → client:51001   [R.]

B  client:51002 → api:80   [S]  t=0
   client:51002 → api:80   [S]  t=1
   client:51002 → api:80   [S]  t=3

C  client:51003 → proxy:80 [S]
   proxy:80 → client:51003 [S.]
   client:51003 → proxy:80 [.]
   GET /orders HTTP/1.1
   HTTP/1.1 503 Service Unavailable

D  client:51004 → dns:53   UDP query A api.lab.test
   dns:53 → client:51004   UDP response TC=1
   client:51005 → dns:53   TCP [S]  (không thấy phản hồi)
```

<details>
<summary>Đối chiếu từng phiên</summary>

- **A** · Có phản hồi từ chối chủ động. Kiểm tra listener đúng địa chỉ, đúng namespace và rule REJECT. RST có thể do thiết bị trung gian gửi.
- **B** · Client chưa nhận SYN-ACK hay RST. Đối chiếu bằng chứng tại đích cùng thời điểm. Nếu đích không thấy SYN, xem đường đi và lọc chiều vào. Nếu đích gửi SYN-ACK, lần theo đường về và lọc chiều về. Chỉ nhìn timeout chưa xác định được firewall nào chặn.
- **C** · Bắt tay ba bước hoàn tất và một thành phần HTTP đã trả lời. Đối chiếu log proxy và backend bằng cùng request ID. Mã 503 riêng lẻ chưa cho biết nơi sinh lỗi.
- **D** · UDP không có bắt tay TCP. Cờ TC báo câu trả lời bị cắt. Client này đã thử lại bằng TCP. Kiểm tra cả TCP 53 tới resolver khi truy vấn nhỏ chạy được nhưng truy vấn lớn lỗi.

</details>

Nguồn gồm [TCP · RFC 9293](https://www.rfc-editor.org/rfc/rfc9293.html#section-3.5), [DNS qua TCP · RFC 7766](https://www.rfc-editor.org/rfc/rfc7766.html) và [HTTP 503 · RFC 9110](https://www.rfc-editor.org/rfc/rfc9110.html#section-15.6.4).

### 05 · Theo một kết nối qua NAT và conntrack

**Đề** · Giả sử kube-proxy ở chế độ iptables thực hiện DNAT cho Service trong cụm, giữ nguyên IP nguồn trong ví dụ này. Một kết nối khác từ Pod ra ngoài được gateway SNAT và đổi cổng. Điền hai dòng có dấu hỏi.

```text
A1  client gửi       TCP 10.42.1.8:51000 → 10.43.0.9:8080
A2  backend nhận     TCP 10.42.1.8:51000 → 10.42.2.7:80
A3  backend trả      TCP 10.42.2.7:80    → 10.42.1.8:51000
A4  client nhận      TCP ?

B1  Pod gửi          TCP 10.42.1.8:52000 → 192.0.2.20:443
B2  sau gateway      TCP 198.51.100.9:61001 → 192.0.2.20:443
B3  server trả       TCP 192.0.2.20:443 → 198.51.100.9:61001
B4  Pod nhận         TCP ?
```

Tại sao mở ACL tới cổng 8080 ở trước Service có thể chưa đủ? Nếu gói trả lời đi qua gateway khác không chia sẻ trạng thái NAT, thông tin nào bị thiếu?

<details>
<summary>Đáp án và cách đọc theo vị trí quan sát</summary>

- A4 là `10.43.0.9:8080 → 10.42.1.8:51000`. DNAT đổi đích chiều đi, phép dịch ngược đổi nguồn chiều về. Ở phía backend, cổng đích chiều đi là 80.
- B4 là `192.0.2.20:443 → 10.42.1.8:52000`. SNAT đổi nguồn chiều đi. Gateway phải nhớ mapping để tìm lại đúng Pod và cổng khi nhận trả lời.
- Với TCP, ghi bộ năm gồm giao thức, IP nguồn, cổng nguồn, IP đích, cổng đích. Trong Linux Netfilter, conntrack theo dõi hai chiều của luồng. Nếu thiếu mapping ở đường về, gói có thể bị loại hoặc tới sai đích. Với firewall có trạng thái, xem cả trạng thái kết nối và vị trí rule so với NAT.

Proxy HTTP còn có thể mở hẳn một kết nối TCP thứ hai. Hãy vẽ hai lần bắt tay riêng khi gặp Ingress.

</details>

Đọc [NAT và NAPT · RFC 3022](https://www.rfc-editor.org/rfc/rfc3022.html), [Netfilter conntrack](https://www.netfilter.org/projects/conntrack-tools/) và [Kubernetes Virtual IPs](https://kubernetes.io/docs/reference/networking/virtual-ips/).

### 06 · Vì sao health check chạy mà tải file lại treo?

**Đề** · Hai node cách nhau qua mạng IPv4 có path MTU 1492. VXLAN thêm 50 byte gồm Ethernet trong 14, VXLAN 8, UDP 8, IPv4 ngoài 20. Bỏ qua VLAN phụ và IP options. Gói IP bên trong có DF. Thiết bị giữa đường làm rơi ICMP báo cần phân mảnh.

1. Tính MTU tối đa của Pod, payload tối đa cho `ping -4 -M do -s N` trên đường này và MSS TCP IPv4 khi bỏ qua options.
2. Payload ping 1414 và 1415 khác nhau ra sao? Nếu thử từ node thay vì Pod thì phép đo còn kiểm tra cùng đường không?
3. Đổi sang [hồ sơ On-prem 06](../facilitator/assets/exams/onprem/006/scripts/starter/dc.txt). Tính lại từ dữ liệu ở đó.

<details>
<summary>Đối chiếu từng lớp header</summary>

- MTU bên trong là 1492 − 50 = **1442**. Payload ping tối đa là 1442 − 20 − 8 = **1414**. MSS TCP theo giả thiết là 1442 − 20 − 20 = **1402**.
- 1415 vượt ngưỡng một byte. Nếu kernel đã biết MTU, nó có thể báo lỗi cục bộ. Nếu gói quá lớn bị loại trên đường và tín hiệu ICMP không về, bạn có thể chỉ thấy timeout. Một request nhỏ thành công chưa loại trừ lỗi này.
- Ping giữa hai IP node có thể bỏ qua VXLAN. So sánh cả node–node và Pod–Pod khác node. Trong hồ sơ 06, underlay 1500 cho kết quả 1450, 1422 và 1410. Không áp dụng cố định 50 byte cho mọi loại tunnel.

</details>

Đọc [IPv4 Path MTU Discovery · RFC 1191](https://www.rfc-editor.org/rfc/rfc1191.html) và [định dạng VXLAN · RFC 7348](https://www.rfc-editor.org/rfc/rfc7348.html#section-5).

<a id="buoi-3"></a>

## Buổi 3 · Từ Pod tới Service

### Dựng môi trường riêng cho bài 07–10

Dùng **cluster thực hành IPv4** có CoreDNS, quyền tạo namespace, hỗ trợ NetworkPolicy và kéo được `busybox:1.36`, `nginx:1.27-alpine`. Có thể dùng terminal `ckad9999` trong On-prem 07 trước khi làm đề. Bài này tạo tài nguyên riêng, giữ nguyên namespace `edge` của đề. Nếu chỉ muốn ôn trên giấy, dùng sơ đồ dưới đây để dự đoán rồi mở phần đối chiếu.

```text
                         Pod web
                         ┌─────────────────────────────────────┐
Pod client ─── TCP ────→ │ PodIP:80        nginx               │
                         │ 127.0.0.1:8080  BusyBox httpd       │
                         └─────────────────────────────────────┘
Tên api → ClusterIP:9000 → endpoint do Service chọn → có tới được socket?
```

Chạy `kubectl config current-context` và `kubectl get nodes -o wide` trước. Chỉ tiếp tục trên cụm lab. Giữ nguyên terminal Bash để dùng lại biến `ns`. Lệnh dưới tạo namespace với tên ngẫu nhiên do API server cấp. Nếu tạo lỗi, dừng tại đây.

```bash
ns=$(kubectl create -f - -o jsonpath='{.metadata.name}' <<'YAML'
apiVersion: v1
kind: Namespace
metadata:
  generateName: net-review-
  labels:
    purpose: ckx-net-review
YAML
)
echo "$ns"
```

Ghi lại tên `net-review-…`. Nếu mở lại terminal, gán lại `ns` bằng tên đã ghi. Khối sau dùng hai container trong Pod web để bạn kiểm tra ai dùng chung loopback.

```bash
kubectl -n "${ns:?Chua co namespace lab}" create -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: web
  labels: {app: web}
spec:
  containers:
  - name: nginx
    image: nginx:1.27-alpine
  - name: local
    image: busybox:1.36
    command: ["/bin/sh", "-c"]
    args:
    - |
      mkdir -p /tmp/www
      echo 'local only' > /tmp/www/index.html
      exec httpd -f -p 127.0.0.1:8080 -h /tmp/www
---
apiVersion: v1
kind: Pod
metadata:
  name: client
  labels: {role: learner}
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sleep", "86400"]
---
apiVersion: v1
kind: Service
metadata:
  name: api
spec:
  selector: {app: web}
  ports:
  - name: http
    port: 9000
    targetPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: direct
spec:
  clusterIP: None
  selector: {app: web}
  ports:
  - name: http
    port: 80
    targetPort: 80
YAML
kubectl -n "$ns" wait --for=condition=Ready pod/web pod/client --timeout=120s
kubectl -n "$ns" get pods,svc -o wide
web_ip=$(kubectl -n "$ns" get pod web -o jsonpath='{.status.podIP}')
vip=$(kubectl -n "$ns" get svc api -o jsonpath='{.spec.clusterIP}')
echo "namespace=$ns web=$web_ip api=$vip"
```

Chờ `web` đạt **2/2**, `client` đạt **1/1**. Nếu chưa đạt, xem `kubectl -n "$ns" describe pod web` và events trước. Nếu Pod bị tạo lại, lấy lại `web_ip`. Các lần gọi lỗi có chủ đích bên dưới nên chạy từng dòng trong terminal thường.

### 07 · Localhost thuộc về ai?

**Dự đoán** · Container nginx có gọi được HTTP server của container local qua loopback không? Nếu biết Pod IP, client có vào cùng cổng đó được không?

```bash
kubectl -n "$ns" exec web -c local -- ip addr
kubectl -n "$ns" exec web -c local -- netstat -lnt
kubectl -n "$ns" exec web -c nginx -- wget -T 3 -O- http://127.0.0.1:8080/
kubectl -n "$ns" exec client -- wget -T 3 -O- http://127.0.0.1:8080/
kubectl -n "$ns" exec client -- wget -T 3 -O- "http://$web_ip:8080/"
kubectl -n "$ns" exec client -- wget -T 3 -O- "http://$web_ip:80/"
```

<details>
<summary>Đối chiếu bốn lần gọi và nối lại bài 03</summary>

| Nguồn | Đích | Kết quả mong đợi |
|---|---|---|
| web/nginx | 127.0.0.1:8080 | Nhận `local only` |
| client | 127.0.0.1:8080 | Thất bại vì đó là loopback của client |
| client | PodIP web:8080 | Thất bại vì listener chỉ bind loopback |
| client | PodIP web:80 | Nhận trang Welcome to nginx |

Hai container trong Pod web chia sẻ network namespace, bao gồm địa chỉ, loopback, route và không gian cổng. Pod client có network namespace riêng. So sánh `127.0.0.1:8080` và `0.0.0.0:80` trong netstat. Kể cả khi không khai báo `containerPort`, tiến trình nginx vẫn có thể mở socket.

**Tự giải thích** · Nếu chuyển client thành container thứ ba của Pod web, lần gọi nào đổi kết quả?

</details>

Đọc [Linux network namespaces](https://man7.org/linux/man-pages/man7/network_namespaces.7.html), [Kubernetes Pods](https://kubernetes.io/docs/concepts/workloads/pods/#pod-networking) và [BusyBox httpd](https://busybox.net/downloads/BusyBox.html).

### 08 · DNS trả về IP của ai?

**Đề** · Từ cùng client, so sánh Service thường với headless Service. Tìm resolver, search domain và giá trị ndots. Đối chiếu từng câu trả lời A với hai IP đã ghi. Dưới đây dùng domain mặc định `cluster.local`. Nếu search list khác, thay phần đuôi tương ứng.

```bash
kubectl -n "$ns" exec client -- cat /etc/resolv.conf
kubectl -n "$ns" exec client -- nslookup "api.$ns.svc.cluster.local."
kubectl -n "$ns" exec client -- nslookup "direct.$ns.svc.cluster.local."
kubectl -n "$ns" exec client -- nslookup "missing.$ns.svc.cluster.local."
kubectl -n "$ns" exec client -- wget -T 3 -O- http://direct:80/
kubectl -n "$ns" exec client -- wget -T 3 -O- http://api:9000/
```

<details>
<summary>Đối chiếu DNS với đường TCP</summary>

- `nameserver` là IP resolver mà Pod dùng. Phần đầu output nslookup có thể là địa chỉ resolver. Tìm bản ghi đáp án bên dưới tên truy vấn.
- `api` trả ClusterIP bằng `$vip`. `direct` có `clusterIP: None`, trả IP endpoint Ready là `$web_ip`. Nếu có thêm backend Ready, headless có thể trả nhiều địa chỉ.
- Dấu chấm cuối tên biểu thị tên tuyệt đối. Với tên tương đối, search list và ndots ảnh hưởng thứ tự resolver thử tên. Client cùng namespace thường gọi được tên ngắn. Ở namespace khác, thử `api.<namespace>` hoặc tên đầy đủ.
- `missing` dự kiến nhận NXDOMAIN. Timeout lại có nghĩa client chưa nhận câu trả lời kịp. Khi gặp timeout, kiểm tra resolver, đường UDP/TCP 53 và egress policy.
- `direct:80` hoạt động còn `api:9000` dự kiến lỗi dù DNS cho cả hai đúng. Giữ nguyên CoreDNS, chuyển sang bài 09.

</details>

Nguồn gồm [DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/) và [quy trình điều tra DNS](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/).

### 09 · Endpoint Ready nhưng Service không dùng được

**Mục tiêu** · Client phải nhận trang nginx ở `api:9000`. Giữ nguyên selector, Service port, Pod và listener nội bộ. Chỉ thay một trường của Service. Trước khi sửa, viết cặp IP và port mà client gọi cùng cặp IP và port phía backend.

```bash
kubectl -n "$ns" get svc api -o yaml
kubectl -n "$ns" get pod web -o wide --show-labels
kubectl -n "$ns" get endpointslice -l kubernetes.io/service-name=api -o yaml
kubectl -n "$ns" exec client -- wget -T 3 -O- "http://$vip:9000/"
kubectl -n "$ns" exec client -- wget -T 3 -O- "http://$web_ip:80/"
```

<details>
<summary>Xem hai luồng, cách sửa và phép kiểm chứng sau khi tự làm</summary>

```text
Cấu hình     selector app=web + Pod Ready → controller → EndpointSlice
             Service + EndpointSlice → thành phần xử lý Service trên node

Kết nối      client → ClusterIP:9000 → PodIP:8080   ✗ chỉ bind loopback
Sau khi sửa  client → ClusterIP:9000 → PodIP:80     ✓ nginx
```

EndpointSlice mô tả backend cho thành phần chuyển tiếp. Gói tin không đi qua API object này. Trong bài, Pod không có readiness probe kiểm tra cổng 8080 qua IP Pod. Ready vẫn có thể là true khi targetPort trỏ tới cổng không truy cập được từ bên ngoài Pod.

```bash
kubectl -n "$ns" patch service api --type=json \
  -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl -n "$ns" get endpointslice -l kubernetes.io/service-name=api -o wide
kubectl -n "$ns" exec client -- wget -T 3 -O- "http://$vip:9000/"
kubectl -n "$ns" exec client -- wget -T 3 -O- http://api:9000/
```

Đợi cổng trên Slice chuyển sang 80 rồi thử lại nếu cấu hình chưa cập nhật kịp. Cả hai đường qua IP và tên phải hiện Welcome to nginx. Nếu Slice không có địa chỉ, quay lại selector và label. Nếu có địa chỉ nhưng `ready: false`, xem trạng thái Ready của Pod trước khi đổi port.

</details>

Đọc [Service và targetPort](https://kubernetes.io/docs/concepts/services-networking/service/) cùng [EndpointSlice conditions](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/#conditions).

<a id="buoi-4"></a>

## Buổi 4 · Từ client tới backend

### 10 · Giữ nguyên đường mạng, chỉ đổi danh tính nguồn

**Đề** · Sau khi bài 09 chạy được, chỉ cho Pod mang label `role=approved` trong cùng namespace vào web qua TCP 80. Đo trước và sau với cùng client. Không thay IP, Service hay DNS.

```bash
kubectl -n "$ns" get pods -o wide --show-labels
kubectl -n "$ns" exec client -- wget -T 3 -O- http://api:9000/
kubectl -n "${ns:?Chua co namespace lab}" create -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: web-from-approved
spec:
  podSelector:
    matchLabels: {app: web}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {role: approved}
    ports:
    - {protocol: TCP, port: 80}
YAML
```

Chờ vài giây để chính sách được áp dụng. Ghi lại DNS và HTTP cho từng bước. Mỗi lần wget mở một kết nối mới.

```bash
kubectl -n "$ns" exec client -- nslookup "api.$ns.svc.cluster.local."
kubectl -n "$ns" exec client -- wget -T 3 -O- "http://$web_ip:80/"
kubectl -n "$ns" exec client -- wget -T 3 -O- http://api:9000/
kubectl -n "$ns" label pod client role=approved --overwrite
kubectl -n "$ns" exec client -- wget -T 3 -O- http://api:9000/
kubectl -n "$ns" label pod client role=learner --overwrite
kubectl -n "$ns" exec client -- wget -T 3 -O- http://api:9000/
```

<details>
<summary>Đọc chuỗi kết quả và giải thích tại sao policy ghi 80</summary>

Khi policy có hiệu lực, DNS vẫn trả lời. Với `learner`, cả Pod IP và Service đều phải bị chặn. Với `approved`, HTTP thành công. Đổi về `learner`, kết nối mới phải bị chặn lại. Chờ đồng bộ và lặp lại sau mỗi lần đổi label nếu cần. Một timeout đơn lẻ chưa đủ chứng minh policy hoạt động.

Policy chọn Pod web làm đích. Trong bài ingress này, cổng tại Pod là 80. Peer chỉ có podSelector nên chọn nguồn cùng namespace. Khi cần lọc cả namespace lẫn label, đặt hai selector trong cùng một phần tử `from` để yêu cầu đồng thời. Tách thành hai phần tử sẽ cho phép nguồn khớp một trong hai.

Nếu luôn thành công, xem `kubectl -n "$ns" get netpol -o yaml`, label và thành phần thực thi. Các quyền cho phép được cộng lại. K3s mặc định có controller thực thi NetworkPolicy dựa trên kube-router, có thể bị tắt. Nếu luôn thất bại, kiểm tra cả egress nguồn và kết quả bài 09. Policy này chỉ cô lập chiều vào của web.

</details>

Đọc [NetworkPolicy](https://kubernetes.io/docs/concepts/services-networking/network-policies/) và [K3s Network Policy Controller](https://docs.k3s.io/networking/networking-services#network-policy-controller).

### 11 · Cùng node chạy được, khác node lại lỗi

**Đề trên giấy** · Giả sử đã loại trừ policy. Cụm mẫu dùng bridge, veth và Flannel VXLAN. Pod A và B nằm trên node 1, C nằm trên node 2. B và C chạy cùng image, đều nghe TCP 80 trên mọi IPv4 local.

```text
node 1  172.18.0.11   PodCIDR 10.42.1.0/24   A .8   B .9
node 2  172.18.0.12   PodCIDR 10.42.2.0/24   C .7
Service CIDR 10.43.0.0/16   api 10.43.0.9:9000 → B:80, C:80

A → B:80        10/10 thành công
A → C:80         0/10 thành công, kể cả request nhỏ
A → api:9000     6/10 thành công, mỗi lần mở một kết nối mới
node 1 → node 2  ping thành công
capture node 1   có gói VXLAN đi đến 172.18.0.12
capture node 2   không thấy các gói tương ứng trên NIC dưới
```

Vẽ đường đi tới B và C. Đánh dấu đâu là IP trong và IP ngoài. Để phân biệt lỗi đường truyền với lỗi giải đóng gói, bạn cần lấy thêm bằng chứng ở đâu?

**Đối chiếu với cluster thực hành** · Chỉ dùng để quan sát cấu hình thật. Hai Pod có thể được đặt cùng node. Không kỳ vọng tái hiện lỗi trong hồ sơ.

```bash
kubectl get nodes -o custom-columns='NAME:.metadata.name,PODCIDR:.spec.podCIDR,IP:.status.addresses[?(@.type=="InternalIP")].address'
kubectl -n "$ns" get pod -o wide
kubectl -n "$ns" exec client -- ip route
kubectl -n "$ns" exec client -- ip link show eth0
```

<details>
<summary>Lần theo header trong và ngoài</summary>

```text
Cùng node   A eth0 → veth → bridge node 1 → veth → B eth0
Khác node   A eth0 → veth → bridge → route → VXLAN → NIC node 1
            → mạng vật lý → NIC node 2 → gỡ VXLAN → bridge → veth → C

Trong       10.42.1.8 → 10.42.2.7   TCP đích 80
Ngoài       172.18.0.11 → 172.18.0.12   UDP, cổng theo cấu hình tunnel
```

CNI là giao diện để runtime gọi plugin thiết lập mạng Pod. Đường dữ liệu phụ thuộc plugin và cấu hình. Trong ví dụ, route tới PodCIDR ở xa đưa gói vào VXLAN. IP Service thuộc dải riêng, được xử lý khi gọi VIP. Cuộc gọi trực tiếp tới C đã lỗi nên có thể điều tra đường Pod trước khi thay Service.

Xác nhận cùng cửa sổ thời gian, đúng NIC, IP ngoài, giao thức và cổng tunnel. Xem bộ đếm egress node 1, ACL giữa hai node và ingress node 2. Ping chỉ chứng minh ICMP đi được. Nếu gói ngoài đến node 2 nhưng không thấy gói trong, kiểm tra cấu hình VXLAN, VNI và đường chuyển tiếp cục bộ. Tỉ lệ 6/10 gợi ý backend khác nhau, không đảm bảo cân bằng cố định.

</details>

Đọc [CNI specification](https://www.cni.dev/docs/spec/), [K3s Flannel](https://docs.k3s.io/networking/basic-network-options) và [RFC 7348](https://www.rfc-editor.org/rfc/rfc7348.html).

**Dọn môi trường bài 07–10** · Sau khi ghi kết quả, xem đúng tên và danh sách tài nguyên. Khối cuối chỉ xóa namespace tạm có prefix và label của bài. Không xóa `edge`.

```bash
kubectl -n "${ns:?Chua co namespace lab}" get pod,svc,netpol
if [[ "$ns" == net-review-?* ]] && [[ "$(kubectl get namespace "$ns" -o jsonpath='{.metadata.labels.purpose}')" == ckx-net-review ]]; then
  kubectl delete namespace "$ns"
fi
```

### 12 · Pod xanh nhưng người dùng báo 503

**Thực hành trong [On-prem 07](onprem-knowledge.md#onprem-007)** · Đọc yêu cầu từng câu ở CK-X. Trên `ckad9999`, chạy `cd /tmp/exam`. Bài này dùng namespace `edge` có sẵn. Đợi Traefik Ready. Các lệnh sau chỉ quan sát và gọi thử. Lặp lại sau từng thay đổi trong đề.

```bash
kubectl -n edge get pods,svc,ingress -o wide --show-labels
kubectl -n edge get endpointslice -l kubernetes.io/service-name=api -o yaml
kubectl -n edge get ingress orders -o yaml
kubectl get ingressclass
kubectl -n edge get networkpolicy -o yaml
kubectl -n edge exec visitor -- nslookup api.edge.svc.cluster.local
kubectl -n edge exec visitor -- wget -T 4 -S -O- http://api:8080/
kubectl -n edge exec visitor -- wget -T 4 -S -O- \
  --header='Host: orders.lab.test' http://traefik.kube-system.svc.cluster.local/
```

**Bài nộp tự chấm** · Vẽ hai kết nối TCP, ghi nguồn mà policy tại Pod nhìn thấy, giải thích vì sao có một đường phải thất bại. Bỏ header Host ở lần gọi cuối rồi so kết quả. Phép thử này đã đi qua DNS công cộng hay thiết bị cấp VIP bên ngoài chưa?

<details>
<summary>Tiêu chí hoàn thành và cách khoanh vùng</summary>

- **Đi thẳng** · Visitor phân giải được api, nhưng HTTP trực tiếp tới api:8080 bị chặn theo yêu cầu bài. Một EndpointSlice hợp lệ vẫn có thể đi cùng kết quả này.
- **Đi qua proxy** · Visitor gọi Service của Traefik với đúng Host. Traefik khớp IngressClass, host, path và cấu hình backend, rồi mở kết nối tới backend. Tùy chế độ, controller có thể dùng trực tiếp IP endpoint. Kiểm tra cổng Service khai trong Ingress và cổng thực tế tại Pod.
- **Nguồn của kết nối thứ hai** · Policy phải cho phép đúng Pod Traefik trong đúng namespace tới cổng nginx. Header HTTP không đổi địa chỉ IP nguồn tại lớp mạng.
- **Thử sai Host** · Nếu không khớp rule nào, controller có thể trả 404 hoặc chuyển tới default backend. Nếu có 503, kiểm tra nguồn sinh mã, endpoint sẵn sàng và log upstream. Không yêu cầu tất cả các giai đoạn hỏng đều trả đúng một mã HTTP.
- **Phạm vi** · Gọi Service nội bộ với Host tự đặt bỏ qua DNS ngoài và thiết bị cấp VIP. Muốn điều tra các chặng đó, đối chiếu tiếp [On-prem 06](onprem-knowledge.md#onprem-006) để lần từ DNS → VIP → NodePort → endpoint local, rồi kiểm tra ACL và MTU.

</details>

Đọc [Kubernetes Ingress](https://kubernetes.io/docs/concepts/services-networking/ingress/) và [cách kết hợp selector trong policy](https://kubernetes.io/docs/concepts/services-networking/network-policies/#behavior-of-to-and-from-selectors).

## Phiếu tự kiểm cuối buổi

Che phần đối chiếu rồi giải thích bằng lời trong hai phút. Với mỗi kết luận, nêu một quan sát có thể khiến bạn đổi ý.

| Triệu chứng | Hai phép thử nên so sánh |
|---|---|
| Cùng subnet trên giấy nhưng không liên lạc | `ip route get` và trạng thái neighbor của next hop |
| Localhost được, IP Pod lỗi | Địa chỉ bind và lần gọi từ Pod khác |
| DNS trả IP nhưng HTTP lỗi | Cùng client gọi Service IP:port và Pod IP:targetPort |
| Gọi Service lúc được lúc không | Từng endpoint, node chứa nó và kết quả kết nối mới |
| Request nhỏ được, dữ liệu lớn treo | Ngưỡng kích thước trên đường node–node và Pod–Pod |
| Đi qua Ingress được, đi trực tiếp lỗi | Nguồn của từng phiên TCP và policy tại đích |

[Quay về sổ tay On-prem](onprem-knowledge.md) · [Cách giữ phiên CK-X](ck-x-hien-tai.md#giu-phien)
