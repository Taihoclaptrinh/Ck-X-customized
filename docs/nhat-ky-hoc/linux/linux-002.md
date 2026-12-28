# Linux 02 · RAM free thấp, swap cao, lúc nào mới đáng lo?

[← Nhật ký học](../README.md)

**23 và 27/12/2026 · [Đề linux-002](../../../facilitator/assets/exams/foundations/linux-002/assessment.json)**

## 23/12 · Mình hỏi kỹ lại RAM và swap

Đây là ví dụ ôn tập trước khi mở Linux 02. Mình đã dùng chữ “thrashing” ngay khi thấy swap hoạt động. Cần phân biệt lượng đang nằm trong swap với tốc độ chuyển trang và mức ảnh hưởng tới ứng dụng.

| Câu hỏi | Mình trả lời | Điều cần giữ hoặc chỉnh |
|---|---|---|
| 1. A chỉ còn 200 MB free, sao vẫn ổn? | Không dùng swap, `si/so` đều 0 | Đúng nhưng còn dấu hiệu quan trọng là khoảng 8 GB available. Nhiều cache có thể thu hồi. |
| 2. Ai thiếu RAM nặng nhất? | B còn 150 MB available, swap 3,8/4 GB, có thể thrashing | B đáng ưu tiên. Cần thấy việc chuyển trang liên tục, chờ bộ nhớ và chậm rõ rệt để củng cố chẩn đoán. |
| 3. C dùng 3 GB swap, sao vẫn ổn? | Còn dư 1 GB swap và RAM free | Lý do tốt hơn là available còn nhiều, `si/so` bằng 0 trong cửa sổ đo, ứng dụng vẫn nhanh. Trang ít dùng có thể nằm ở swap lâu. |
| 4. Nếu được nâng RAM cho một máy? | B | Trước khi nâng, xem working set, process tăng RAM, giới hạn cgroup và khả năng rò rỉ. |
| 5. Vì sao Linux giữ cache? | Đọc lại từ RAM nhanh hơn đọc SSD | Đúng. Cache sạch có thể được thu hồi. Trang bẩn có thể cần ghi ra trước. |

## 27/12 · Đối chiếu bộ dữ liệu Linux 02

Số bên dưới là dữ liệu mô phỏng riêng của bài. Đọc `memory.txt`, `samples.txt` và `events.txt` trong `/tmp/exam`.

| Máy | Free MiB | Available MiB | Swap dùng MiB | Điều đáng chú ý |
|---|---:|---:|---:|---|
| A | 100 | 3072 | 0 | Cùng free với B, còn khoảng 3 GiB có thể cấp |
| B | 100 | 150 | 3890 | Ở mẫu 3, PSI some 49%, p99 890 ms, swap vào và ra cùng cao |
| C | 750 | 4096 | 1024 | Không có swap I/O ở ba mẫu. Kiểm tra riêng cgroup checkout |

**Cách đọc** — `si` là dữ liệu đọc từ swap về RAM, `so` là dữ liệu đưa ra swap. PSI some đo tỷ lệ thời gian ít nhất một tác vụ bị chờ do áp lực tài nguyên. P99 cho biết ngưỡng độ trễ mà khoảng 99% request đạt hoặc thấp hơn.

**Bài học từ C** — Cgroup checkout có `memory.max=536870912`, tức 512 MiB. `oom_kill` tăng từ 2 lên 3. RAM node còn nhiều vẫn có thể xảy ra OOM trong cgroup. RSS tăng khi có tải chưa đủ kết luận leak nếu chưa đo lại sau khi giảm tải.

## Câu hỏi ngày 27/12 chưa trả lời

- X còn 100 MiB free, 8 GiB available. Có thể cấp thêm 2 GiB không? Y free 500 MiB nhưng chỉ 600 MiB available, có khỏe hơn X không?
- Vì sao giữ cache? Nếu Z available 6 GiB và swap dùng 2 GiB, có cần đưa tất cả về RAM ngay?
- Chạy drop_caches mỗi 5 phút ảnh hưởng gì? Khi viết cảnh báo Prometheus nên chọn MemFree hay MemAvailable?

[Đi tiếp đến giới hạn và eviction của Pod](../kubernetes/tai-nguyen.md)
