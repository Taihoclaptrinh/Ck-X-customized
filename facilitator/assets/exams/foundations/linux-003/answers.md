# Linux 03 • Xóa file nhưng df không giảm

Producer ghi log báo hết chỗ. Xóa file xong, du giảm nhưng df gần như đứng yên.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

./lab thấy thư mục disk là tmpfs 32 MiB riêng. writer.py giữ một FD. cases.txt là hai mẫu giả lập khác, dùng để đối chiếu. Dùng ./lab cho mọi lệnh trên disk.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Phân loại sự cố

So `./lab df -B1 disk`, `./lab du -B1 disk`, `./lab df -i disk` và `cat cases.txt`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. Điền live, X, Y bằng một trong các giá trị inode, latency, deleted-open.

~~~bash
printf '%s\n' live=deleted-open X=inode Y=latency > q1.txt
~~~

du chỉ duyệt tên còn truy cập được. df tính cả block đang được FD giữ.

## Q2. Tìm nơi giữ file

Dùng `./lab ls -l /proc/$(cat writer.pid)/fd`. Với FD deleted, dùng `./lab stat -L /proc/PID/fd/N` thay PID và N. Điền fd, inode và bytes vào `q2.txt`.

~~~bash
read -r fd inode <old
./lab stat -L /proc/$(cat writer.pid)/fd/$fd
printf 'fd=%s\ninode=%s\nbytes=8388608\n' "$fd" "$inode" >q2.txt
~~~

stat -L theo symlink trong /proc đến inode dù không còn đường dẫn gốc.

## Q3. Cho writer mở lại log

Gửi HUP đến writer bằng `./lab kill` để mở lại log. Xem `./lab cat disk/checkout.log` và `./lab df -B1 disk`.

~~~bash
./lab kill -HUP "$(cat writer.pid)"
sleep .2
./lab df -B1 disk
~~~

Writer đóng tham chiếu cuối, kernel có thể trả bộ nhớ cho tmpfs.

## Phỏng vấn

Nếu logrotate chỉ rename file mà ứng dụng không reopen thì sao?

FD vẫn trỏ tới inode cũ. Ứng dụng có thể tiếp tục ghi vào file đã đổi tên. Dùng tín hiệu reopen ứng dụng hỗ trợ và xác nhận inode mới.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
