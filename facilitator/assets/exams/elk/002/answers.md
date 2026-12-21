# ELK 02 • EFK • Fluentd to Kibana

Fluentd phát cả INFO và ERROR nhưng Kibana trống. Lần theo đường đi từ tag tới index và data view.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Lọc trước khi ghi để tránh rác trong index

Mở `fluent.conf`. Giữ dummy source, thêm filter grep cho tag checkout chỉ cho level ERROR qua trước match. Chưa sửa endpoint. Cập nhật ConfigMap ship từ file và restart deploy/ship. Xem `kubectl -n logs logs deploy/ship`.

```bash
sed -i '/# Add filter/r /dev/stdin' fluent.conf <<'FILTER'
<filter checkout>
  @type grep
  <regexp>
    key level
    pattern /^ERROR$/
  </regexp>
</filter>
FILTER
kubectl -n logs create cm ship --from-file=fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logs rollout restart deploy/ship
kubectl -n logs rollout status deploy/ship
```

Kiểm tra lại — ConfigMap có filter cho checkout, file khớp và đúng rule.

## Q2. Khôi phục output HTTP của Fluentd

Xem `kubectl -n logs get svc es`. Sửa host endpoint trong fluent.conf thành DNS ngắn của Service, giữ POST tới /efk-live/_doc. Cập nhật ConfigMap ship và restart Deployment. Chờ 15 giây rồi đọc `./api GET /efk-live/_search`.

```bash
sed -i 's@http://wrong:@http://es:@' fluent.conf
kubectl -n logs create cm ship --from-file=fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logs rollout restart deploy/ship
kubectl -n logs rollout status deploy/ship
```

Kiểm tra lại — Có log payment timeout kèm timestamp và không lọt INFO.

## Q3. Kết nối Discover với index

Tạo data view qua `./api POST /api/data_views/data_view @view.json`. Trong data_view đặt id `efk`, title `efk-*`, timeFieldName `@timestamp`. Kiểm tra bằng GET /api/data_views/data_view/efk.

```bash
./api POST /api/data_views/data_view '{"data_view":{"id":"efk","title":"efk-*","timeFieldName":"@timestamp"}}'
```

Kiểm tra lại — Kibana nhận data view efk, pattern và trường thời gian.
