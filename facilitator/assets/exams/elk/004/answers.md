# ELK 04 • Logstash • Grok, JSON and quarantine

Cùng một input nhận access log, JSON và dòng hỏng. Phân luồng trước khi đưa dữ liệu vào index.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Tách access log và ép kiểu

Đọc `main.conf`. Giữ generator và output, thêm filter trước Route. Chỉ chạy grok cho dòng GET hoặc POST, tách method, path, status và ms. Hai trường cuối là số nguyên. Chạy `./run.sh` sau mỗi thay đổi để thay Job parse và xem stdout.

```bash
cat > step.conf <<'STEP'
  if [message] =~ /^(GET|POST) / {
    grok { match => { "message" => "^%{WORD:method} %{URIPATH:path} %{INT:status:int} %{INT:ms:int}$" } }
  }
STEP
sed -i '/# Parse/r step.conf' main.conf
./run.sh
```

Kiểm tra lại — Hai access log có method, path, status và ms đúng.

## Q2. Đọc sự kiện JSON riêng

Bổ sung nhánh cho dòng bắt đầu bằng ngoặc nhọn mở. Dùng json filter trên message, đưa service và status lên root, giữ nguyên message. Chạy `./run.sh`.

```bash
cat > step.conf <<'STEP'
  if [message] =~ /^\{/ { json { source => "message" } }
STEP
sed -i '/# Parse/r step.conf' main.conf
./run.sh
```

Kiểm tra lại — worker có status 500 và không dính lỗi parse.

## Q3. Định tuyến và cách ly dòng lỗi

Sau cả hai parser thêm trường route. Thiếu status đưa vào quarantine, status từ 500 vào errors, còn lại vào access. Chạy `./run.sh` và đối chiếu bốn bản ghi.

```bash
cat > step.conf <<'STEP'
  if ![status] { mutate { add_field => { "route" => "quarantine" } } }
  else if [status] >= 500 { mutate { add_field => { "route" => "errors" } } }
  else { mutate { add_field => { "route" => "access" } } }
STEP
sed -i '/# Route/r step.conf' main.conf
./run.sh
```

Kiểm tra lại — Giữ đủ 4 sự kiện và định tuyến đúng cả bad-line.
