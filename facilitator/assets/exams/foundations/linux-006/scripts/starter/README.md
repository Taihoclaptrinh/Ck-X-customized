Linux 06 • Too many open files

Đến request thứ 30, API không mở được file mới. Restart chỉ giúp một lúc.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Chạy `./lab python3 worker.py`. Mỗi lần là process thử mới với soft limit 32. File data chứa payload, worker cố tình giữ tham chiếu. Không đổi harness, chỉ sửa hàm read_one.

openat → kernel cấp FD → ứng dụng giữ tham chiếu → đạt RLIMIT_NOFILE → EMFILE

So `ulimit -n` với giới hạn đặt trong worker.py. So số FD in ra ở lượt 0 và 12, kể cả khi worker kết thúc lỗi.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. limit là soft limit của worker, delta là số FD tăng.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Chạy `./lab strace -e trace=openat,close python3 worker.py 2>trace.txt`. Tìm syscall lỗi cuối liên quan file data bằng `grep data trace.txt | tail`.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. call là tên syscall, errno là mã lỗi chữ hoa, scope chọn process/system.

**Tự kiểm tra** — Đủ và đúng các trường trong q2.txt. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Sửa read_one(path) trong worker.py để đọc nội dung, bỏ khoảng trắng hai đầu và đóng file. Dùng `./lab python3 worker.py` chạy 100 lượt. Giữ lỗi FileNotFoundError với đường dẫn thiếu.

**Tự kiểm tra** — Đọc đúng nhiều file, giữ limit 32, FD không tăng quá một, không nuốt lỗi file thiếu.
