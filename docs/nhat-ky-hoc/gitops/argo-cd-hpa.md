# Argo CD · Ai quyết định số replicas khi có HPA?

[← Nhật ký học](../README.md)

**26/12/2026 · Ôn bằng tình huống** · [Bài GitOps liên quan](../../../facilitator/assets/exams/other/009/assessment.json) · [Helm 05](../../../facilitator/assets/exams/helm/005/assessment.json)

Mình hỏi có cần làm lab Argo nữa không. Điểm cần thực nghiệm là quan sát ba việc riêng biệt gồm so sánh trạng thái, đồng bộ thay đổi và HPA điều chỉnh số Pod. Các lượt dưới đây là giả định, chưa tính điểm lab.

## Lượt 1 · Bảy câu về GitOps

Giả sử Git và cluster đều có 3 replicas, image `checkout:v2`, bật automated sync, self-heal và prune. Argo CD có quyền đồng bộ.

| Câu | Mình nghĩ | Điều làm rõ |
|---|---|---|
| 1. Scale tay lên 8 | Có drift, quên các option | Khi Argo quản lý replicas, `selfHeal` cho phép đồng bộ lại về 3 dù Git chưa có commit mới. |
| 2. Push v3 lên registry | Argo vẫn thấy tag v2 trong Git | Đúng với image được chỉ định và không có cơ chế cập nhật image tự động. |
| 3. Xóa Deployment trong cluster | Tạo lại nhờ self-heal | Đúng, Deployment vẫn nằm trong desired state. |
| 4. Xóa manifest trong Git | Prune mọi cấu hình mismatch? | `prune` dọn resource đang được quản lý mà không còn trong desired state. Khác biệt ở một field không tự đồng nghĩa phải xóa resource. |
| 5. Argo CD down 30 phút | App vẫn chạy, thay đổi Git bị chậm | Đúng nếu cluster và workload bình thường. Các controller của Kubernetes vẫn chạy. |
| 6. GitHub Actions có cần kubeconfig? | Không | Với pipeline chỉ build, push image và cập nhật Git, Argo CD đảm nhiệm deploy. |
| 7. Quyền merge Git có tác động production? | Có | Đúng trong phạm vi ứng dụng theo dõi và quyền đồng bộ được cấp. |

Đọc lại [chính sách tự động đồng bộ của Argo CD](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/).

## Lượt 2 · Hai controller cùng sửa replicas

Mình dự đoán tăng lên 10 sẽ OutOfSync rồi Argo kéo về 3 nhưng chưa hiểu cơ chế. Trong tình huống ban đầu Git quản lý replicas, HPA ghi 10 dựa trên metrics, Argo thấy lệch và self-heal về 3. Nếu metric vẫn cao, HPA có thể lại tăng. Khi Argo dừng, HPA vẫn chạy độc lập.

Mình chưa biết nên tắt self-heal hay đổi manifest. Hướng xử lý là xác định ai quản lý replicas, ví dụ bỏ trường đó khỏi manifest với kế hoạch chuyển quyền phù hợp, hoặc cấu hình Argo bỏ qua riêng trường này.

## Lượt 3 · Mình hỏi lại RespectIgnoreDifferences

Giả sử Deployment đã tồn tại, Git khai báo 3, live đang là 10, image trong Git là `checkout:v1`. Argo có self-heal. Cấu hình dưới đây nằm trong `Application.spec`.

~~~yaml
ignoreDifferences:
  - group: apps
    kind: Deployment
    name: checkout
    jsonPointers:
      - /spec/replicas
syncPolicy:
  automated:
    selfHeal: true
  syncOptions:
    - RespectIgnoreDifferences=true
~~~

**So sánh** — `ignoreDifferences` bỏ qua chênh lệch replicas khi tính Sync Status. **Đồng bộ** — `RespectIgnoreDifferences=true` giúp giữ giá trị live của field đó khi sync resource đã tồn tại. Khi tạo mới chưa có live state thì Argo áp dụng manifest ban đầu. Xem [Sync Options của Argo CD](https://argo-cd.readthedocs.io/en/stable/user-guide/sync-options/#respect-ignore-differences-configs).

| Tình huống | Mình trả lời | Sau khi phân tích |
|---|---|---|
| 1. Chỉ khác replicas | Synced | Đúng, đang bỏ qua field đó. |
| 2. Sửa trực tiếp image thành v2 | Tự khôi phục về v1 | Đúng theo giả định vì image vẫn được quản lý. |
| 3. Merge image v3 rồi sync | Mình chọn 3 vì có Respect | **Giữ 10** nếu HPA chưa thay đổi thêm. Mình đã đảo Git và live. |
| 4. Bỏ Respect, giữ ignore | Sẽ về 3 | Có thể bị ghi lại thành 3 khi sync. Bỏ qua diff không đảm bảo bảo toàn field khi apply. |
| 5. Scale tay lên 100, HPA max 20 | Mình nghĩ API báo lỗi | Nếu được phép, API có thể nhận 100. HPA dùng maxReplicas để điều chỉnh xuống trong vòng điều khiển tiếp theo. |

## Lượt 4 · Scale tay về 0, HPA min 3

1. Mình nói API chấp nhận. Đúng nếu quyền và admission cho phép.
2. Mình dự đoán Argo OutOfSync. Cần sửa thành Synced nếu chỉ replicas khác và vẫn bỏ qua trường đó.
3. Mình đoán HPA không scale vì Argo ignore. Kết quả đúng nhưng lý do khác. Khi scale thủ công target về 0 với min lớn hơn 0, HPA tạm ngừng điều chỉnh theo [cơ chế maintenance của Kubernetes](https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/#implicit-maintenance-mode-deactivation).
4. Mình nói app down. Đúng khi các Pod đã dừng và đây là backend duy nhất. Sync Status và khả năng phục vụ là hai tín hiệu riêng.

**Tự kiểm chứng lần sau** — Đọc cùng lúc `kubectl get deployment checkout`, `kubectl describe hpa` và Sync Status. Nếu replicas đang bằng 0, xem condition `ScalingActive` và ai có thể đưa desired replicas lên số dương.
