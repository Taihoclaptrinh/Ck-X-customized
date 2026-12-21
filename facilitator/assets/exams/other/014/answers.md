# Admission • Namespace guardrails

Các nhóm dùng chung cluster. Một container thiếu requests, một nhóm đòi quá nhiều CPU và một Pod yêu cầu quyền vượt chính sách.

Ba namespace độc lập. Chú ý namespace trong đề. Lỗi admission xuất hiện ngay khi gửi yêu cầu. Pod Pending đã qua admission và cần xem scheduler events.

## 1. 01 · Mặc định an toàn

Trong sandbox tạo LimitRange defaults cho Container. Request mặc định 100m và 64Mi, limit mặc định 500m và 256Mi, tối đa 1 CPU và 512Mi. Dùng dry-run server xem giá trị được điền và thử vượt trần.

Dùng --dry-run=server -o yaml để nhìn thấy giá trị do admission điền vào. Dry-run phía client chỉ dựng manifest cục bộ.

~~~bash
kubectl -n sandbox apply -f - <<'YAML'
apiVersion: v1
kind: LimitRange
metadata: {name: defaults}
spec:
  limits:
  - type: Container
    defaultRequest: {cpu: 100m, memory: 64Mi}
    default: {cpu: 500m, memory: 256Mi}
    max: {cpu: "1", memory: 512Mi}
YAML
kubectl -n sandbox run demo --image=nginx:1.27-alpine --dry-run=server -o json
~~~

Pod nhận đúng request và limit • Giới hạn tối đa và từ chối 1500m

## 2. 02 · Tính ngân sách còn lại

Trong budget, giữ Pod baseline đang xin 400m và 128Mi. Tạo ResourceQuota budget giới hạn 4 Pod, tổng requests 1 CPU và 1Gi. Tạo Pod worker image busybox:1.36 chạy sleep 86400 với requests 500m và 128Mi. Giải thích vì sao thêm 200m bị từ chối dù vẫn còn slot Pod.

Quota tính tổng requests đã khai báo. 400m + 500m để lại 100m. Yêu cầu mới 200m vượt ngân sách dù CPU thực tế có thể đang rảnh.

~~~bash
kubectl -n budget apply -f - <<'YAML'
apiVersion: v1
kind: ResourceQuota
metadata: {name: budget}
spec:
  hard:
    pods: "4"
    requests.cpu: "1"
    requests.memory: 1Gi
---
apiVersion: v1
kind: Pod
metadata: {name: worker}
spec:
  containers:
  - name: worker
    image: busybox:1.36
    command: [sleep, "86400"]
    resources:
      requests: {cpu: 500m, memory: 128Mi}
YAML
kubectl -n budget describe quota budget
~~~

Đúng ngân sách và mức sử dụng • Từ chối đúng vì quota

## 3. 03 · Bật chính sách restricted

Ở secure, enforce restricted phiên bản v1.33. Thử dry-run một Pod mặc định để đọc vi phạm. Tạo Pod audit busybox:1.36 chạy sleep 86400 với UID 1000, runAsNonRoot, seccomp RuntimeDefault, tắt privilege escalation và drop ALL capabilities. Đợi Ready.

Enforce từ chối Pod vi phạm ngay khi gửi. Nếu Pod đã tạo nhưng chưa Ready, đọc events và kiểm tra image có chạy được với UID đã chọn hay không.

~~~bash
kubectl label ns secure pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/enforce-version=v1.33 --overwrite
kubectl -n secure apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: audit}
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 1000
    seccompProfile: {type: RuntimeDefault}
  containers:
  - name: audit
    image: busybox:1.36
    command: [sleep, "86400"]
    securityContext:
      allowPrivilegeEscalation: false
      capabilities: {drop: [ALL]}
YAML
~~~

Policy từ chối Pod thiếu securityContext • Pod đạt policy và chạy đúng UID
