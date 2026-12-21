# GitOps • Argo CD reconciliation

Một lần sửa tay khiến cluster lệch khỏi Git. Cần giới hạn phạm vi triển khai và khôi phục trạng thái mong muốn.

Dùng Argo CD Core qua kubectl, không cần UI. Làm tuần tự. Nginx thay image cũ để quan sát đồng bộ tài nguyên, không dùng để thử giao diện guestbook. Xem status.conditions và operationState khi lỗi.

## 1. Giới hạn quyền đồng bộ

Sửa AppProject storefront để chỉ nhận repo trong /tmp/exam/cart.yaml và chỉ ghi Deployment, Service vào shop trên cluster nội bộ. Không cấp quyền cluster.

~~~bash
kubectl -n argocd apply -f - <<'YAML'
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata: {name: storefront}
spec:
  sourceRepos: [https://github.com/argoproj/argocd-example-apps.git]
  destinations:
  - {namespace: shop, server: https://kubernetes.default.svc}
  namespaceResourceWhitelist:
  - {group: apps, kind: Deployment}
  - {group: "", kind: Service}
YAML
~~~

Nguồn và đích chính xác • Chỉ hai loại resource

## 2. Sửa lỗi render

Apply /tmp/exam/cart.yaml vào argocd. Đọc lỗi ComparisonError, sửa path thành kustomize-guestbook, giữ commit, project, image override và automated sync. Đợi Synced và Healthy.

~~~bash
kubectl -n argocd apply -f - <<'YAML'
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata: {name: cart}
spec:
  project: storefront
  source:
    repoURL: https://github.com/argoproj/argocd-example-apps.git
    targetRevision: 8088f4c0d970abb09e250248cc97e35623447cb5
    path: kustomize-guestbook
    kustomize:
      images: ["gcr.io/google-samples/gb-frontend=nginx:1.27-alpine"]
  destination: {namespace: shop, server: https://kubernetes.default.svc}
  syncPolicy:
    automated: {prune: false, selfHeal: false}
YAML
~~~

Đúng commit, path và project • Đồng bộ và workload sẵn sàng

## 3. Khôi phục drift

Scale Deployment kustomize-guestbook-ui lên 3 trong shop. Bật selfHeal và prune trên cart. Quan sát controller đưa replicas về 1. Phân biệt thay đổi replica với việc xóa một manifest khỏi Git.

~~~bash
kubectl -n shop scale deploy/kustomize-guestbook-ui --replicas=3
kubectl -n argocd patch application cart --type merge -p '{"spec":{"syncPolicy":{"automated":{"selfHeal":true,"prune":true}}}}'
kubectl -n shop get deploy -w
~~~

Hai chính sách đã bật • Đã trở về một replica sẵn sàng
