Linux 03 • Xóa file nhưng df không giảm

Producer ghi log báo hết chỗ. Xóa file xong, du giảm nhưng df gần như đứng yên.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

./lab thấy thư mục disk là tmpfs 32 MiB riêng. writer.py giữ một FD. cases.txt là hai mẫu giả lập khác, dùng để đối chiếu. Dùng ./lab cho mọi lệnh trên disk.

Đường dẫn → inode → file descriptor → block được thu hồi khi hết liên kết và tham chiếu mở

So `./lab df -B1 disk`, `./lab du -B1 disk`, `./lab df -i disk` và `cat cases.txt`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. Điền live, X, Y bằng một trong các giá trị inode, latency, deleted-open.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Dùng `./lab ls -l /proc/$(cat writer.pid)/fd`. Với FD deleted, dùng `./lab stat -L /proc/PID/fd/N` thay PID và N. Điền fd, inode và bytes vào `q2.txt`.

**Tự kiểm tra** — Đúng FD, inode, số byte của file bị xóa ban đầu. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Gửi HUP đến writer bằng `./lab kill` để mở lại log. Xem `./lab cat disk/checkout.log` và `./lab df -B1 disk`.

**Tự kiểm tra** — Writer giữ PID, log mới có reopened và tmpfs dùng dưới 1 MiB.
