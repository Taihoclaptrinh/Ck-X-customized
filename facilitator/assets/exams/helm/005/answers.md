# Helm 05 • Helm + Argo CD • GitOps delivery

Chuyển quyền triển khai chart cho Argo CD. Phát hành qua Git, kiểm chứng self-heal rồi hoàn tác thay đổi bằng một commit mới.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Kết nối Application với chart và values production

Đọc app.yaml và repo/web. AppProject checkout đã giới hạn nguồn và đích. Sửa path trong app.yaml trỏ tới web và helm.valueFiles dùng prod.yaml tương đối từ chart. Giữ main, bật automated.selfHeal. So sánh `helm template checkout repo/web -f repo/web/prod.yaml` với mặc định rồi apply app.yaml trong argocd. Theo dõi `kubectl -n argocd get application checkout -w`. Không cài release bằng Helm.

```bash
sed -i 's/path: wrong/path: web/;s/values.yaml/prod.yaml/;s/selfHeal: false/selfHeal: true/' app.yaml
helm template checkout repo/web -f repo/web/prod.yaml
kubectl apply -f app.yaml
kubectl -n argocd get application checkout -w
# Ctrl+C khi Synced và Healthy. Kiểm tra 2 replica.
kubectl -n shop get deploy checkout
```

Kiểm tra lại — Argo CD theo đúng nguồn, Synced và Healthy tại commit hiện hành, STAGE prod và selfHeal bật.

## Q2. Phát hành qua Git và quan sát drift

Đổi replicas từ 2 thành 3 trong repo/web/prod.yaml. Xem git diff, lint, render và commit vào main. Chạy `./publish.sh` để gửi commit lên Git nội bộ và yêu cầu refresh. Sau khi 3 Pod Ready, thử `kubectl -n shop scale deploy checkout --replicas=1` rồi xem controller phục hồi. Verify kiểm tra lịch sử sync 3 replica kể cả sau Q3.

```bash
sed -i 's/replicas: 2/replicas: 3/' repo/web/prod.yaml
git -C repo diff
helm lint repo/web -f repo/web/prod.yaml
helm template checkout repo/web -f repo/web/prod.yaml
git -C repo commit -am 'Scale checkout to three'
./publish.sh
kubectl -n argocd get application checkout -w
# Sau khi đồng bộ đúng commit, Ctrl+C rồi tạo drift
kubectl -n shop scale deploy checkout --replicas=1
kubectl -n shop get deploy checkout -w
```

Kiểm tra lại — Lịch sử Argo CD chứa commit đã triển khai cấu hình 3 replica. Cluster đã đồng bộ với HEAD.

## Q3. Rollback bằng Git revert và xác nhận revision

Sau khi thấy Argo CD đưa replicas về 3, dùng git revert --no-edit cho commit scale ở Q2, không reset lịch sử. Chạy lại publish.sh. Đối chiếu `git -C repo log --oneline`, status.sync.revision và Deployment trở về 2 Ready. Xem `helm list -n shop` để giải thích vì sao release trống.

```bash
git -C repo revert --no-edit HEAD
./publish.sh
git -C repo log --oneline
kubectl -n argocd get app checkout -o jsonpath='{.status.sync.revision}'
kubectl -n shop get deploy checkout
helm list -n shop
```

Kiểm tra lại — Commit mới hoàn tác bản scale, controller đồng bộ đúng SHA, 2 Pod sẵn sàng và không có Helm release checkout.
