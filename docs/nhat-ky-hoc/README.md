# Nhật ký học DevOps

**Đang ôn · [Phỏng vấn kiến trúc Kubernetes](kubernetes/phong-van-kien-truc.md)** — Câu 13, [kube-proxy và đường đi của gói SYN](kubernetes/kube-proxy.md). Câu 01 về Deployment tạm gác, chưa chấm.

**Lab đang làm dở · [Network 07 — TLS, SNI và CA](network/network-007.md)**

Lần ghi nhận ngày **27/12/2026**, Q1 đã đạt **25/25**. Mình đã giải thích được SNI đến ở ClientHello. Điểm đang ôn là vì sao kết nối được TCP, thậm chí có dòng `Finished`, mà curl vẫn chưa gửi HTTP GET.

**Lần tới** — Dùng admin làm đối chứng với checkout, xem access log rồi hoàn thành Q2. Còn sáu câu tình huống Ingress ở cuối trang Network 07. Giữ nguyên proxy cho đến Q3.

**Chủ đề mới · 28/12** — [Argo CD tự quản lý](gitops/argo-cd-tu-quan-ly.md) → [cert-manager cấp chứng chỉ](kubernetes/cert-manager.md) → [Keycloak cho Argo CD](gitops/argo-cd-keycloak.md). Khi xong Network 07, vào **Other → [GitOps 02](../../facilitator/assets/exams/other/033/assessment.json)** để thực hành bốn câu trên Git cục bộ với dữ liệu mô phỏng.

## Tìm lại theo câu mình từng hỏi

### Network

| Bài | Câu hỏi để nhớ lại | Mốc đã ghi |
|---|---|---|
| [02 · Subnet, gateway, ARP](network/network-002.md) | Echo Request từ C tới được A, vì sao ping vẫn timeout? | Q1 từ 0 lên 25/25, đã đọc hai lần bắt gói Q2 |
| [04 · Socket và TCP](network/network-004.md) | Có cộng LEN vào SEQ và ACK không? | Sáu câu socket, tự kể lại handshake |
| [05 · DNS, NSS, TTL](network/network-005.md) | Dig đúng mà curl vẫn sai, có phải chờ 24 giờ? | Đã đổi cách hiểu về hosts, có bài thử TTL |
| [07 · TLS, SNI và CA](network/network-007.md) | Nginx biết domain, path và method từ lúc nào? | Q1 đạt 25/25, đang học Q2 |

### Linux và lưu trữ

| Bài | Câu hỏi để nhớ lại | Mốc đã ghi |
|---|---|---|
| [On-prem 01 · Load và cgroup](linux/onprem-001.md) | CPU rảnh sao vẫn throttle? Hai dòng vmstat có cộng lại không? | Hai lượt phân tích load và output thật của reader, witness |
| [Linux 01 · Zombie](linux/linux-001.md) | Worker đã thoát sao còn PID? | Đã đọc cây tiến trình, còn bài tình huống |
| [Linux 02 · RAM, swap và OOM](linux/linux-002.md) | Swap dùng nhiều có phải thrashing? | Năm câu trả lời cũ và bộ số liệu mới |
| [Linux 03 · Inode, FD và hard link](linux/linux-003.md) | Tạo lại file cùng tên thì Java ghi vào đâu? | Đã trả lời sáu câu, còn bài hai FD và hai tên |
| [LVM và mount](linux/lvm.md) | VG còn chỗ, sao MySQL vẫn hết dung lượng? | Đã học luồng, còn bảy câu giả định |

### Kubernetes, Docker và GitOps

| Chủ đề | Câu hỏi để nhớ lại |
|---|---|
| [Phỏng vấn kiến trúc Kubernetes](kubernetes/phong-van-kien-truc.md) | Mình tự giải thích được đến đâu, còn cần gợi ý gì và đã kiểm chứng ở lab nào? |
| [kube-proxy và ClusterIP](kubernetes/kube-proxy.md) | Ai viết quy tắc chuyển tiếp và ai đổi IP đích của gói SYN? |
| [Requests, limits và eviction](kubernetes/tai-nguyen.md) | Scheduler xếp được 10 Pod, có chắc chúng đều đủ RAM không? |
| [Pod và runtime](kubernetes/pod-va-runtime.md) | Cùng localhost mà khác PID được không? Runc thoát rồi ai quản lý container? |
| [Argo CD và HPA](gitops/argo-cd-hpa.md) | Git ghi 3, live là 10. Sau khi sync image thì giữ số nào? |
| [Argo CD tự quản lý và App of Apps](gitops/argo-cd-tu-quan-ly.md) | Thấy hai Application có nghĩa là chạy hai bộ Argo CD không? |
| [cert-manager](kubernetes/cert-manager.md) | Ai xin cấp, lưu và nạp lại chứng chỉ cho argocd.shop.test? |
| [Keycloak, OIDC và Argo CD RBAC](gitops/argo-cd-keycloak.md) | Tại sao đăng nhập được nhưng không thể bấm Sync? |

### Logging

| Bài | Câu hỏi để nhớ lại |
|---|---|
| [ELK 01 · Elasticsearch](elk/elk-001.md) | Khi nào dùng ID tự sinh, event ID hay user ID? |
| [ELK 02 · Fluentd và Kibana](elk/elk-002.md) | Elasticsearch có dữ liệu mà Discover trống thì kiểm tra gì? Phiên cũ đạt 100/100, Q2 có trợ giúp trực tiếp. |
| [ELK 03 · Filebeat](elk/elk-003.md) | Sao phải mount cả đích symlink? Mất registry có khôi phục log được không? |
| [ELK 04 · Logstash](elk/elk-004.md) | Grok và JSON xử lý khác gì filter Fluentd? |

## Dòng thời gian

- **23/12/2026** · Bắt đầu On-prem 01. Từ cách đọc load, chuyển sang RAM, swap, requests, limits rồi tự lấy dữ liệu cgroup và namespace từ Pod.
- **24/12** · Đi sâu từ `docker run` đến containerd, shim, runc và kernel. Muốn đọc tiếp trên máy khác mà vẫn giữ ngữ cảnh.
- **25/12** · Luyện replay document và truy vấn 5xx, ôn phỏng vấn Kubernetes, xử lý lần Verify Fluentd chưa đạt rồi nối Kibana với index.
- **26/12** · Gỡ lỗi manifest Filebeat, so sánh Logstash và Fluentd, luyện các tình huống Argo CD với HPA rồi quay sang subnet.
- **27/12** · Tự đọc ARP và SYN, kể lại TCP handshake, lần theo DNS. Học tiếp process, RAM, file bị xóa, LVM và TLS.
- **28/12** · Muốn học thêm cách vận hành Argo CD, từ lúc cài đến khi đăng nhập. Ba ghi chú mới là bài để học tiếp, chưa ghi nhận đã thực hành.
- **28/12** · Bắt đầu phỏng vấn K8s trong chat. Mình trả lời trước, sau đó mới đối chiếu với lý thuyết và bằng chứng từ lab.

[Chuyện bên lề · noVNC, terminal, tài liệu offline và cách tiếp tục phiên học](ck-x/cong-cu.md)

## Cách đọc và ghi tiếp

“Mình” trong Nhật ký là người học. Cột trả lời ban đầu giữ cả dự đoán sai hoặc chỗ chưa biết. Phần đối chiếu ghi cách giải thích sau trao đổi. Điểm Verify, số PID, tên Pod và log thuộc lần quan sát được ghi trong bài. Các câu luyện không tự tính là câu đã làm trên CK-X.

Khi học lại, thêm một mục **ngày · lượt mới · câu hoặc bước đang làm** trong đúng file. Ghi câu mình hỏi, câu mình thử trả lời, điều được giữ hoặc sửa, bằng chứng và bước tiếp theo. Nếu chưa trả lời thì đánh dấu đang mở. Khi đổi chủ đề, sửa phần đang học trên đầu trang.

Nhật ký này tóm tắt phần học trong cuộc trò chuyện, không chứa bản chép nguyên văn, thông tin đăng nhập hoặc khóa riêng. Các liên kết đề bài dùng đường dẫn tương đối từ repo CK-X.
