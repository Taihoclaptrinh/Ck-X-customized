# Linux 02 • Áp lực RAM và giới hạn cgroup

Ba máy đều báo free thấp. Hãy quyết định máy nào cần xử lý trước và liệu tăng RAM node có cứu được một container vừa chết.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Hồ sơ mô phỏng trong memory.txt, samples.txt và events.txt. Không gây tải lên máy. PSI some là phần trăm thời gian có tác vụ bị stall.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Đọc đúng số

Đọc `cat memory.txt`. So A và B dù cùng MemFree. Máy nào trong cả ba cần xử lý trước?

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. node là A/B/C, available là MemAvailable của máy đó tính bằng MiB.

~~~bash
printf '%s\n' node=B available=150 > q1.txt
~~~

B còn 150 MiB có thể cấp, A còn khoảng 3 GiB nhờ cache có thể thu hồi.

## Q2. Phân biệt swap cũ và thrashing

So `cat samples.txt` với swap đã dùng. Xác định máy có swap cũ nhưng không có I/O swap trong cửa sổ đo. Tìm thời điểm áp lực cao nhất trên B.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. quiet là tên máy có swap cũ, t là số thứ tự mẫu B, psi và p99 là hai số tại đó.

~~~bash
printf '%s\n' quiet=C t=3 psi=49 p99=890 > q2.txt
~~~

B có cả swap-in, swap-out, PSI và độ trễ tăng. SwapUsed trên C chỉ ghi lượng trang đang ở swap.

## Q3. Xác định phạm vi OOM

Đọc `cat events.txt`. Tính giới hạn theo MiB và số lần oom_kill tăng. Đã đủ dữ kiện khẳng định leak chưa?

**Nộp kết quả** — Sửa `q3.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. scope chọn node/cgroup, limit và delta ghi số, leak chọn proven/unknown.

~~~bash
printf '%s\n' scope=cgroup limit=512 delta=1 leak=unknown > q3.txt
~~~

536870912 byte = 512 MiB. Một lần kill mới gắn với cgroup checkout.

## Phỏng vấn

Vì sao node còn RAM mà container vẫn bị kill?

Giới hạn bộ nhớ được áp dụng ở cgroup. Với B, kiểm tra working set và tốc độ tăng trước khi nâng RAM. Với C, đo heap sau khi tải giảm, kiểm tra cache và giới hạn. Không tạo OOM thật.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
