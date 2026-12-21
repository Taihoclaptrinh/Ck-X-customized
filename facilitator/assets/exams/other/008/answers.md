# OpenTelemetry Collector & Prometheus

Dashboard trống dù cả hai Pod đang chạy. Tách lỗi lấy mẫu, xử lý nhãn và đánh giá rule.

Làm theo thứ tự. Sửa /tmp/exam/otel.yml hoặc rules.yml, cập nhật ConfigMap tương ứng rồi restart Deployment. Chờ 30–60 giây sau rollout. up chỉ nói lần scrape có thành công, chưa chứng minh dữ liệu đầu nguồn đúng.

## 1. Khoanh vùng lỗi scrape

So sánh port Service prom với receiver trong ConfigMap collector. Sửa target và kiểm tra process_cpu_seconds_total qua Service proxy của API server trên collector:8889/proxy/metrics.

~~~bash
cat > /tmp/exam/otel.yml <<'CONF'
receivers:
  prometheus:
    config:
      scrape_configs:
      - job_name: source
        scrape_interval: 5s
        static_configs:
        - targets: ['prom:9090']
processors:
  attributes:
    actions:
    - {key: team, value: checkout, action: upsert}
  batch:
    timeout: 2s
exporters:
  prometheus:
    endpoint: 0.0.0.0:8889
service:
  pipelines:
    metrics:
      receivers: [prometheus]
      processors: [batch]
      exporters: [prometheus]
CONF
kubectl -n metrics create configmap collector --from-file=otel.yml=/tmp/exam/otel.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n metrics rollout restart deployment/collector
kubectl -n metrics rollout status deployment/collector --timeout=180s
~~~

Receiver trỏ tới prom:9090 • Exporter trả về CPU counter

## 2. Tìm processor bị bỏ qua

Processor attributes đã khai báo nhưng chưa có nhãn team. Đưa nó vào pipeline trước batch. Kiểm tra team="checkout" trên exporter và trong PromQL. Tránh dùng order ID làm nhãn vì số chuỗi sẽ tăng theo từng đơn.

~~~bash
cat > /tmp/exam/otel.yml <<'CONF'
receivers:
  prometheus:
    config:
      scrape_configs:
      - job_name: source
        scrape_interval: 5s
        static_configs:
        - targets: ['prom:9090']
processors:
  attributes:
    actions:
    - {key: team, value: checkout, action: upsert}
  batch:
    timeout: 2s
exporters:
  prometheus:
    endpoint: 0.0.0.0:8889
service:
  pipelines:
    metrics:
      receivers: [prometheus]
      processors: [attributes, batch]
      exporters: [prometheus]
CONF
kubectl -n metrics create configmap collector --from-file=otel.yml=/tmp/exam/otel.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n metrics rollout restart deployment/collector
kubectl -n metrics rollout status deployment/collector --timeout=180s
~~~

Exporter có nhãn team • Prometheus đã ingest mẫu có nhãn

## 3. Tạo recording rule và cảnh báo

Giữ cả hai key trong ConfigMap prom. Tạo checkout:process_cpu:rate1m bằng tổng rate CPU counter của team checkout trong 1 phút và cảnh báo CollectorDown khi up của job collector bằng 0 liên tục 30s. Xem /api/v1/rules để phân biệt pending với firing.

~~~bash
cat > /tmp/exam/rules.yml <<'CONF'
groups:
- name: checkout
  rules:
  - record: checkout:process_cpu:rate1m
    expr: sum(rate(process_cpu_seconds_total{team="checkout"}[1m]))
  - alert: CollectorDown
    expr: up{job="collector"} == 0
    for: 30s
CONF
kubectl -n metrics create configmap prom --from-file=/tmp/exam/prom.yml --from-file=rules.yml=/tmp/exam/rules.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n metrics rollout restart deployment/prom
kubectl -n metrics rollout status deployment/prom --timeout=180s
~~~

Recording rule có dữ liệu • Alert hợp lệ, chờ 30 giây
