# Checkout • Hướng xử lý và câu hỏi phỏng vấn

## Q1–Q3 · Kiểm tra môi trường CI

```bash
helm version > /tmp/exam/q1/helm-version.txt
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update bitnami
helm search repo bitnami/nginx > /tmp/exam/q3/nginx-charts.txt
```

Client hoạt động chưa chứng minh kubeconfig đúng. Kiểm tra thêm `kubectl config current-context` và quyền trong namespace đích. Repo index có thể cũ. Pin chart version thay vì lấy bản mới nhất trong mỗi lần deploy. Chart version và appVersion có thể thay đổi độc lập. Các bước sau dùng chart nội bộ có sẵn.

## Q4 · Tái hiện sự cố

```bash
cd /tmp/exam/checkout
helm install checkout ./web -n shop -f base.yaml -f incident.yaml --wait --timeout 180s
helm get values checkout -n shop --all
kubectl -n shop get pods --show-labels
kubectl -n shop describe svc checkout
kubectl -n shop get endpointslice -l kubernetes.io/service-name=checkout
```

File cuối ghi đè route thành legacy. Pod có track stable nên Service không có backend. Helm chờ Deployment sẵn sàng và Service có ClusterIP. Vẫn cần smoke test HTTP.

## Q5 · Khôi phục đường vào

```bash
echo 'route: stable' > prod.yaml
helm upgrade checkout ./web -n shop -f base.yaml -f prod.yaml --wait
kubectl -n shop exec deploy/checkout -- wget -qO- http://checkout/
```

Giữ label Pod và selector của Deployment. Đổi selector Deployment có thể gặp lỗi immutable. Dùng lại cả hai file mỗi lần upgrade để tái tạo trạng thái từ Git.

## Q6 · Rolling update

Trong web/templates/deploy.yaml thêm strategy ngang hàng replicas. Thêm readinessProbe và resources ngang hàng image. Mẫu lệnh dưới đây dành cho file ban đầu, chỉ chạy một lần.

```bash
sed -i '/^  replicas:/a\  strategy:\n    type: RollingUpdate\n    rollingUpdate: {maxUnavailable: 0, maxSurge: 1}' web/templates/deploy.yaml
sed -i '/^          image:/a\          readinessProbe:\n            httpGet: {path: /, port: http}\n            periodSeconds: 2\n          resources:\n            requests: {cpu: 25m, memory: 32Mi}\n            limits: {cpu: 200m, memory: 96Mi}' web/templates/deploy.yaml
helm upgrade checkout ./web -n shop -f base.yaml -f prod.yaml --wait
```

Nếu cluster không còn chỗ cho Pod tăng thêm, rollout có thể kẹt. Kiểm tra FailedScheduling, quota và requests trước khi tăng timeout.

## Q7 · Tham chiếu Secret có sẵn

```bash
kubectl -n shop create secret generic checkout-db --from-literal=password=demo-only
echo 'existingSecret: checkout-db' >> prod.yaml
sed -i '/^          image:/a\          env:\n            - name: DB_PASSWORD\n              valueFrom:\n                secretKeyRef:\n                  name: {{ .Values.existingSecret | quote }}\n                  key: password' web/templates/deploy.yaml
helm upgrade checkout ./web -n shop -f base.yaml -f prod.yaml --wait
```

Chỉ dùng chuỗi giả trong lab. Ngoài thực tế, để bộ quản lý secret cấp dữ liệu. Giá trị truyền trực tiếp qua Helm có thể còn trong lịch sử release. Đổi Secret dùng qua biến môi trường cần khởi động lại container để nhận giá trị mới.

## Q8 · ConfigMap thay đổi nhưng trang cũ vẫn hiện

```bash
sed -i '/^    metadata:/a\      annotations:\n        checksum/config: {{ include (print $.Template.BasePath "/config.yaml") . | sha256sum }}' web/templates/deploy.yaml
echo 'banner: checkout-v2' >> prod.yaml
helm upgrade checkout ./web -n shop -f base.yaml -f prod.yaml --wait
kubectl -n shop rollout status deploy/checkout
```

Mount subPath giữ file cũ. Khi Helm render lại, checksum đổi làm Pod template đổi. Sửa trực tiếp ConfigMap ngoài Helm sẽ không tính lại annotation.

## Q9 · Preview độc lập

```bash
cat > canary.yaml <<'YAML'
track: canary
route: canary
replicas: 1
banner: checkout-v3
YAML
helm upgrade --install preview ./web -n shop -f base.yaml -f prod.yaml -f canary.yaml --wait
```

Hai Service chọn hai nhóm Pod riêng. Muốn chia 5% traffic cần thêm cơ chế định tuyến có trọng số.

## Q10 · Smoke test từ trong cluster

```bash
kubectl -n shop run smoke --image=busybox:1.36 --restart=Never --command -- sh -ec '
a=$(wget -T 5 -qO- http://checkout/)
b=$(wget -T 5 -qO- http://preview/)
echo "$a"
echo "$b"
test "$a" = checkout-v2 && test "$b" = checkout-v3'
kubectl -n shop wait --for=jsonpath='{.status.phase}'=Succeeded pod/smoke --timeout=120s
kubectl -n shop logs smoke
```

Nếu test lỗi, xem logs rồi xóa riêng Pod smoke trước khi thử lại. HTTP 200 vẫn có thể trả nội dung sai.

## Q11 · Bản phát hành sai nghiệp vụ

```bash
helm status checkout -n shop -o json | jq -r .version > good-revision.txt
helm upgrade checkout ./web -n shop -f base.yaml -f prod.yaml --set-string banner=maintenance --atomic --timeout 180s
kubectl -n shop exec deploy/checkout -- wget -qO- http://checkout/
helm history checkout -n shop
```

Readiness chỉ xét HTTP status. Helm coi upgrade thành công nên atomic không kích hoạt rollback. Lưu revision tốt trước upgrade, tránh ghi đè file khi chạy lại.

## Q12 · Khôi phục có kiểm chứng

```bash
helm rollback checkout "$(cat good-revision.txt)" -n shop --wait --timeout 180s
helm history checkout -n shop
kubectl -n shop exec deploy/checkout -- wget -qO- http://checkout/
kubectl -n shop exec deploy/checkout -- wget -qO- http://preview/
```

Kỳ vọng checkout-v2 và checkout-v3. Rollback tạo revision mới từ manifest cũ. Dữ liệu DB và Secret bên ngoài release vẫn giữ nguyên. Nếu có Argo CD tự đồng bộ, cần sửa nguồn Git để trạng thái mong muốn cũng được khôi phục.
