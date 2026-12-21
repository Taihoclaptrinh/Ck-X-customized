# Fluentd • Sidecar to aggregator

Checkout ghi JSON vào file. Đội trực cần gom đúng lỗi từ nhiều Pod mà không sửa ứng dụng.

Ba Deployment độc lập. Sửa bản sao /tmp/exam/{read,filter,ship}.conf, tạo lại ConfigMap cùng tên Deployment với key fluent.conf rồi rollout restart. File buffer trong /tmp chỉ giúp khi mất kết nối, không bảo đảm qua lần thay Pod.

## 1. Tìm log thất lạc

Ở read, so sánh file /logs/events.log trong writer với path của tail. Sửa để stdout của container read hiện orders.app, order cart-42 và cả INFO lẫn ERROR dưới dạng trường JSON.

~~~bash
cat > /tmp/exam/fluent.conf <<'CONF'
<source>
  @type tail
  path /logs/events.log
  pos_file /tmp/orders.pos
  read_from_head true
  tag orders.app
  <parse>
    @type json
  </parse>
</source>
<match orders.**>
  @type stdout
</match>
CONF
kubectl -n orders create configmap read --from-file=fluent.conf=/tmp/exam/fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n orders rollout restart deployment/read
kubectl -n orders rollout status deployment/read --timeout=180s
~~~

Tail đọc file chung và lưu offset • Có đủ hai mức log đã parse

## 2. Giảm nhiễu trước khi chuyển log

Ở filter, thêm grep theo level để chỉ ERROR đi ra stdout. Giữ writer phát cả hai mức. Nếu vẫn thấy INFO, kiểm tra thứ tự filter và match.

~~~bash
cat > /tmp/exam/fluent.conf <<'CONF'
<source>
  @type tail
  path /logs/events.log
  pos_file /tmp/orders.pos
  read_from_head true
  tag orders.app
  <parse>
    @type json
  </parse>
</source>
<filter orders.**>
  @type grep
  <regexp>
    key level
    pattern /^ERROR$/
  </regexp>
</filter>
<match orders.**>
  @type stdout
</match>
CONF
kubectl -n orders create configmap filter --from-file=fluent.conf=/tmp/exam/fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n orders rollout restart deployment/filter
kubectl -n orders rollout status deployment/filter --timeout=180s
~~~

Lọc trường level • Có lỗi thật và không có INFO

## 3. Khôi phục đường truyền

Ở ship, chẩn đoán lỗi DNS của forward. Gửi ERROR tới sink:24224, dùng file buffer 16m và exponential_backoff. Thử scale sink về 0 rồi về 1, quan sát retry và chờ log mới trước khi Verify.

~~~bash
cat > /tmp/exam/fluent.conf <<'CONF'
<source>
  @type tail
  path /logs/events.log
  pos_file /tmp/orders.pos
  read_from_head true
  tag orders.app
  <parse>
    @type json
  </parse>
</source>
<filter orders.**>
  @type grep
  <regexp>
    key level
    pattern /^ERROR$/
  </regexp>
</filter>
<match orders.**>
  @type forward
  <server>
    host sink
    port 24224
  </server>
  <buffer>
    @type file
    path /tmp/forward
    flush_interval 2s
    retry_type exponential_backoff
    total_limit_size 16m
  </buffer>
</match>
CONF
kubectl -n orders create configmap ship --from-file=fluent.conf=/tmp/exam/fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n orders rollout restart deployment/ship
kubectl -n orders rollout status deployment/ship --timeout=180s
kubectl -n orders logs deploy/sink --tail=10
~~~

Đích và buffer có giới hạn • Sink nhận ERROR và loại INFO
