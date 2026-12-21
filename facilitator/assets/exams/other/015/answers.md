# Native Sidecars • Startup and shutdown

Một tiến trình hỗ trợ chạy mãi làm ứng dụng kẹt ở Init hoặc khiến Job không bao giờ Complete.

Ba manifest lỗi nằm trong /tmp/exam. Sửa bản sao rồi xóa và tạo lại đúng Pod hoặc Job vì nhiều trường của Pod là bất biến. Giữ nguyên tên và lệnh của ứng dụng.

## 1. Thoát trạng thái Init

Pod page kẹt ở Init. Giữ helper chạy liên tục như native sidecar, để app nginx phục vụ nội dung shop từ emptyDir. So sánh logs -c helper với describe pod.

~~~bash
kubectl -n companions delete pod page
kubectl -n companions apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: page}
spec:
  volumes:
  - {name: web, emptyDir: {}}
  initContainers:
  - name: helper
    image: busybox:1.36
    restartPolicy: Always
    command: [sh, -c, 'while true; do echo shop >/web/index.html; sleep 5; done']
    volumeMounts: [{name: web, mountPath: /web}]
  containers:
  - name: app
    image: nginx:1.27-alpine
    volumeMounts: [{name: web, mountPath: /usr/share/nginx/html, readOnly: true}]
YAML
~~~

Helper chạy dạng native sidecar • Nginx phục vụ trang từ volume chung

## 2. Sửa lỗi thứ tự khởi động

Pod client gọi helper đúng một lần qua localhost. Đọc events và sửa HTTP startupProbe của helper để app chỉ chạy khi endpoint / trên 8080 đã sẵn sàng. Log app cần có ready.

~~~bash
kubectl -n companions delete pod client
kubectl -n companions apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: client}
spec:
  initContainers:
  - name: helper
    image: busybox:1.36
    restartPolicy: Always
    command: [sh, -c, 'echo ready >/tmp/index.html && httpd -f -p 8080 -h /tmp']
    startupProbe:
      httpGet: {path: /, port: 8080}
      periodSeconds: 1
  containers:
  - name: app
    image: busybox:1.36
    command: [sh, -c, 'wget -qO- http://127.0.0.1:8080 && sleep 86400']
YAML
~~~

Probe đúng endpoint • App đã nhận phản hồi

## 3. Job đã in kết quả nhưng vẫn Running

Sửa Job report để helper vẫn chạy vòng lặp trong lúc app làm việc. App cần in report-ok rồi Job đạt Complete mà không cần dừng helper thủ công. Giữ restartPolicy của Pod là Never.

~~~bash
kubectl -n companions delete job report
kubectl -n companions apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata: {name: report}
spec:
  template:
    spec:
      restartPolicy: Never
      initContainers:
      - name: helper
        image: busybox:1.36
        restartPolicy: Always
        command: [sh, -c, 'while true; do echo watching; sleep 3; done']
      containers:
      - name: app
        image: busybox:1.36
        command: [echo, report-ok]
YAML
~~~

Helper tách khỏi container chính • Job Complete và có kết quả
