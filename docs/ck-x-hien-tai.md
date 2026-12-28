# CK-X local — Sổ tay học và vận hành

Cập nhật ngày **28/12/2026** trên nhánh `main`. Tài liệu mô tả bản đang dùng trong workspace, gồm cả thay đổi chưa commit. Mốc so sánh là `fef44a7`.

[Mở CK-X](http://localhost:30080/) · [Danh mục lab](#danh-muc) · [Học tiếp](#hoc-tiep) · [Giữ phiên](#giu-phien) · [Xử lý lỗi](#xu-ly-loi) · [Mã nguồn](#ma-nguon)

## Cấu hình trước khi chạy và trước khi push GitHub

### Cài lần đầu từ source

Cần Bash, OpenSSL và Docker Compose v2. Chạy từ thư mục gốc sau khi clone. Nếu có phiên đang lưu, xem phần giữ phiên bên dưới trước khi build.

```bash
bash scripts/init-env.sh  # Chỉ khi chưa có .env
docker compose config --quiet
docker compose up -d --build
docker compose ps
```

Mở [CK-X trên máy này](http://127.0.0.1:30080). Dùng `--build` để chạy mã nguồn tùy chỉnh. Script cài upstream tải Compose của bản gốc.

[Script khởi tạo](../scripts/init-env.sh) tạo `.env` với quyền `600`, từ chối ghi đè file đã có. [.env.example](../.env.example) chỉ liệt kê tên biến. Không dùng lại mật khẩu cá nhân.

| Biến | Nơi sử dụng | Cách tạo |
|---|---|---|
| `SSH_PASSWORD` | Webapp đăng nhập `candidate` trên remote-terminal. Container đặt mật khẩu lúc khởi động. | 24 byte ngẫu nhiên, mã hóa hex |
| `VNC_PASSWORD` | Webapp và remote-desktop dùng chung. Compose truyền thêm tên `VNC_PW` cho TigerVNC. | 8 ký tự Base64 ngẫu nhiên |

CK-X cho trình duyệt lấy mật khẩu VNC từ `/api/vnc-info` để tự kết nối. noVNC đọc mật khẩu từ fragment của iframe. Fragment không đi vào HTTP request nhưng vẫn có thể xem được trong trình duyệt. Người truy cập giao diện có thể điều khiển lab. Cổng 30080 chỉ bind vào 127.0.0.1. Không công khai qua tunnel hay reverse proxy. Tránh chia sẻ `docker compose config`, `docker inspect`, HAR hoặc ảnh chụp DevTools chứa giá trị thật.

### Nếu đang giữ phiên cũ

Dùng `docker compose start` để mở lại container đã dừng. Container cũ vẫn dùng mật khẩu và cấu hình cổng cũ. Tạo file `.env` không tự cập nhật container. Hoàn tất phiên và lưu bài trước khi tạo lại container. Để đổi mật khẩu, thay hai giá trị trong `.env` bằng dữ liệu mới rồi chạy `docker compose up -d --build`. Không dùng `down -v` để đổi mật khẩu.

### Dữ liệu thực hành CKS

- [Q2](../facilitator/assets/exams/cks/001/scripts/setup/q2_setup.sh) tự tạo certificate tự ký cho `secure-app.example.com` mỗi lần setup. Khóa riêng nằm trong Secret `secure-ingress/secure-app-tls`. File tạm được dọn khi script thoát. Nếu đã dùng khóa mẫu cũ ngoài lab, thay ngay cặp khóa và certificate tương ứng.
- [Q12](../facilitator/assets/exams/cks/001/answers.md) dùng `openssl rand -hex 16` tạo mật khẩu riêng cho lab. Verify kiểm tra 32 ký tự hex thường, tên key và giá trị trong Pod so với Secret. Không dùng Secret thật trong bài tập.

### Kiểm tra trước khi publish

Sau khi stage các file dự định chia sẻ, kiểm tra danh sách và quét nội dung đã stage với Gitleaks v8.

```bash
git check-ignore .env
git status --short
git diff --cached --stat
git diff --cached --no-color | gitleaks stdin --redact
```

Đảm bảo có `.env.example`, không có `.env`, kubeconfig, khóa riêng hay bản sao Secret. Giữ [LICENSE](../LICENSE) và thông báo bản quyền. Gitleaks có thể bỏ sót dữ liệu nhạy cảm. Nếu credential từng lên GitHub, thu hồi hoặc xoay vòng trước khi xử lý lịch sử Git.

## Tiến độ tại ngày cập nhật

CK-X có **82 lab, 342 câu, 700 tiêu chí Verify**. So với mốc gốc, đã bổ sung **75 lab, 231 câu**. Trạng thái phiên thay đổi theo thời điểm. Kiểm tra bằng các lệnh ở phần vận hành.

[Lộ trình Linux và Kubernetes on-prem](#onprem) gồm 12 lab Hard, 36 câu, 72 tiêu chí Verify.

| Lab | Điểm cao nhất đã ghi nhận | Nội dung đã thực hành |
|---|---:|---|
| 📝 CKA Core Concepts | 73% | Đã làm 10 câu. Điểm chấm cuối khác với việc đã từng làm từng câu. |
| ✅ Fluentd | 100% | Tìm log bị thiếu, lọc ERROR, khôi phục chuyển log qua DNS, buffer và retry. |
| ✅ Native Sidecars | 100% | Xử lý Pod kẹt Init, thứ tự khởi động và Job không kết thúc. |

Bảng này là bản ghi tĩnh. Trong giao diện, mở **Start Practice → Certification Type → Exam** để xem điểm mới nhất. Lab chuyên đề nằm ở **Other**, tách khỏi 10 câu Core Concepts.

- ✅ **100%** khi chấm cả lab đạt trọn điểm hoặc mọi câu trong cùng phiên đã Verify đủ điểm.
- 📝 **Đã chấm** khi đã có điểm tổng kết dưới 100%. CK-X giữ điểm cao nhất khi làm lại.
- 🆓 **Chưa có điểm tổng kết lưu trên máy này**. Biểu tượng này vẫn có thể xuất hiện nếu mới Verify một phần lab.
- Với từng câu, dấu ✓ trong danh sách và trạng thái Verified cho biết mọi tiêu chí của lần Verify đã đạt. Mở **Chi tiết** để đọc từng tiêu chí. Sau khi sửa tài nguyên, bấm Verify lại để cập nhật.

<a id="hoc-tiep"></a>

## Học tiếp từ đây

**Bài tiếp theo đề xuất là Other → OpenTelemetry Collector & Prometheus** (`otel-001`). Bài này chuyển từ thu log sang theo dõi số liệu. Trong namespace `metrics`, Prometheus vừa đóng vai nguồn mẫu vừa thu dữ liệu sau xử lý.

```text
prom:9090/metrics → Collector receiver → attributes → batch → collector:8889/metrics
                                                                    ↓
                                            Prometheus → PromQL → rule và alert
```

1. **Q1** — So sánh port Service với target trong receiver. Kiểm tra exporter có counter `process_cpu_seconds_total`.
2. **Q2** — Kiểm tra processor có được gắn vào pipeline. Xác nhận nhãn `team="checkout"` ở cả exporter và Prometheus.
3. **Q3** — Tạo recording rule và cảnh báo CollectorDown. Giữ cả `prom.yml` và `rules.yml` trong ConfigMap. Chờ vài chu kỳ scrape trước khi kết luận.

Sau khi mở lab và vào terminal `ckad9999`, bắt đầu bằng các lệnh chỉ đọc sau.

```bash
kubectl -n metrics get deploy,pods,svc
cat /tmp/exam/otel.yml
kubectl -n metrics get configmap collector -o yaml
kubectl get --raw /api/v1/namespaces/metrics/services/collector:http/proxy/metrics
```

**Lộ trình sau OTel** — Học `pressure-001` để liên hệ metrics với OOMKilled và throttling. Tiếp theo là `network-001` → `dns-001` → `packets-001` → `envoy-001` → `gateway-001`. Sau đó chọn nhóm điều phối, bảo mật hoặc controller trong danh mục. Học Helm trước các bài cài chart và nâng cấp Istio.

### Cách làm một câu

1. Đọc **Learning flow**, tài liệu trong **Read before solving** và mở **Verify sẽ kiểm tra những gì?**. Xác định namespace, tên tài nguyên, đầu vào và đầu ra.
2. Kiểm tra hiện trạng bằng `kubectl get`, `describe`, `logs` và `exec`. Phân biệt thành phần cố tình lỗi trong bài với lỗi nền tảng.
3. Chỉ sửa tài nguyên được yêu cầu. File trong `/tmp/exam` thường là bản để chỉnh sửa. Sửa file trên terminal chưa cập nhật ConfigMap hoặc Pod. Làm theo bước nạp cấu hình của từng đề.
4. Đợi rollout, kiểm tra hành vi thực tế rồi **Verify**. Với bài có bước sau thay thế trạng thái bước trước, ví dụ `istio-004`, Verify từng câu ngay khi xong.
5. Trước khi kết thúc, lưu YAML và ghi chú cần giữ ra ngoài môi trường lab. Chấm toàn bài nếu muốn có điểm tổng kết. Việc chấm lại đọc trạng thái hiện tại nên có thể khác điểm từng câu trước đó.

<a id="danh-muc"></a>

## Danh mục

| Nhóm trên giao diện | Số lab | Số câu | Lab bổ sung |
|---|---:|---:|---:|
| CKA | 6 | 45 | 4 |
| CKAD | 2 | 41 | 0 |
| CKS | 1 | 12 | 0 |
| Other | 73 | 244 | 71 |

Tên lab mở trực tiếp file đề bài. **Gốc** nghĩa là ID đã có ở mốc so sánh, kể cả khi nội dung đã được chỉnh sửa. Cột worker chỉ tính node agent, mỗi lab còn có một server k3d. Bài có 2 worker cần thêm tài nguyên. Mức độ lấy từ danh mục CK-X.

### CKA, CKAD và CKS

| ID | Lab | Nguồn | Câu | Worker | Độ khó | Thực hành |
|---|---|---|---:|---:|---|---|
| `cka-001` | [CKA Practice Lab - Core Concepts](../facilitator/assets/exams/cka/001/assessment.json) | Gốc | 10 | 1 | Easy | Pod, static manifest, PVC, Fluentd, RBAC, NetworkPolicy, anti-affinity, tài nguyên, ConfigMap và probe. |
| `cka-002` | [CKA Practice Lab - Advanced Administration](../facilitator/assets/exams/cka/002/assessment.json) | Gốc | 20 | 2 | Hard | Storage, HPA, PSA, StatefulSet, DNS, Helm, Kustomize, Gateway, rollout và xử lý lỗi. |
| `cka-003` | [CKA Troubleshooting Practice](../facilitator/assets/exams/cka/003/assessment.json) | Thêm | 4 | 1 | Medium | Sửa selector Service, image sai, liveness probe và node selector gây Pending. |
| `cka-004` | [CKA Workloads and Storage](../facilitator/assets/exams/cka/004/assessment.json) | Thêm | 4 | 1 | Medium | Rollout frontend, đọc ConfigMap, gắn PVC và chạy Job. |
| `cka-005` | [CKA Scheduling, RBAC and Networking](../facilitator/assets/exams/cka/005/assessment.json) | Thêm | 4 | 2 | Hard | Node affinity, taint, toleration, Role và ingress cho backend. |
| `cka-006` | [CKA Node Maintenance and DNS](../facilitator/assets/exams/cka/006/assessment.json) | Thêm | 3 | 2 | Hard | Bảo trì worker, đổi namespace mặc định và khôi phục DNS. |
| `ckad-001` | [CKAD Comprehensive Lab - 1](../facilitator/assets/exams/ckad/001/assessment.json) | Gốc | 21 | 1 | Medium | Triển khai ứng dụng, lưu trữ, cấu hình, CronJob, CRD, mạng và OCI. |
| `ckad-002` | [CKAD Comprehensive Lab - 2](../facilitator/assets/exams/ckad/002/assessment.json) | Gốc | 20 | 1 | Hard | Pod nhiều container, probes, lifecycle, Secret, Helm và custom columns. |
| `cks-001` | [CKS Practice Lab - Kubernetes Security Essentials](../facilitator/assets/exams/cks/001/assessment.json) | Gốc | 12 | 1 | Hard | NetworkPolicy, TLS, RBAC, ServiceAccount, seccomp, Pod Security và Secret. |

### Other — Container, đóng gói và quan sát

| ID | Lab | Nguồn | Câu | Worker | Độ khó | Thực hành |
|---|---|---|---:|---:|---|---|
| `docker-001` | [Docker Core Concepts](../facilitator/assets/exams/other/001/assessment.json) | Gốc | 16 | 1 | Medium | Image nhiều giai đoạn, volume, network, giới hạn, Compose và chẩn đoán container. |
| `helm-001` | [Helm 01 • Production troubleshooting & rollback](../facilitator/assets/exams/other/002/assessment.json) | Gốc | 12 | 1 | Hard | Checkout mất endpoint, rollout, Secret, checksum ConfigMap, preview, smoke test và rollback. |
| `fluentd-001` | [Fluentd • Sidecar to aggregator](../facilitator/assets/exams/other/007/assessment.json) | Thêm | 3 | 1 | Hard | Đọc file JSON, lọc theo level, chuyển ERROR qua forward đến sink. |
| `sidecar-001` | [Native Sidecars • Startup and shutdown](../facilitator/assets/exams/other/015/assessment.json) | Thêm | 3 | 1 | Hard | Native sidecar, startupProbe và vòng đời Job. |
| `otel-001` | [OpenTelemetry Collector & Prometheus](../facilitator/assets/exams/other/008/assessment.json) | Thêm | 3 | 1 | Hard | Sửa scrape target, thêm nhãn, kiểm tra PromQL và cảnh báo. |
| `pressure-001` | [Resources • OOM, throttling and eviction](../facilitator/assets/exams/other/025/assessment.json) | Thêm | 3 | 1 | Hard | Đọc hồ sơ OOMKilled, tính tỷ lệ throttling, phân biệt eviction và restart. |

<a id="linux-network"></a>

### Other — Linux 01–06 và Network 02–11

Mở [CK-X](http://localhost:30080/) → **Start Practice → Other**. Chọn **Network 02 • Subnet, ARP và đường đi tới checkout** để học IP và gateway trước khi quay lại Network 01 về Kubernetes. Linux 02 và 05 dùng hồ sơ mô phỏng. Linux 03 kèm hai mẫu đối chiếu. Các bài còn lại dùng tiến trình, file hoặc mạng trong jumphost. Mỗi lab gồm ba câu 25, 35 và 40 điểm, thời lượng danh mục 120 phút. Giữ kết quả đến khi chấm cuối.

Trong terminal `ckad9999`, chạy `cd /tmp/exam`, `cat README.md`, `./lab true`. Mở terminal thứ hai tại cùng thư mục để bắt gói. Ví dụ trong Network 02 dùng `./lab a ip route`, `./lab b ss -lnt`. Chỉ điền các file qN.txt khi đề yêu cầu. Bấm Verify sau từng câu. Không cần chạy script thử nghiệm độc lập trong docs.

`./lab` dùng namespace mạng, PID và mount riêng. File bài làm trong /tmp/exam dùng chung với bộ chấm. Đây là môi trường học privileged, vẫn có thể tác động đến file ngoài bài. Luôn đặt `./lab` trước lệnh thay đổi mạng, mount hoặc tín hiệu. Khi kết thúc phiên, cleanup xóa thư mục bài, process quản lý thoát và thu hồi sandbox. Nếu không vào được namespace, xem `cat setup.txt` và kiểm tra jumphost đã được build với các gói mới. Chỉ rebuild sau khi đã lưu bài và kết thúc phiên.

| ID | Bài | Ba bước thực hành |
|---|---|---|
| `linux-001` | [Linux 01 • Worker đã thoát nhưng vẫn còn PID](../facilitator/assets/exams/foundations/linux-001/assessment.json) | Vẽ cây tiến trình → Hạ ưu tiên rồi dừng mềm → Thu gom và đối chiếu |
| `linux-002` | [Linux 02 • Áp lực RAM và giới hạn cgroup](../facilitator/assets/exams/foundations/linux-002/assessment.json) | Đọc đúng số → Phân biệt swap cũ và thrashing → Xác định phạm vi OOM |
| `linux-003` | [Linux 03 • Xóa file nhưng df không giảm](../facilitator/assets/exams/foundations/linux-003/assessment.json) | Phân loại sự cố → Tìm nơi giữ file → Cho writer mở lại log |
| `linux-004` | [Linux 04 • Quyền traverse, ACL và SGID](../facilitator/assets/exams/foundations/linux-004/assessment.json) | Khoanh vùng EACCES → Cấp quyền tối thiểu → Chia sẻ file mới |
| `linux-005` | [Linux 05 • Systemd sau reboot](../facilitator/assets/exams/foundations/linux-005/assessment.json) | Dựng timeline → Sửa dependency → Kiểm tra restart |
| `linux-006` | [Linux 06 • Too many open files](../facilitator/assets/exams/foundations/linux-006/assessment.json) | Đo đúng process → Tìm syscall lỗi → Sửa vòng đời FD |
| `network-002` | [Network 02 • Subnet, ARP và đường đi tới checkout](../facilitator/assets/exams/foundations/network-002/assessment.json) | Vẽ lại mạng → Theo dấu lần gọi đầu tiên → Khôi phục đường trực tiếp |
| `network-003` | [Network 03 • SYN tới đích nhưng thiếu đường về](../facilitator/assets/exams/foundations/network-003/assessment.json) | So hai chiều → Chứng minh nơi mất gói → Sửa đường về |
| `network-004` | [Network 04 • TCP, UDP và vòng đời socket](../facilitator/assets/exams/foundations/network-004/assessment.json) | Tách giao thức → Mở đúng interface → Ai đóng trước? |
| `network-005` | [Network 05 • DNS, NSS và TTL](../facilitator/assets/exams/foundations/network-005/assessment.json) | Tách DNS khỏi NSS → Khôi phục ứng dụng → Theo dõi TTL |
| `network-006` | [Network 06 • HTTP Host, route và keep-alive](../facilitator/assets/exams/foundations/network-006/assessment.json) | Xác định ai trả lỗi → Sửa route → Chứng minh reuse |
| `network-007` | [Network 07 • TLS, SNI và CA](../facilitator/assets/exams/foundations/network-007/assessment.json) | So chứng chỉ → Phân biệt trust và hostname → Sửa chọn certificate |
| `network-008` | [Network 08 • Firewall giữa hai LAN](../facilitator/assets/exams/foundations/network-008/assessment.json) | Tìm chain → Cho đúng một luồng → Thử sai có đối chứng |
| `network-009` | [Network 09 • DNAT, SNAT và conntrack](../facilitator/assets/exams/foundations/network-009/assessment.json) | Ghi tuple ban đầu → Đổi đích → Đổi nguồn có giới hạn |
| `network-010` | [Network 10 • Tự dựng mạng cho hai container](../facilitator/assets/exams/foundations/network-010/assessment.json) | Tạo hai network stack → Nối bridge → Gửi request và gây lỗi |
| `network-011` | [Network 11 • HTTPS treo khi tải file lớn](../facilitator/assets/exams/foundations/network-011/assessment.json) | Loại từng tầng → Đo PMTU → Sửa tối thiểu |

**Kiểm thử** · Chạy `bash facilitator/tests/foundations.sh` trên stack thử đã build. Có thể thêm một hoặc nhiều ID để thu hẹp phạm vi. Script lấy tar đang phục vụ, khởi động mỗi bài trong namespace riêng với /tmp mới, thử trạng thái ban đầu, chạy đáp án, thử báo cáo sai, chấm lại cuối bài và kiểm tra thu hồi namespace. Không gọi Verify trên phiên học. Xem [biên bản](linux-network/verification.md).

### Other — Networking, proxy và service mesh

| ID | Lab | Nguồn | Câu | Worker | Độ khó | Thực hành |
|---|---|---|---:|---:|---|---|
| `network-001` | [Network • DNS, EndpointSlice and isolation](../facilitator/assets/exams/other/020/assessment.json) | Thêm | 3 | 1 | Hard | Sửa EndpointSlice gián tiếp qua selector, hạn chế ingress và egress mà vẫn cho DNS. |
| `dns-001` | [DNS • CoreDNS and StatefulSet identity](../facilitator/assets/exams/other/031/assessment.json) | Thêm | 3 | 1 | Hard | Sửa resolver, headless Service, tên DNS ổn định của StatefulSet. |
| `packets-001` | [Packets • NodePort, NAT and traffic policies](../facilitator/assets/exams/other/029/assessment.json) | Thêm | 3 | 1 | Hard | Truy vết NodePort, DNAT, externalTrafficPolicy và internalTrafficPolicy. |
| `dataplane-001` | [Packet traces • conntrack, IPVS and Cilium](../facilitator/assets/exams/other/030/assessment.json) | Thêm | 3 | 1 | Hard | Đọc trace mô phỏng SNAT, DNAT, conntrack, IPVS và eBPF. |
| `envoy-001` | [Envoy • Diagnose 503 and 404](../facilitator/assets/exams/other/016/assessment.json) | Thêm | 3 | 1 | Hard | Chẩn đoán upstream 503, giới hạn host/path, timeout, retry và header. |
| `gateway-001` | [Gateway API • Shared edge and canary](../facilitator/assets/exams/other/012/assessment.json) | Thêm | 3 | 1 | Hard | Phân quyền listener, ReferenceGrant liên namespace và canary theo header. |
| `istio-001` | [Istio Service Mesh: Sidecars and Traffic Policies](../facilitator/assets/exams/other/003/assessment.json) | Thêm | 5 | 1 | Hard | Bật injection, chia traffic, mTLS, AuthorizationPolicy và TLS tại gateway. |
| `istio-002` | [Istio Traffic Management and Egress](../facilitator/assets/exams/other/004/assessment.json) | Thêm | 4 | 1 | Hard | Định tuyến theo header, retry, circuit breaking và egress. |
| `istio-003` | [Istio Security and Gateway API](../facilitator/assets/exams/other/005/assessment.json) | Thêm | 3 | 1 | Hard | Kiểm tra JWT, access log và backend liên namespace bằng Gateway API. |
| `istio-004` | [Istio Helm Revisions and Rollback](../facilitator/assets/exams/other/006/assessment.json) | Thêm | 2 | 1 | Hard | Cài thêm control plane theo revision, di chuyển workload và rollback. |
| `mesh-001` | [Istio • Workload identity and mTLS](../facilitator/assets/exams/other/017/assessment.json) | Thêm | 3 | 1 | Hard | Kiểm tra danh tính checkout → billing, STRICT mTLS và phân quyền HTTP. |

### Other — Điều phối, độ sẵn sàng và autoscaling

| ID | Lab | Nguồn | Câu | Worker | Độ khó | Thực hành |
|---|---|---|---:|---:|---|---|
| `placement-001` | [Scheduling • Spread vs anti-affinity](../facilitator/assets/exams/other/019/assessment.json) | Thêm | 3 | 2 | Hard | Đối chiếu anti-affinity cứng với topology spread theo hostname và zone. |
| `release-001` | [Rollout • PDB, shutdown and availability](../facilitator/assets/exams/other/024/assessment.json) | Thêm | 3 | 1 | Hard | PDB, preStop, thời gian dừng, readiness và quan sát HTTP lúc rollout. |
| `priority-001` | [Scheduling • Priority and preemption](../facilitator/assets/exams/other/026/assessment.json) | Thêm | 3 | 1 | Hard | PriorityClass, hàng đợi và preemption khi hai Pod tranh cùng hostPort. |
| `hpa-001` | [HPA • Load spikes and cooldown](../facilitator/assets/exams/other/018/assessment.json) | Thêm | 3 | 1 | Hard | CPU request, mục tiêu utilization, giới hạn scale-down và thử tải có thời hạn. |
| `vpa-001` | [VPA • Right-size requests](../facilitator/assets/exams/other/027/assessment.json) | Thêm | 3 | 1 | Hard | Đọc khuyến nghị, đặt sàn/trần, tự điều chỉnh request khi VPA ở chế độ Off. |
| `keda-001` | [KEDA • Scale from zero with Redis](../facilitator/assets/exams/other/028/assessment.json) | Thêm | 3 | 1 | Hard | Scale consumer từ 0 theo Redis queue, lưu bằng chứng tăng tải rồi chờ cooldown. |

### Other — API, bảo mật, lưu trữ và tự động hóa

| ID | Lab | Nguồn | Câu | Worker | Độ khó | Thực hành |
|---|---|---|---:|---:|---|---|
| `rbac-001` | [RBAC • On-call access review](../facilitator/assets/exams/other/013/assessment.json) | Thêm | 3 | 1 | Hard | Đọc log đúng phạm vi, tái sử dụng ClusterRole và thu hồi quyền dư. |
| `admission-001` | [Admission • Namespace guardrails](../facilitator/assets/exams/other/014/assessment.json) | Thêm | 3 | 1 | Hard | LimitRange, ResourceQuota và Pod Security Admission restricted. |
| `tls-001` | [TLS • Trust, termination and rotation](../facilitator/assets/exams/other/032/assessment.json) | Thêm | 3 | 1 | Hard | Ký bằng CA lab, TLS termination và kiểm tra chứng chỉ sau khi thay khóa. |
| `control-001` | [API • Watch, informer and reconciliation](../facilitator/assets/exams/other/021/assessment.json) | Thêm | 3 | 1 | Hard | Reconciliation, watch bằng ServiceAccount và đọc trace informer. |
| `gc-001` | [Ownership • Orphans and finalizers](../facilitator/assets/exams/other/022/assessment.json) | Thêm | 3 | 1 | Hard | Xóa foreground, orphan ReplicaSet và xử lý finalizer sau khi lưu dữ liệu. |
| `runtime-001` | [Node • CRI, CNI and storage](../facilitator/assets/exams/other/023/assessment.json) | Thêm | 3 | 1 | Hard | Ghép CRI sandbox với Pod, đọc cấu hình CNI và phân tích lỗi CSI. |
| `csi-001` | [CSI • Snapshot and recovery](../facilitator/assets/exams/other/010/assessment.json) | Thêm | 3 | 1 | Hard | Cấp volume theo node, chụp snapshot và khôi phục dữ liệu sang PVC mới. |
| `operator-001` | [Operator & CRD • Certificate lifecycle](../facilitator/assets/exams/other/011/assessment.json) | Thêm | 3 | 1 | Hard | Dùng cert-manager để quan sát CRD, Issuer, Certificate và vòng tái cấp. |
| `gitops-001` | [GitOps • Argo CD reconciliation](../facilitator/assets/exams/other/009/assessment.json) | Thêm | 3 | 1 | Hard | AppProject giới hạn quyền, Application sync, selfHeal và prune bằng Argo CD Core. |
| `gitops-002` | [GitOps 02 • Argo CD tự quản lý, cert-manager và Keycloak](../facilitator/assets/exams/other/033/assessment.json) | Thêm | 4 | 1 | Medium | Kiểm tra Git trước khi triển khai. App of Apps, Certificate, OIDC và RBAC với dữ liệu mô phỏng. |

### Học và chấm bài trong Other

73 lab trong Other có 244 câu. Mỗi câu có tài liệu, bước tự kiểm tra và câu hỏi phỏng vấn để tự trả lời. Sau khi Verify đạt, mở phần giải thích để xem luồng xử lý. Điểm chỉ dựa trên tiêu chí kỹ thuật.

- Docker Q2 giữ cổng 8080, Q11 dùng 8081 để hai bài có thể chạy cùng lúc. Q13 dùng docker cp khi container đã thoát.
- Istio 04 cần Verify Q1 khi catalog đã chuyển sang 1-32. Bằng chứng được lưu theo UID namespace để có thể chấm lại sau khi Q2 đưa catalog về 1-31.
- Helm 01 cần giữ file good-revision.txt trước Q11. Sau Q12 có thể chấm lại Q8 khi trang checkout-v2 đã phục hồi.

### Other — ELK và Helm nâng cao

Sau Fluentd, học ELK 01 để hiểu mapping, rồi ELK 02 để nối output với Elasticsearch và Kibana. ELK 03 thu log toàn node. ELK 04 tách riêng Logstash để xem từng bản ghi trước khi gửi đi. ELK 05–08 tập trung vào điều tra sự cố, vòng đời dữ liệu và đối soát. Mỗi lab độc lập, làm Q1 đến Q3 theo thứ tự trong cùng lab.

Elastic dùng phiên bản 8.17.3 cho môi trường học nội bộ. Elasticsearch chạy một node, heap 512 MiB, giới hạn 1280 MiB. ELK 02 và 05 chạy thêm Kibana giới hạn 1536 MiB. Đây là giới hạn container, chưa tính k3d, Pod hệ thống, Fluentd và Docker. Nếu RAM thấp, bắt đầu bằng Helm hoặc ELK 04. Không đưa dữ liệu thật vào lab. Không mở Elasticsearch hoặc Kibana ra Internet.

- Trên ckad9999 chạy `cd /tmp/exam`, rồi `./api GET /_cluster/health`. Dùng `./api POST /index/_search @query.json` để gửi file. Các đường dẫn bắt đầu bằng `/api/` chuyển tới Kibana. ELK 04 dùng `./run.sh` thay cho helper này.
- Muốn xem Discover trong desktop CK-X, mở terminal thứ hai trên jumphost, chạy `kubectl -n logs port-forward --address=0.0.0.0 svc/kibana 5601:5601`. Trong trình duyệt của desktop CK-X vào `http://jumphost:5601`. Chỉ dùng trên mạng Compose riêng và dừng bằng Ctrl+C sau khi xem.
- ELK 07 dùng log sự cố mẫu để phân loại lỗi, ghi và replay trên Elasticsearch thật. ELK 08 dùng dữ liệu mẫu từ ba service. ELK 06 ép rollover để quan sát ngay, không chờ hết thời hạn lưu trữ.
- Helm 01 giữ Q1–Q3 kiểm tra CLI và kho chart. Từ Q4 trên jumphost, vào `/tmp/exam/checkout` và làm lần lượt trong namespace `shop`. Giữ cả hai release, Pod smoke và lịch sử. Mỗi câu có phần phỏng vấn tự trả lời và luồng xử lý sau Verify.
- Sau Helm 01, dùng Helm 3 trên jumphost theo thứ tự 02 → 03 → 04 → 05. Kiểm tra values, render, khóa dependency, đóng gói, triển khai rồi kiểm thử. Trong Helm 04, lệnh nâng cấp đầu tiên **phải thất bại** để kiểm chứng rollback. Giữ lịch sử release để Verify.

| ID | Lab | Nguồn | Câu | Worker | Độ khó | Thực hành |
|---|---|---|---:|---:|---|---|
| `elk-001` | [ELK 01 • Elasticsearch mapping & queries](../facilitator/assets/exams/elk/001/assessment.json) | Thêm | 3 | 1 | Medium | Báo cáo lỗi đếm cả 404 và sắp xếp thời gian xử lý theo chuỗi. Thiết kế lại kiểu dữ liệu trước khi nạp log. |
| `elk-002` | [ELK 02 • EFK • Fluentd to Kibana](../facilitator/assets/exams/elk/002/assessment.json) | Thêm | 3 | 1 | Hard | Fluentd phát cả INFO và ERROR nhưng Kibana trống. Lần theo đường đi từ tag tới index và data view. |
| `elk-003` | [ELK 03 • Filebeat • CRI logs on every node](../facilitator/assets/exams/elk/003/assessment.json) | Thêm | 3 | 1 | Hard | Ứng dụng chỉ ghi stdout. Thu log trên từng node mà không thêm sidecar vào mỗi Pod. |
| `elk-004` | [ELK 04 • Logstash • Grok, JSON and quarantine](../facilitator/assets/exams/elk/004/assessment.json) | Thêm | 3 | 1 | Hard | Cùng một input nhận access log, JSON và dòng hỏng. Phân luồng trước khi đưa dữ liệu vào index. |
| `elk-005` | [ELK 05 • Kibana • Discover, KQL & dashboard](../facilitator/assets/exams/elk/005/assessment.json) | Thêm | 3 | 1 | Hard | Đội trực cần một dashboard truy ra lỗi thanh toán thay vì tìm lại từ đầu mỗi ca. |
| `elk-006` | [ELK 06 • ILM • retention and rollover](../facilitator/assets/exams/elk/006/assessment.json) | Thêm | 3 | 1 | Hard | Log tăng liên tục. Ứng dụng phải ghi qua một alias cố định dù index thay đổi. |
| `elk-007` | [ELK 07 • Incident • mapping conflict and replay](../facilitator/assets/exams/elk/007/assessment.json) | Thêm | 3 | 1 | Hard | Buffer đầy sau đợt deploy. Phân loại lỗi retry được và lỗi dữ liệu, phục hồi log mà không ghi trùng. |
| `elk-008` | [ELK 08 • Microservices • correlate a failed checkout](../facilitator/assets/exams/elk/008/assessment.json) | Thêm | 3 | 1 | Hard | Gateway trả 500. Ghép log phản hồi từ ba service theo trace_id và tìm lỗi đầu tiên trong chuỗi. |
| `helm-002` | [Helm 02 • Chart contract • lint, render, promote](../facilitator/assets/exams/helm/002/assessment.json) | Thêm | 3 | 1 | Hard | Một override sai kiểu đã lọt vào bản production. Chặn lỗi ở bước render rồi triển khai cùng chart cho hai môi trường. |
| `helm-003` | [Helm 03 • Dependencies • lock, rebuild, package](../facilitator/assets/exams/helm/003/assessment.json) | Thêm | 3 | 1 | Hard | Pipeline CI phải tái tạo được cùng chart mà không tải dependency từ Internet. Tách cấu hình dùng chung khỏi chart ứng dụng. |
| `helm-004` | [Helm 04 • Release recovery • atomic rollback & tests](../facilitator/assets/exams/helm/004/assessment.json) | Thêm | 3 | 1 | Hard | Một bản nâng cấp deploy được nhưng readiness luôn lỗi. Đọc lịch sử để chứng minh rollback, sửa cấu hình và tạo kiểm thử HTTP sau triển khai. |
| `helm-005` | [Helm 05 • Helm + Argo CD • GitOps delivery](../facilitator/assets/exams/helm/005/assessment.json) | Thêm | 3 | 1 | Hard | Triển khai qua Git, quan sát drift và rollback bằng revert. |

**Helm 05** dùng Argo CD Core và Git nội bộ tạm thời. Repo nằm trong `/tmp/exam/repo`. Chạy `./publish.sh` từ `/tmp/exam` để gửi commit main vào Pod source và yêu cầu Argo CD refresh. AppProject giới hạn nguồn, đích và loại tài nguyên. Repo-server đọc chart và values từ Git, gọi Helm template rồi trả manifest cho Application controller. Controller so sánh với trạng thái thật và đồng bộ qua Kubernetes API. Thử scale tay để quan sát self-heal. Muốn thay đổi lâu dài, tạo commit mới trong Git.

Sau khi Verify đạt từng câu trong 12 lab mới, mục **Luồng hoạt động** hiện sơ đồ và giải thích riêng cho câu đó. Có thể thu gọn hoặc mở lại khi xem câu đã đạt.

<a id="onprem"></a>

### Other — Linux và Kubernetes on-prem

Nếu lâu rồi chưa ôn mạng, bắt đầu với [12 bài ôn mạng Linux và Kubernetes](network-labs.md). Bốn buổi đi từ subnet, ARP và socket tới DNS, Service và NetworkPolicy, sau đó dùng lại On-prem 06 và 07 để điều tra sự cố.

[Sổ tay kiến thức và nguồn chính thức cho 36 câu](onprem-knowledge.md) có thể đọc khi chưa mở phiên. Trong giao diện, mở **Kiến thức nền và tài liệu chính thức** ngay dưới đề để xem cơ chế, ví dụ và cách đọc bằng chứng của câu hiện tại.

Mở **Start Practice → Other → On-prem 01**. Mỗi lab độc lập, có 3 câu theo thứ tự và tổng 100 điểm. Vào `ckad9999`, chạy `cd /tmp/exam` và đọc `README.md`. Nếu đề yêu cầu `qN.txt`, mỗi dòng ghi một cặp `key=value` đúng chữ hoa, chữ thường, không có khoảng trắng quanh dấu bằng. Giữ file, workload và lịch sử đến cuối lab.

| Lab | Worker | Sự cố và bằng chứng cần thu |
|---|---:|---|
| [On-prem 01](../facilitator/assets/exams/onprem/001/assessment.json) | 1 | Phân tích load, I/O, swap và CPU throttling từ hai mẫu. So sánh namespace thật, gửi signal cho PID 1 và kiểm tra log. |
| [On-prem 02](../facilitator/assets/exams/onprem/002/assessment.json) | 1 | Đọc journal hai lần boot, sửa drop-in systemd mẫu, truy lỗi TLS do lệch giờ, kiểm tra sudo và kế hoạch vá kernel. |
| [On-prem 03](../facilitator/assets/exams/onprem/003/assessment.json) | 1 | Lần theo partition, LVM, inode và fstab mẫu. Sửa UID, GID và quyền truy cập file thật. |
| [On-prem 04](../facilitator/assets/exams/onprem/004/assessment.json) | 1 | Sửa image pull, dùng crictl nối Pod UID với sandbox và container. Phân biệt CNI, OOM và eviction trên hồ sơ cũ. |
| [On-prem 05](../facilitator/assets/exams/onprem/005/assessment.json) | 1 | Tìm lỗi admission và lỗi cấu hình. Sửa CronJob, tạo Job mới, kiểm tra ownerReference và kết quả đối soát. |
| [On-prem 06](../facilitator/assets/exams/onprem/006/assessment.json) | 1 | Đọc hồ sơ DC mô phỏng, tính subnet, route và MTU. Xác định chủ VIP, NodePort, VLAN, bond và ACL. |
| [On-prem 07](../facilitator/assets/exams/onprem/007/assessment.json) | 1 | Sửa Service, Ingress và NetworkPolicy. So sánh HTTP qua Traefik với kết nối trực tiếp bị chặn. |
| [On-prem 08](../facilitator/assets/exams/onprem/008/assessment.json) | 1 | Phục hồi file từ StatefulSet sang PVC thứ hai, so checksum. Đọc hồ sơ CSI và tính cửa sổ mất dữ liệu. |
| [On-prem 09](../facilitator/assets/exams/onprem/009/assessment.json) | 2 | Xử lý Pending, taint, anti-affinity và ba probe. Tính HPA từ số liệu mẫu, đối chiếu với sức chứa thật. |
| [On-prem 10](../facilitator/assets/exams/onprem/010/assessment.json) | 2 | Bảo trì worker có PDB và DaemonSet. Drain có lọc, đối chiếu UID trước và sau, kiểm tra node rồi uncordon. |
| [On-prem 11](../facilitator/assets/exams/onprem/011/assessment.json) | 1 | Tính quorum và phân tích chứng chỉ từ hồ sơ HA. Snapshot và restore etcd thật trong hai Pod riêng. |
| [On-prem 12](../facilitator/assets/exams/onprem/012/assessment.json) | 1 | Xử lý sự cố checkout từ DNS đến quyền file. Lưu log trước rollback rồi đối chiếu HTTP body từng byte. |

**Cách luyện điều tra** — Đọc đường đi ngay trên đề. Trước khi sửa, ghi một giả thuyết và một quan sát có thể bác bỏ nó. Mở **Điều tra từng bước** khi cần, bấm lệnh để sao chép, rồi đối chiếu kết quả với hướng dẫn bên dưới lệnh. Sau khi sửa, lặp lại request ban đầu từ cùng client. Verify chỉ chấm bằng chứng và trạng thái ghi trong từng câu. Tự trả lời câu hỏi mở, rồi đối chiếu với **Luồng hoạt động** sau khi đạt.

Ví dụ trong On-prem 12, nếu client ban đầu không kết nối được rồi nhận 403 sau khi sửa Service, hãy ghi lại hai lần gọi và thời điểm. Xem log cả hai Pod để tìm request tương ứng. Chỉ khi thấy lỗi mở file trên đúng backend mới chuyển sang kiểm tra UID và quyền truy cập. Sau rollback, đối chiếu cả nội dung trả về để xác nhận người dùng nhận đúng trang.

| Câu hỏi khi trực | Lệnh nên luyện trên máy Linux tương ứng |
|---|---|
| CPU bận hay tác vụ chờ I/O? | `top -b -n1`, `ps -eo pid,stat,wchan:24,comm`, `free -m`, `vmstat 1 5`, `cat /proc/1/cgroup` |
| Lần boot nào bắt đầu lỗi? | `systemctl cat kubelet`, `systemctl list-dependencies kubelet`, `journalctl -b -1 -u kubelet`, `journalctl -b -k`, `dmesg -T` |
| File thuộc ổ nào, hết block hay inode? | `lsblk -f`, `findmnt -T /srv/orders`, `df -h`, `df -i`, `pvs`, `vgs`, `lvs`, `stat` |
| Tắc ở DNS, đường đi hay socket? | `getent hosts orders.dc.test`, `ip -br a`, `ip -d link`, `ip route get 10.244.4.10`, `ss -lntp` |
| Node có đủ điều kiện nhận tải? | `ssh -G ops-w2`, `sudo -l`, `uname -r`, `timedatectl`, `chronyc tracking`, `kubectl describe node` |

Node k3d chạy trong container. Với bài mô phỏng, đọc output đã cấp trong thư mục lab. Các thao tác boot, LVM, thay kernel, thay thành viên HA và nâng cấp cluster được phân tích trên hồ sơ hoặc trong lời giải. Không chạy các lệnh quản trị đó lên máy cá nhân. On-prem 11 dùng chung PVC cho hai thư mục dữ liệu riêng, chỉ nhằm diễn tập khôi phục. Không dùng bản sao này để bảo vệ cluster thật.

**Học tiếp** — Dùng `hpa-001` để thử tải, `csi-001` để thực hành VolumeSnapshot và `packets-001` để xem NAT. Đối chiếu [crictl](https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/), [mạng k3s](https://docs.k3s.io/networking/networking-services), [drain node](https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/) và [phục hồi etcd](https://etcd.io/docs/v3.5/op-guide/recovery/).

## Ghi chú từ các bài đã làm

### Core Concepts

| Câu | Điểm cần nhớ khi làm lại |
|---|---|
| Q1 | Kiểm tra cả tên Pod, image, namespace và trạng thái bằng `kubectl -n app-team1 get pods -o wide`. |
| Q2 | Lab kiểm tra manifest `/etc/kubernetes/manifests/static-web.yaml` bằng dry-run. Bài này không chứng minh kubelet trên một node kubeadm đã chạy static Pod. |
| Q3 | `provisioner` thuộc StorageClass. Claim chọn class bằng `spec.storageClassName`. Với `no-provisioner`, Pending có thể đúng khi chưa có PV phù hợp. |
| Q4 | BusyBox và Fluentd cùng mount một emptyDir. Đường dẫn Fluentd theo dõi phải khớp vị trí file bên trong container Fluentd. |
| Q5 | Role định nghĩa quyền. RoleBinding trong namespace đích có thể tham chiếu Role cùng namespace hoặc ClusterRole. Thử cả get/list được phép và delete bị từ chối. |
| Q6 | Port 3306 là cổng đích. Một phần tử from chứa cả namespaceSelector và podSelector yêu cầu đồng thời hai điều kiện. Hai phần tử độc lập tạo hai cách được phép. |
| Q7 | Dùng `app=web-app` nhất quán. Anti-affinity mềm theo hostname ưu tiên phân tán. Ba Pod chia 2/1 chưa chứng minh selector đúng. |
| Q8 | Dùng đúng image `nginx`, requests 100m/128Mi, limits 200m/256Mi. Verify yêu cầu 0 restart. Sửa image trên Pod đã chạy có thể tăng bộ đếm. |
| Q9 | Kiểm tra key trong ConfigMap và đọc chính file mà ứng dụng thấy sau khi mount. |
| Q10 | Readiness ảnh hưởng khả năng nhận traffic. Liveness thất bại đủ số lần sẽ khiến kubelet dừng container và áp dụng chính sách restart. |

### Fluentd và Native Sidecars

Trong lab Fluentd, ba Deployment `read`, `filter`, `ship` có writer riêng. Chỉ `ship` chuyển log qua mạng đến `sink`. Chạy các lệnh sau **trong lab Fluentd** để phân biệt ba điểm kiểm tra của Q1.

```bash
kubectl -n orders exec deploy/read -c writer -- tail -n 2 /logs/events.log
kubectl -n orders exec deploy/read -c read -- tail -n 2 /logs/events.log
kubectl -n orders logs deploy/read -c read --tail=10
```

Hai lệnh đầu cho thấy hai container đọc được cùng file. Lệnh cuối cần có `orders.app` và bản ghi `cart-42`. Ở Q2, writer vẫn ghi INFO và ERROR nhưng filter chỉ xuất ERROR. Ở Q3, dùng `host sink` và port 24224. Verify kiểm tra chuỗi tên Service. Dùng IP trực tiếp từng truyền log thành công nhưng mất điểm phần cấu hình. Nếu đổi namespace nguồn, có thể dùng `sink.orders` trong cluster này. Kiểm tra thêm quyền DNS và traffic nếu có NetworkPolicy.

Trong lab Native Sidecars, `helper` nằm trong `initContainers` và có `restartPolicy: Always` viết đúng hoa thường. Q1 giữ helper chạy để nginx đọc trang từ volume dùng chung. Q2 dùng startupProbe để chờ helper phục vụ được HTTP. Q3 giữ `restartPolicy: Never` ở cấp Pod của Job. Khi app kết thúc thành công, kubelet dừng native sidecar để Job có thể Complete. Job Complete chưa chứng minh mọi log cuối đã gửi thành công.

<a id="giu-phien"></a>

## Giữ phiên và giải phóng RAM

**Tạm nghỉ** — Lưu file trong editor. Nếu cần giữ lâu dài, sao chép bài làm ra ngoài container trước khi dừng. Chạy trong WSL tại thư mục repo, không chạy trong terminal đề bài.

```bash
cd ~/project/CK-X
docker compose stop
docker compose ps -a
```

**Học tiếp** — Khi các container cũ còn tồn tại, mở Docker rồi chạy trong WSL.

```bash
cd ~/project/CK-X
docker compose start
docker compose ps
curl -sS http://localhost:30080/facilitator/api/v1/exams/current | jq '{id,status,lab:.info.assetPath}'
```

Trở lại [trang chủ](http://localhost:30080/) để tiếp tục phiên. Nếu API trả HTTP 404 với thông báo `No current exam is active`, CK-X không có phiên đang mở. Kiểm tra điểm trong dropdown trước khi bắt đầu lab khác.

| Hành động | Điều cần biết |
|---|---|
| F5 hoặc đóng tab | Phiên nằm trên server. Lưu nội dung editor trước khi rời trang. |
| `docker compose stop` rồi `start` | Dừng tiến trình để trả RAM và dùng lại container cũ. Pod và container bên trong có thể restart. Kiểm tra lại điều kiện Verify phụ thuộc số lần restart hoặc Events. |
| `docker compose pause` | Đóng băng tiến trình, không phù hợp nếu mục tiêu là trả RAM. |
| Kết thúc phiên | CK-X dọn cluster, asset tạm và dữ liệu từng câu của phiên. Điểm cao nhất đã lưu nằm riêng. |
| `docker compose down`, tạo lại container hoặc dọn volume | Có thể mất khả năng nối lại phiên cũ, kể cả khi một số volume vẫn tồn tại. Tránh dùng để tạm nghỉ. |

**Sao chép file ra WSL** — Ví dụ khi đang làm Fluentd, thay tên file cho phù hợp và chỉ sao chép bài làm của mình. Tránh lưu Secret, kubeconfig hoặc khóa riêng vào Git.

```bash
mkdir -p ~/ckx-notes/fluentd
docker compose cp jumphost:/tmp/exam/ship.conf ~/ckx-notes/fluentd/ship.conf
```

### Dữ liệu được lưu ở đâu?

- Practice ẩn đồng hồ đếm ngược. Một số file danh mục vẫn có trường thời lượng cũ. Redis lưu phiên với TTL mặc định 3.600.000 giây, khoảng 41,7 ngày kể từ lúc ghi key. Việc dừng máy không đóng băng thời hạn này.
- Redis bật AOF. `current-exam-id` trỏ tới phiên hiện tại. `exam:checks:<id>` lưu Verify theo câu và theo thời hạn của thông tin phiên. `practice:best-scores` lưu điểm cao nhất theo ID lab trên cùng instance, không có TTL riêng. Chưa tách điểm theo tài khoản.
- Giao diện ghi nhớ chiều rộng khung đề trong localStorage của trình duyệt qua `examPanelWidth`. Kéo thanh chia để chỉnh, nhấp đúp để về 30%. Phần Chi tiết Verify mặc định thu gọn.
- Redis và Docker bên trong `kind-cluster` giữ những dữ liệu khác nhau. Có điểm cũ chưa có nghĩa là phục hồi được cluster cũ. Việc bật AOF không thay thế bản sao lưu.

Đọc TTL và bảng điểm hiện tại từ thư mục repo.

```bash
docker compose exec -T redis redis-cli TTL current-exam-id
docker compose exec -T redis redis-cli ZREVRANGE practice:best-scores 0 -1 WITHSCORES
```

<a id="xu-ly-loi"></a>

## Xử lý lỗi thường gặp

**1. Trang mở không được hoặc Nginx báo 502**

```bash
docker compose ps -a
docker compose logs --tail 50 nginx webapp facilitator
```

Nếu backend vừa khởi động, đợi healthcheck. Nếu webapp hoặc facilitator đã đổi IP và Nginx vẫn dùng địa chỉ cũ, kiểm tra cấu hình rồi reload.

```bash
docker compose exec -T nginx nginx -t && docker compose exec -T nginx nginx -s reload
```

**2. Phiên kéo dài ở PREPARING**

```bash
docker compose logs --tail 60 facilitator jumphost
docker exec kind-cluster k3d cluster list
docker exec kind-cluster docker ps -a --format '{{.Names}} {{.Status}}'
```

Xác định đang chờ cluster, tải image hay chạy setup. Trong lab, nếu kubectl đã kết nối được, xem `kubectl get pods -A` và `kubectl get events -A --sort-by=.lastTimestamp`. Trạng thái READY của phiên có thể xuất hiện trước khi image tải xong. Một số lỗi như `ship` CrashLoopBackOff ở Fluentd Q3 là tình huống được dựng sẵn.

**3. Kubectl báo ServiceUnavailable hoặc 503 sau khi bật máy**

Chỉ kiểm tra node khi đang có lab. Trong terminal của lab, dùng `kubectl get --raw=/readyz` và `kubectl get nodes -o wide`. Nếu API chưa sẵn sàng, xem từ WSL.

```bash
docker exec kind-cluster docker logs --tail 150 k3d-cluster-server-0 2>&1 | grep -Ei 'fatal|node ip|not ready'
docker exec kind-cluster docker network inspect k3d-cluster --format '{{range .Containers}}{{println .Name .IPv4Address}}{{end}}'
docker exec kind-cluster cat /var/lib/ckx-cluster-addresses
```

Từng xảy ra lỗi `failed to find interface with specified node ip` khi Docker cấp đổi IP giữa server và agent. Script [cluster-addresses](../kind-cluster/scripts/cluster-addresses) lưu thứ tự cấp IP sau khi tạo cluster. Khi khởi động lại, script đối chiếu network và ID container, thử khởi động lại các container gốc theo thứ tự cũ khi có sai khác và kiểm tra kết quả. Không giả định IP của phiên trước áp dụng cho phiên mới.

Nếu thấy `Could not restore k3d addresses`, giữ nguyên phiên để đối chiếu trạng thái và log. Cơ chế từng được thử bằng mạng Docker riêng. Chưa xác nhận mọi tình huống tắt máy đột ngột.

**4. Verify không đạt dù Pod Running**

Đọc Chi tiết, đối chiếu namespace, tên, tag image, chữ hoa thường, selector, cổng và số restart. Xem cấu hình đã mount trong Pod rồi kiểm tra đầu ra thực tế. Với bài dùng cửa sổ log hoặc metrics, đợi bản ghi mới. Không gửi toàn bộ log chứa token hoặc kubeconfig khi nhờ hỗ trợ.

<a id="ma-nguon"></a>

## Kiến trúc và nơi sửa nội dung

| Thành phần | Vai trò và mã nguồn |
|---|---|
| nginx, webapp | Cổng 30080, [chọn lab và điểm](../app/public/js/index.js), [giao diện làm bài](../app/public/js/exam.js), [nội dung và tài liệu từng câu](../app/public/js/components/question-service.js), [thanh chia](../app/public/js/panel-resizer.js). |
| facilitator | [API lab](../facilitator/src/controllers/assessmentController.js), [vòng đời phiên](../facilitator/src/services/examService.js), [chấm qua SSH](../facilitator/src/services/jumphostService.js). |
| redis | [Quản lý trạng thái, thời hạn và điểm](../facilitator/src/utils/redisClient.js). |
| jumphost | Terminal bài tập và [script chuẩn bị phiên](../jumphost/scripts/prepare-exam-env.sh). Các script Verify chạy trong môi trường này. |
| k8s-api-server | Container `kind-cluster` chạy Docker bên trong. [Script tạo cluster](../kind-cluster/scripts/env-setup) dùng k3d và K3s. Cấu hình Compose đặt giới hạn 2 CPU, 4G cho dịch vụ này. |
| remote-desktop, remote-terminal | Desktop Linux và truy cập terminal. Xem cấu hình cả 8 dịch vụ trong [docker-compose.yaml](../docker-compose.yaml). |

Đọc [labs.json](../facilitator/assets/exams/labs.json) để tìm đúng `assetPath`, ví dụ `assets/exams/other/007` tương ứng với Fluentd. Đường dẫn tương đối tính từ `facilitator/`.

| File trong một lab | Vai trò |
|---|---|
| [config.json](../facilitator/assets/exams/other/007/config.json) | ID, số worker, file đề, Learning flow. |
| [assessment.json](../facilitator/assets/exams/other/007/assessment.json) | Câu hỏi, namespace, tiêu chí, trọng số, tên script. |
| [scripts/setup](../facilitator/assets/exams/other/007/scripts/setup) | Tạo tài nguyên và lỗi mẫu khi mở phiên. |
| [scripts/validation](../facilitator/assets/exams/other/007/scripts/validation) | Kiểm tra trạng thái hoặc hành vi của bài. |
| [answers.md](../facilitator/assets/exams/other/007/answers.md) | Đáp án tham khảo sau khi tự làm. |

Khi sửa lab, đối chiếu cả năm phần. [Entrypoint của facilitator](../facilitator/entrypoint.sh) chép thư mục shared của từng nhóm (nếu có) vào scripts rồi đóng gói thành `assets.tar.gz`. Jumphost tải archive lúc chuẩn bị phiên. Sửa file nguồn không tự cập nhật script đã giải nén trong phiên đang chạy. Một số thay đổi trước đây đã được chép trực tiếp vào container. Khi cài mới, build từ đúng workspace để có đủ file mới, kể cả file chưa commit. Xem [hướng dẫn thêm lab](how-to-add-new-labs.md).

### Kiểm tra nhanh bằng API

Chạy trong WSL có curl và jq. Đường dẫn `assements` giữ nguyên cách viết trong router hiện tại.

```bash
api=http://localhost:30080/facilitator/api/v1
curl -fsS "$api/assements/" | jq 'length'
curl -fsS "$api/assements/" | jq '.[] | select(.bestScore != null) | [.id,.bestScore]'
curl -sS "$api/exams/current" | jq '{id,status,lab:.info.assetPath,message}'
```

### Giới hạn cần nhớ

- Các con số trong danh mục cho biết tài nguyên đã đăng ký và tiêu chí có trong repo. Chưa chạy trọn 342 câu trên cluster thật. Lab dùng chart, CRD hoặc image bên ngoài có thể phụ thuộc mạng và phiên bản.
- `dataplane-001` đọc trace, không cài Cilium. `pressure-001` dùng số liệu sự cố mẫu cùng workload thật. `control-001` Q3 và `runtime-001` Q3 dùng hồ sơ mô phỏng. `csi-001` dùng hostpath để học snapshot nội bộ.
- Docker Q5 kiểm tra file bằng `dockerd --validate`. Q16 mô phỏng lệnh Docker Content Trust. Với bài cần daemon thật, kiểm tra `docker info` trong terminal lab trước. Đã từng gặp tình trạng daemon trên jumphost không phản hồi dù Docker bên trong `kind-cluster` vẫn hoạt động.
- K3s phục vụ thực hành thao tác và xử lý lỗi. Môi trường hiện tại không bao phủ toàn bộ vận hành kubeadm, HA control plane hoặc điều kiện thi chính thức.
