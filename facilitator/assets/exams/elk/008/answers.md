# ELK 08 • Microservices • correlate a failed checkout

Gateway trả 500. Ghép log phản hồi từ ba service theo trace_id và tìm lỗi đầu tiên trong chuỗi.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Tìm request lỗi tại biên

Xem `./api GET /checkout/_mapping`. Viết edge.json dùng bool.filter lọc service.keyword api và status 500. Chạy `./api POST /checkout/_search @edge.json` để lấy trace_id.

```bash
echo '{"query":{"bool":{"filter":[{"term":{"service.keyword":"api"}},{"term":{"status":500}}]}}}' > edge.json
./api POST /checkout/_search @edge.json
```

Kiểm tra lại — Đúng phản hồi lỗi duy nhất tại api.

## Q2. Sắp xếp theo thứ tự phản hồi

Viết trace.json với term trên trace_id.keyword vừa tìm, sort seq tăng dần. seq biểu diễn thứ tự ghi phản hồi, ms là thời gian mỗi service đo được gồm cả thời gian gọi downstream.

```bash
echo '{"query":{"term":{"trace_id.keyword":"r7"}},"sort":[{"seq":"asc"}]}' > trace.json
./api POST /checkout/_search @trace.json
```

Kiểm tra lại — Đúng 3 phản hồi theo thứ tự, không lẫn request khác.

## Q3. Đối chiếu với toàn bộ lưu lượng

Viết summary.json, size 0, aggregation by_service kiểu terms trên service.keyword, sub-aggregation worst kiểu max trên ms. Chạy trên toàn bộ checkout. Ghi incident.json gồm first_error (tên service trả lỗi đầu), status và edge_ms (ms tại api của request lỗi). Không cộng dồn latency.

```bash
echo '{"size":0,"aggs":{"by_service":{"terms":{"field":"service.keyword"},"aggs":{"worst":{"max":{"field":"ms"}}}}}}' > summary.json
./api POST /checkout/_search @summary.json
echo '{"first_error":"pay","status":503,"edge_ms":865}' > incident.json
```

Kiểm tra lại — Đủ ba nhóm và đúng số liệu sự cố.
