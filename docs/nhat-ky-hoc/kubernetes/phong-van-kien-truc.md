# Phỏng vấn kiến trúc Kubernetes

[← Nhật ký học](../README.md)

**Mục tiêu của mình** — Tự kể được một ứng dụng đi từ manifest đến lúc phục vụ request. Nếu một thành phần ngừng hoạt động, mình giải thích được bước nào bị ảnh hưởng, bước nào vẫn chạy và kiểm tra bằng cách nào.

## Đang ở đâu?

**Câu 13 · Lượt 1 · Chờ trả lời** — [kube-proxy và ClusterIP](kube-proxy.md). Giả sử kube-proxy trên node của frontend vừa dừng, quy tắc iptables còn nguyên và các backend vẫn Ready. Một kết nối TCP mới tới ClusterIP có thành công không? Giải thích theo đường đi của gói SYN.

**Câu 01 · Tạm gác, chưa chấm** — Giữ lại để quay lại sau.

> Cluster có hai worker node khỏe mạnh. Namespace `shop` đã tồn tại. Mình chạy `kubectl apply -f checkout.yaml` lần đầu. File chỉ khai báo một Deployment tên `checkout` với `replicas: 3`. Terminal báo `deployment.apps/checkout created`. Một lúc sau, cả ba Pod đều Ready.
>
> Từ lúc nhấn Enter đến lúc ba Pod Ready, chuyện gì đã xảy ra trong cluster? Hãy kể theo trình tự, nêu ai làm gì và ai nhận ra đã đến lượt mình.

Mình trả lời tự nhiên trong chat. Đoạn nào chưa chắc thì nói rõ. Nếu mình chưa nối được hai bước, lượt tiếp theo sẽ hỏi riêng chỗ đó. Khi đã kể được, thử đổi một điều kiện để xem mình có dự đoán được kết quả không.

## Cách đánh giá

| Mức | Bằng chứng từ câu trả lời của mình |
|---|---|
| — | Chưa có câu trả lời để đánh giá. |
| 0 · Cần học lại | Chưa giải thích được cơ chế chính hoặc đang gán nhầm trách nhiệm cốt lõi. |
| 1 · Nắm từng phần | Nêu đúng một số vai trò nhưng còn đứt đoạn khi giải thích nguyên nhân và thứ tự. |
| 2 · Tự giải thích | Kể đúng luồng bằng lời của mình, phân biệt được trách nhiệm và tín hiệu nối các bước. |
| 3 · Vận dụng | Tự giải thích được luồng, dự đoán đúng khi đổi điều kiện và chọn được bằng chứng để kiểm tra dự đoán. |

Mỗi lượt đánh giá những phần đã hỏi. Ghi rõ điều mình tự nói được và điều chỉ làm được sau gợi ý. Khi ôn lại, giữ cả nhận định trước và sau. Mốc **thành thạo** cho một chủ đề là đạt mức 3 rồi vẫn giải thích được ở lần hỏi sau với tình huống mới, không xem lại lời giải.

## Bản đồ phỏng vấn

Đây là các câu gốc. Thứ tự có thể thay đổi theo câu trả lời và lab mình đang làm. Cột cuối là nơi có thể thực hành, không biểu thị đã hoàn thành lab.

| Mã | Chủ đề và câu hỏi gốc | Mức | Lab có thể liên hệ |
|---|---|---|---|
| 01 | **Toàn cảnh** · Từ một Deployment đến ba Pod Ready diễn ra thế nào? | — | [Control 01 · Q1](../../../facilitator/assets/exams/other/021/assessment.json) |
| 02 | **API server** · Lệnh dùng danh tính nào? Vì sao cùng một manifest, có người được tạo, có người nhận Forbidden? | — | [RBAC 01](../../../facilitator/assets/exams/other/013/assessment.json), [Admission 01](../../../facilitator/assets/exams/other/014/assessment.json) |
| 03 | **etcd và tính sẵn sàng** · Hai API server còn phản hồi thì đã đủ kết luận cluster ghi được thay đổi chưa? | — | [On-prem 11 · Q1](../../../facilitator/assets/exams/onprem/011/assessment.json) |
| 04 | **Controller, watch và reconcile** · Nếu bỏ lỡ một sự kiện xóa Pod, hệ thống còn có thể phát hiện đang thiếu Pod không? | — | [Control 01 · Q2–Q3](../../../facilitator/assets/exams/other/021/assessment.json) |
| 05 | **Deployment, ReplicaSet và ownership** · Xóa một Pod khác gì đổi image? Làm sao lần từ một Pod về đối tượng quản lý nó? | — | [GC 01](../../../facilitator/assets/exams/other/022/assessment.json), [CKA 04 · Q1](../../../facilitator/assets/exams/cka/004/assessment.json) |
| 06 | **Scheduler** · Node còn nhàn mà Pod vẫn Pending. Kiểm tra requests, taint, affinity và topology theo thứ tự nào? | — | [Placement 01](../../../facilitator/assets/exams/other/019/assessment.json), [On-prem 09 · Q1](../../../facilitator/assets/exams/onprem/009/assessment.json) |
| 07 | **Kubelet, CRI và runtime** · Pod đã có node nhưng chưa chạy. Làm sao phân biệt lỗi kéo image, tạo sandbox và khởi động process? | — | [On-prem 04](../../../facilitator/assets/exams/onprem/004/assessment.json), [Runtime 01](../../../facilitator/assets/exams/other/023/assessment.json) |
| 08 | **Pod và Linux** · Hai container chung Pod dùng localhost được, nhưng có nhìn thấy cùng process và chịu cùng hạn mức RAM không? | — | [On-prem 01 · Q2](../linux/onprem-001.md) |
| 09 | **Vòng đời và probe** · Vì sao Pod Running nhưng chưa Ready? Điều gì khiến container restart hoặc cả Pod bị thay thế? | — | [CKA 01 · Q10](../../../facilitator/assets/exams/cka/001/assessment.json), [CKA 03 · Q3](../../../facilitator/assets/exams/cka/003/assessment.json) |
| 10 | **Loại workload** · Nếu thay checkout bằng collector trên mỗi node, cơ sở dữ liệu hoặc tác vụ chạy theo giờ, chọn controller nào? | — | [Filebeat](../elk/elk-003.md), [On-prem 05](../../../facilitator/assets/exams/onprem/005/assessment.json), [DNS 01](../../../facilitator/assets/exams/other/031/assessment.json) |
| 11 | **Cấu hình và danh tính** · Khi đổi ConfigMap hoặc Secret, process đang chạy sẽ nhìn thấy thay đổi lúc nào? Pod gọi API với quyền của ai? | — | [CKA 01 · Q5 và Q9](../../../facilitator/assets/exams/cka/001/assessment.json), [CKA 04 · Q2](../../../facilitator/assets/exams/cka/004/assessment.json) |
| 12 | **CNI và NetworkPolicy** · Hai Pod ở hai node trao đổi gói tin thế nào? Vì sao chỉ một namespace gọi được backend? | — | [Runtime 01 · Q2](../../../facilitator/assets/exams/other/023/assessment.json), [Network 01 · Q2–Q3](../../../facilitator/assets/exams/other/020/assessment.json) |
| 13 | **CoreDNS, Service, EndpointSlice và kube-proxy** · DNS trả đúng ClusterIP, vì sao request chưa chắc đến được Pod? | — | [Network 01 · Q1](../../../facilitator/assets/exams/other/020/assessment.json), [Packets 01](../../../facilitator/assets/exams/other/029/assessment.json) |
| 14 | **Ingress, Gateway và TLS** · Lần theo HTTPS từ bên ngoài vào checkout. Ai chọn cert, route và backend? | — | [Network 07](../network/network-007.md), [On-prem 07](../../../facilitator/assets/exams/onprem/007/assessment.json), [Gateway 01](../../../facilitator/assets/exams/other/012/assessment.json) |
| 15 | **StorageClass, PVC, PV và CSI** · Từ khi xin ổ đĩa đến lúc mount có những bước nào? Pod chuyển node thì dữ liệu ra sao? | — | [CKA 04 · Q3](../../../facilitator/assets/exams/cka/004/assessment.json), [CSI 01](../../../facilitator/assets/exams/other/010/assessment.json) |
| 16 | **Tài nguyên và autoscaling** · Khi tải tăng, ai giới hạn CPU, ai thêm replica, ai tìm node? Phân biệt OOM và eviction thế nào? | — | [Pressure 01](../../../facilitator/assets/exams/other/025/assessment.json), [HPA 01](../../../facilitator/assets/exams/other/018/assessment.json) |
| 17 | **Rollout và vận hành node** · Nâng image, drain node và mất node đột ngột khác nhau thế nào về số Pod phục vụ? | — | [Release 01](../../../facilitator/assets/exams/other/024/assessment.json), [On-prem 10](../../../facilitator/assets/exams/onprem/010/assessment.json) |
| 18 | **CRD, operator và GitOps** · Khi Git đổi tên miền, ai cập nhật Certificate, ai cấp cert và ai phục vụ cert mới? | — | [Operator 01](../../../facilitator/assets/exams/other/011/assessment.json), [GitOps 02](../../../facilitator/assets/exams/other/033/assessment.json) |
| 19 | **Quan sát và xử lý sự cố** · Checkout trả 503 dù Pod đều xanh. Chọn log, event, metric hoặc phép thử nào để khoanh vùng trước? | — | [On-prem 12](../../../facilitator/assets/exams/onprem/012/assessment.json), [OpenTelemetry](../../../facilitator/assets/exams/other/008/assessment.json) |
| 20 | **Phỏng vấn tổng hợp** · Trong ba phút, kể lại luồng triển khai và luồng request. Sau đó giải thích điều gì còn hoạt động khi một thành phần bị mất. | — | Hỏi lại bằng một sự cố mới lấy từ lab mình đã làm. |

## Dữ kiện để hỏi lại từ các buổi trước

- **08 · [Pod collector](../linux/onprem-001.md)** — Mình từng đọc `/proc/1/ns` và cgroup của `reader` và `witness`. Khi ôn, dùng hai dòng net và PID để mình tự giải thích trước khi đổi điều kiện.
- **10 · [Filebeat](../elk/elk-003.md)** — Mình từng suy luận về DaemonSet khi workload đổi node. Hỏi lại cách phân biệt việc tạo Pod với việc theo dõi file log mới.
- **16 · [Requests và limits](tai-nguyen.md)** — Mình từng nhầm 2 CPU là 2048m và dự đoán số Pod bị OOM từ tổng limits. Thử lại với một bộ số khác.
- **16 · [Argo CD và HPA](../gitops/argo-cd-hpa.md)** — Mình từng nhầm ai kiểm soát replicas sau sync. Lần tới dùng một ví dụ có số replica live khác Git.
- **14 · [Network 07](../network/network-007.md)** — Từ hai lỗi xác minh TLS của curl, thử chuyển điểm kết thúc TLS sang Ingress. Bằng chứng từ lab Linux chỉ dùng làm nền cho câu hỏi Kubernetes.

## Lịch sử từng lượt

**28/12/2026 · 01 · Lượt 1** — Mình muốn được phỏng vấn trực tiếp, tự kể trước rồi mới nghe nhận xét. Đã mở câu về Deployment `checkout`. Chưa trả lời, chưa chấm.

**28/12/2026 · 13 · Lượt 1** — Mình chọn học kube-proxy trước. Đã có ví dụ minh họa frontend gọi checkout qua ClusterIP và gợi ý phân biệt bước cài quy tắc với bước chuyển gói. Chưa có câu trả lời hay điểm Verify. Khi thực hành, đối chiếu với [Network 01 · Q1](../../../facilitator/assets/exams/other/020/assessment.json).

### Cách ghi tiếp

Sau mỗi câu trả lời, ghi ngày, mã câu và lượt. Tóm tắt điều mình nói, chỗ đúng, chỗ cần sửa và lý do, mức hiểu kèm bằng chứng, gợi ý đã dùng và câu hỏi tiếp theo. Cập nhật mục “Đang ở đâu?” và bảng mức hiểu. Giữ nguyên lượt cũ để thấy thay đổi.

Khi làm lab, nối mã lab và câu với chủ đề, ghi điều mình dự đoán, output quan trọng và cách mình diễn giải. Điểm Verify ghi riêng khi có bằng chứng. Nếu có người làm hộ hoặc mình chỉ làm theo lệnh, hỏi lại cơ chế trước khi nâng mức hiểu.

Tài liệu đối chiếu sau khi trả lời gồm [kiến trúc cluster](https://kubernetes.io/docs/concepts/architecture/), [các thành phần](https://kubernetes.io/docs/concepts/overview/components/), [vòng điều khiển](https://kubernetes.io/docs/concepts/architecture/controller/) và [vòng đời Pod](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/).
