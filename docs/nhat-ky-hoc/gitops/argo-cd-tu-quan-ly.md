# Argo CD · “Argo trong Argo” là gì?

[← Nhật ký học](../README.md) · [Ôn self-heal và HPA](argo-cd-hpa.md) · [Tiếp theo · cert-manager](../kubernetes/cert-manager.md)

**28/12/2026 · Câu hỏi mở đầu** — Mình muốn học mô hình trông giống như triển khai một Argo CD bên trong Argo CD. Chưa xác định mô hình từng gặp. Cách phân biệt là xem tài nguyên nào được tạo ra và ở đâu.

## 1. Cluster trống thì ai cài trước?

Ở bài HPA, mình đã biết Argo CD có thể đưa Deployment của checkout về cấu hình trong Git. Bây giờ đổi đối tượng được quản lý thành chính Deployment `argocd-server`.

1. **Bootstrap** — Người vận hành hoặc pipeline cài Argo CD lần đầu. Kubernetes có CRD `Application`, controller và repo-server. CRD cho phép API nhận kiểu tài nguyên mới. Controller mới là thành phần thực hiện công việc.
2. Tạo một `Application` trỏ tới thư mục cấu hình cài đặt Argo CD trên Git. Giữ đúng cluster, namespace và tên các tài nguyên đã cài. Kiểm tra diff và quyền trước khi cho phép đồng bộ.
3. **Reconcile** — Application controller nhờ repo-server lấy và dựng manifest. Nó so sánh manifest với tài nguyên trong Kubernetes. Khi sync, nó gửi thay đổi cho Kubernetes API. Controller của Kubernetes triển khai các Pod tương ứng.

Ví dụ dưới đây có **một** bộ Argo CD. Cả `root` và `argocd-self` đều là bản khai `Application` mà cùng controller đọc.

~~~text
Người vận hành cài Argo CD lần đầu rồi tạo Application root
  root            → Git/apps/             → Application argocd-self
  argocd-self     → Git/platform/argocd/  → Deployment argocd-server
                                          → StatefulSet argocd-application-controller
                                          → ConfigMap argocd-cm
~~~

| Cách gọi | Nhìn vào đâu để nhận ra? |
|---|---|
| App of Apps | Tài nguyên do app cha đồng bộ gồm các `Application` con. Con có thể quản lý checkout, Redis hoặc Argo CD. |
| Self-managed Argo CD | Manifest do app đồng bộ quản lý chính bộ Argo CD đang xử lý app đó. Có thể thực hiện ngay cả khi không có app cha. |
| Argo CD A cài Argo CD B | Manifest tạo một bộ controller riêng, ví dụ ở cluster B. Cần kiểm tra cả đích và phạm vi theo dõi của hai bộ. |

## 2. Đọc cây tài nguyên

**[GitOps 02 · Q1](../../../facilitator/assets/exams/other/033/assessment.json)** dùng một phần cấu hình của bản cài. Đọc `jq '{root,bootstrap}' /tmp/exam/evidence.json` rồi `cat /tmp/exam/repo/apps/argocd-self.json`. So sánh app cha quản lý file nào, app con trỏ về đâu và `kubectl kustomize /tmp/exam/repo/platform/argocd` dựng ra các tài nguyên nào. Verify đọc commit trên main của repo lab. Phần này dùng dữ liệu mô phỏng.

Chỉ chạy trên cluster học **đã có** các ứng dụng trong ví dụ. Không cần thay đổi phiên Network 07. Đây là lệnh đọc, tên ứng dụng mang tính minh họa.

~~~bash
kubectl config current-context
kubectl -n argocd get applications.argoproj.io
kubectl -n argocd get applications.argoproj.io root argocd-self -o json |
  jq '.items[] | {app:.metadata.name, source:.spec.source.path, target:.spec.destination, objects:[.status.resources[]? | [.kind,.namespace,.name]]}'
kubectl -n argocd get deploy,sts
~~~

Tìm `Application/argocd-self` trong danh sách của `root`. Sau đó đối chiếu tài nguyên con với tên workload đang chạy. Nếu danh sách trống, xem `status.conditions` và lần so sánh gần nhất trước khi suy luận. `metadata.namespace` là nơi lưu Application, còn `spec.destination` chỉ nơi đồng bộ. Số dòng Application không cho biết có bao nhiêu bộ Argo CD.

**Lưu ý vận hành** — Quyền triển khai vào namespace Argo CD rất nhạy cảm. Giới hạn người có thể sửa repo và AppProject tương ứng. Với bản cài đầy đủ, xem yêu cầu `ServerSideApply=true` trong [hướng dẫn tự quản lý](https://argo-cd.readthedocs.io/en/stable/operator-manual/declarative-setup/#manage-argo-cd-using-argo-cd). Xem thêm [App of Apps](https://argo-cd.readthedocs.io/en/stable/operator-manual/cluster-bootstrapping/) và [vai trò từng thành phần](https://argo-cd.readthedocs.io/en/stable/operator-manual/architecture/).

**Tình huống 1 · Chưa trả lời** — Giữ nguyên sơ đồ trên, chỉ đổi thư mục nguồn của `argocd-self` sang thư mục chứa Deployment và Service của checkout. Giả sử đồng bộ thành công và app con chỉ còn quản lý checkout. Còn App of Apps không? Còn self-managed Argo CD không? Dựa vào đâu?
