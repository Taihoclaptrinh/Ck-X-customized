# Helm 04 • Release recovery • atomic rollback & tests

Một bản nâng cấp deploy được nhưng readiness luôn lỗi. Đọc lịch sử để chứng minh rollback, sửa cấu hình và tạo kiểm thử HTTP sau triển khai.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Diễn tập rollout lỗi có tự phục hồi

Xem `helm history checkout -n shop` và broken.yaml. Upgrade checkout bằng web với -f broken.yaml --reuse-values --atomic --wait --timeout 45s. Lệnh dự kiến báo lỗi vì probe trả 404. Xem lại history và helm get values --revision của bản lỗi. Đừng uninstall.

```bash
helm history checkout -n shop
helm upgrade checkout web -n shop --reuse-values -f broken.yaml --atomic --wait --timeout 45s
# Lỗi là kết quả dự kiến, đọc cả revision failed và rollback.
helm history checkout -n shop
helm get values checkout -n shop --revision 2
```

Kiểm tra lại — Có revision failed với probe sai, tiếp theo là rollback trong lịch sử.

## Q2. Sửa values và chuẩn bị test hook

Tạo fixed.yaml với stage prod, probe / và replicas 2. Thêm web/templates/smoke.yaml kiểu Pod tên theo Release.Name hậu tố -smoke, annotation helm.sh/hook test và hook-delete-policy before-hook-creation, restartPolicy Never. Dùng busybox:1.36 và wget tới http://TÊN_RELEASE:80/. Lint và render với tên demo trước khi phát hành.

```bash
printf 'stage: prod\nprobe: /\nreplicas: 2\n' > fixed.yaml
cat > web/templates/smoke.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: {{ .Release.Name }}-smoke
  annotations:
    helm.sh/hook: test
    helm.sh/hook-delete-policy: before-hook-creation
spec:
  restartPolicy: Never
  containers:
  - name: smoke
    image: busybox:1.36
    command: ["wget","-T","5","-O","-","http://{{ .Release.Name }}:80/"]
YAML
helm lint web --strict -f fixed.yaml
helm template demo web -f fixed.yaml
```

Kiểm tra lại — Render demo có test hook đúng tên đích, image và probe đã sửa.

## Q3. Xác minh bản phát hành bằng request qua Service

Upgrade checkout từ chart đã thêm hook với --reset-values -f fixed.yaml --atomic --wait. Chạy helm test có --logs, giữ Pod đã test và xem helm status. Phân biệt Ready với thực sự gọi được HTTP.

```bash
helm upgrade checkout web -n shop --reset-values -f fixed.yaml --atomic --wait
helm test checkout -n shop --logs
helm status checkout -n shop
```

Kiểm tra lại — Release deployed, 2 Pod Ready, test Helm Succeeded và trả trang nginx.
