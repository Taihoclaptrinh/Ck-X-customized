# ELK 03 • Filebeat • CRI logs on every node

Ứng dụng chỉ ghi stdout. Thu log trên từng node mà không thêm sidecar vào mỗi Pod.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Cho agent đọc cả symlink và file đích

Sửa `beat.yaml`. Thêm volume hostPath tên logs trỏ /var/log, mount readOnly cùng đường dẫn vào container beat để đọc containers và pods. Apply vào namespace logs. Xem `kubectl -n logs get ds beat`.

```bash
sed -i '/# Mount/c\        - {name: logs, mountPath: /var/log, readOnly: true}' beat.yaml
sed -i '/# Define/c\      - {name: logs, hostPath: {path: /var/log}}' beat.yaml
kubectl -n logs apply -f beat.yaml
```

Kiểm tra lại — DaemonSet sẵn sàng trên các node đủ điều kiện và mount đúng.

## Q2. Giới hạn phạm vi đọc theo Pod và namespace

Xem `kubectl -n logs logs deploy/orders`. Trong filebeat.yml đổi paths thành `/var/log/containers/orders-*_logs_*.log`. Giữ parser CRI và đọc symlink. Nạp lại ConfigMap beat từ file, restart ds/beat. Xem `./api GET /node-orders/_search` sau 30 giây.

```bash
sed -i 's/missing\*/orders-*_logs_*/' filebeat.yml
kubectl -n logs create cm beat --from-file=filebeat.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logs rollout restart ds/beat
kubectl -n logs rollout status ds/beat
```

Kiểm tra lại — Đúng glob trong ConfigMap và có sự kiện đến từ file của orders.

## Q3. Giải mã JSON bên trong message

Thêm processors cho input filestream trong filebeat.yml. Dùng decode_json_fields với fields [message] và target app, giữ message. Cập nhật ConfigMap và restart ds/beat. Kiểm tra app.status là số.

```bash
sed -i '/# Insert/c\  processors:\n    - decode_json_fields:\n        fields: ["message"]\n        target: app' filebeat.yml
kubectl -n logs create cm beat --from-file=filebeat.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logs rollout restart ds/beat
kubectl -n logs rollout status ds/beat
```

Kiểm tra lại — Elasticsearch có event với app.service orders và app.status số 503.
