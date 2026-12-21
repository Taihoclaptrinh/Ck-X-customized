# ELK 05 • Kibana • Discover, KQL & dashboard

Đội trực cần một dashboard truy ra lỗi thanh toán thay vì tìm lại từ đầu mỗi ca.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Khai báo data view có thời gian

Index shop-live đã chứa 4 log. Tạo data view qua `./api POST /api/data_views/data_view @view.json`. Trong data_view đặt id `shop`, title `shop-*`, timeFieldName `@timestamp`. Kiểm tra bằng GET /api/data_views/data_view/shop.

```bash
./api POST /api/data_views/data_view '{"data_view":{"id":"shop","title":"shop-*","timeFieldName":"@timestamp"}}'
```

Kiểm tra lại — Kibana nhận data view shop, pattern và trường thời gian.

## Q2. Lưu truy vấn Discover cho đội trực

Trong Discover chọn shop, mở rộng thời gian từ lúc bắt đầu lab. Lọc service pay AND status từ 500 bằng KQL. Lưu saved search tiêu đề `Pay failures` có cột service và status. Dùng UI hoặc API saved_objects/search.

```bash
./api POST '/api/saved_objects/search/pay-failures?overwrite=true' '{"attributes":{"title":"Pay failures","columns":["service","status"],"sort":[["@timestamp","desc"]],"kibanaSavedObjectMeta":{"searchSourceJSON":"{\"query\": {\"language\": \"kuery\", \"query\": \"service: \\\"pay\\\" and status >= 500\"}, \"indexRefName\": \"kibanaSavedObjectMeta.searchSourceJSON.index\", \"filter\": []}"}},"references":[{"name":"kibanaSavedObjectMeta.searchSourceJSON.index","type":"index-pattern","id":"shop"}]}'
```

Kiểm tra lại — Saved search tham chiếu đúng data view và điều kiện KQL.

## Q3. Hiển thị bảng sự cố trên dashboard

Tạo dashboard `Checkout triage`, Add from library chọn saved search Pay failures làm panel dạng bảng. Lưu dashboard. Xác nhận chỉ có một dòng 503.

```bash
./api POST '/api/saved_objects/dashboard/triage?overwrite=true' '{"attributes":{"title":"Checkout triage","panelsJSON":"[{\"type\": \"search\", \"panelIndex\": \"1\", \"panelRefName\": \"panel_1\", \"gridData\": {\"x\": 0, \"y\": 0, \"w\": 48, \"h\": 15, \"i\": \"1\"}, \"embeddableConfig\": {}}]","optionsJSON":"{}","timeRestore":false,"kibanaSavedObjectMeta":{"searchSourceJSON":"{\"query\":{\"language\":\"kuery\",\"query\":\"\"},\"filter\":[]}"}},"references":[{"name":"panel_1","type":"search","id":"pay-failures"}]}'
```

Kiểm tra lại — Dashboard có panel liên kết với Pay failures.
