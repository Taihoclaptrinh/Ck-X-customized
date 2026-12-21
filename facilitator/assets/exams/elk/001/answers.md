# ELK 01 • Elasticsearch mapping & queries

Báo cáo lỗi đếm cả 404 và sắp xếp thời gian xử lý theo chuỗi. Thiết kế lại kiểu dữ liệu trước khi nạp log.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Định nghĩa mapping trước khi ingest

Xem `cat events.jsonl`. Tạo index `orders` với 1 shard, 0 replica. Khai báo service kiểu keyword, status kiểu integer và latency kiểu long. Dùng `./api PUT /orders @index.json` sau khi soạn JSON.

```bash
./api PUT /orders '{"settings":{"number_of_shards":1,"number_of_replicas":0},"mappings":{"properties":{"service":{"type":"keyword"},"status":{"type":"integer"},"latency":{"type":"long"}}}}'
```

Kiểm tra lại — Mapping và cấu hình shard đúng.

## Q2. Nạp lại log mà không tăng số document

Ghi từng dòng events.jsonl vào `/orders/_doc/ID` bằng PUT, ID từ 1 đến 4 theo thứ tự. Nạp hai lần và kiểm tra `./api GET /orders/_count` sau refresh.

```bash
for pass in 1 2; do
  i=0
  while read -r row; do i=$((i+1)); ./api PUT "/orders/_doc/$i" "$row"; done < events.jsonl
done
./api POST /orders/_refresh
```

Kiểm tra lại — Bốn ID và nội dung khớp dữ liệu gốc.

## Q3. Phân biệt 5xx và lỗi phía client

Lưu body tìm kiếm vào `errors.json`. Dùng range status từ 500 đến dưới 600, sort latency giảm dần. Thử `./api POST /orders/_search @errors.json`.

```bash
echo '{"query":{"range":{"status":{"gte":500,"lt":600}}},"sort":[{"latency":"desc"}]}' > errors.json
./api POST /orders/_search @errors.json
```

Kiểm tra lại — Có range và sort, trả đúng ID 3 rồi 2.
