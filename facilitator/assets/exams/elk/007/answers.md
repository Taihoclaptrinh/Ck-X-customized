# ELK 07 • Incident • mapping conflict and replay

Buffer đầy sau đợt deploy. Phân loại lỗi retry được và lỗi dữ liệu, phục hồi log mà không ghi trùng.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Phân biệt backpressure và lỗi vĩnh viễn

Đọc `incident.txt` và mapping /broken/_mapping. Viết decisions.json dạng object khóa 429, 400 và overflow. Chọn giá trị tương ứng trong retry-backoff, quarantine, block, retry-forever và drop. Yêu cầu bảo toàn log, không quay vòng lỗi 400.

```bash
echo '{"429":"retry-backoff","400":"quarantine","overflow":"block"}' > decisions.json
```

Kiểm tra lại — Ba quyết định đúng cho tình huống mẫu.

## Q2. Tách bản ghi sai kiểu trước khi retry

Giữ nguyên index broken. Đọc buffer.jsonl, ghi dòng status không phải số sang index quarantine bằng ID gốc. Giữ nguyên toàn bộ JSON để điều tra.

```bash
./api PUT '/quarantine/_doc/b?refresh=true' "$(sed -n '2p' buffer.jsonl)"
```

Kiểm tra lại — Chỉ dòng lỗi được cách ly, giữ dữ liệu gốc.

## Q3. Replay có thể chạy lại nhiều lần

Viết và chạy `bash replay.sh` hai lần để đưa các dòng hợp lệ vào recovered. Dùng ID gốc làm document ID, giữ cả field id và status. Refresh rồi đối soát với nguồn.

```bash
cat > replay.sh <<'SCRIPT'
set -euo pipefail
jq -c 'select(.status|type=="number")' buffer.jsonl | while read -r row; do
  ./api PUT "/recovered/_doc/$(jq -r .id <<< "$row")" "$row"
done
./api POST /recovered/_refresh
SCRIPT
bash replay.sh
bash replay.sh
```

Kiểm tra lại — Hai ID hợp lệ đúng nội dung, nguồn broken còn nguyên.
