# ELK 06 • ILM • retention and rollover

Log tăng liên tục. Ứng dụng phải ghi qua một alias cố định dù index thay đổi.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Đặt giới hạn kích thước và tuổi lưu

Tạo policy `keep-7d` bằng PUT /_ilm/policy/keep-7d. Hot rollover khi max_primary_shard_size 1gb hoặc max_age 1d. Delete sau 7d tính từ rollover.

```bash
./api PUT /_ilm/policy/keep-7d '{"policy":{"phases":{"hot":{"actions":{"rollover":{"max_primary_shard_size":"1gb","max_age":"1d"}}},"delete":{"min_age":"7d","actions":{"delete":{}}}}}}'
```

Kiểm tra lại — Hai ngưỡng rollover và hành động xóa đúng.

## Q2. Gắn policy vào thế hệ index tiếp theo

Tạo composable template `audit` tại /_index_template/audit cho pattern `audit-*`, 0 replica, lifecycle.name keep-7d và lifecycle.rollover_alias audit. Bootstrap audit-000001 với alias audit, is_write_index true. Xem /audit-000001/_ilm/explain.

```bash
./api PUT /_index_template/audit '{"index_patterns":["audit-*"],"template":{"settings":{"number_of_replicas":0,"index.lifecycle.name":"keep-7d","index.lifecycle.rollover_alias":"audit"}}}'
./api PUT /audit-000001 '{"aliases":{"audit":{"is_write_index":true}}}'
```

Kiểm tra lại — Template và index đầu được policy quản lý, giữ alias sau rollover.

## Q3. Kiểm chứng đường ghi trước và sau rollover

Ghi ID 1 với phase before qua alias audit, POST /audit/_rollover một lần không truyền conditions để thử ngay. Ghi ID 2 với phase after qua alias. Đọc GET /_alias/audit.

```bash
./api PUT /audit/_doc/1 '{"phase":"before"}'
./api POST /audit/_rollover
./api PUT /audit/_doc/2 '{"phase":"after"}'
```

Kiểm tra lại — Alias chuyển sang 000002, document nằm đúng hai thế hệ.
