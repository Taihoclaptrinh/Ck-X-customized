Linux 02 • Áp lực RAM và giới hạn cgroup

Ba máy đều báo free thấp. Hãy quyết định máy nào cần xử lý trước và liệu tăng RAM node có cứu được một container vừa chết.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Hồ sơ mô phỏng trong memory.txt, samples.txt và events.txt. Không gây tải lên máy. PSI some là phần trăm thời gian có tác vụ bị stall.

Yêu cầu cấp phát → reclaim cache hoặc swap → áp lực bộ nhớ → có thể OOM trong cgroup

Đọc `cat memory.txt`. So A và B dù cùng MemFree. Máy nào trong cả ba cần xử lý trước?

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. node là A/B/C, available là MemAvailable của máy đó tính bằng MiB.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

So `cat samples.txt` với swap đã dùng. Xác định máy có swap cũ nhưng không có I/O swap trong cửa sổ đo. Tìm thời điểm áp lực cao nhất trên B.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. quiet là tên máy có swap cũ, t là số thứ tự mẫu B, psi và p99 là hai số tại đó.

**Tự kiểm tra** — Đủ và đúng các trường trong q2.txt. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Đọc `cat events.txt`. Tính giới hạn theo MiB và số lần oom_kill tăng. Đã đủ dữ kiện khẳng định leak chưa?

**Nộp kết quả** — Sửa `q3.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. scope chọn node/cgroup, limit và delta ghi số, leak chọn proven/unknown.

**Tự kiểm tra** — Đủ và đúng các trường trong q3.txt. Chạy `cat q3.txt` và đối chiếu bằng chứng.
