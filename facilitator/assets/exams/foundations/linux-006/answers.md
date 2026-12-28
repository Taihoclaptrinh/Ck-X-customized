# Linux 06 • Too many open files

Đến request thứ 30, API không mở được file mới. Restart chỉ giúp một lúc.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Chạy `./lab python3 worker.py`. Mỗi lần là process thử mới với soft limit 32. File data chứa payload, worker cố tình giữ tham chiếu. Không đổi harness, chỉ sửa hàm read_one.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Đo đúng process

So `ulimit -n` với giới hạn đặt trong worker.py. So số FD in ra ở lượt 0 và 12, kể cả khi worker kết thúc lỗi.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. limit là soft limit của worker, delta là số FD tăng.

~~~bash
printf '%s\n' limit=32 delta=12 > q1.txt
~~~

Mỗi lượt đọc giữ thêm một file mở. Shell có giới hạn riêng.

## Q2. Tìm syscall lỗi

Chạy `./lab strace -e trace=openat,close python3 worker.py 2>trace.txt`. Tìm syscall lỗi cuối liên quan file data bằng `grep data trace.txt | tail`.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. call là tên syscall, errno là mã lỗi chữ hoa, scope chọn process/system.

~~~bash
printf '%s\n' call=openat errno=EMFILE scope=process > q2.txt
~~~

EMFILE là giới hạn FD của tiến trình. ENFILE chỉ tình huống bảng file hệ thống.

## Q3. Sửa vòng đời FD

Sửa read_one(path) trong worker.py để đọc nội dung, bỏ khoảng trắng hai đầu và đóng file. Dùng `./lab python3 worker.py` chạy 100 lượt. Giữ lỗi FileNotFoundError với đường dẫn thiếu.

~~~bash
sed -i '/^    f = open/,/^    return/c\    with open(path) as f:\n        return f.read().strip()' worker.py
./lab python3 worker.py
~~~

with đóng file khi rời khối, kể cả khi xảy ra exception.

## Phỏng vấn

Socket có tiêu tốn FD không?

Có. Dùng with open(...) trong phạm vi xử lý từng request, xử lý lỗi mỗi lượt. Theo dõi FD theo thời gian và số kết nối, tránh suy ra leak chỉ từ số FD cao.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
