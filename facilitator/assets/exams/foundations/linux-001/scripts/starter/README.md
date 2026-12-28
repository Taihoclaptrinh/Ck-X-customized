Linux 01 • Worker đã thoát nhưng vẫn còn PID

Đã dừng xử lý đơn nhưng bảng tiến trình vẫn còn một worker. Nếu cứ gửi SIGKILL thì có giải phóng được PID này không?

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Supervisor sinh hai child. Một worker xử lý TERM, một child đã exit. Dùng PID nhìn thấy bên trong ./lab. Không gửi tín hiệu tới PID 1.

fork → child chạy → exit → parent gọi wait → kernel giải phóng mục trong bảng process

Xem `./lab ps -eo pid,ppid,stat,ni,args`. So PPid và State của từng child bằng `./lab cat /proc/PID/status` (thay PID bằng số). Điền ba PID vào `q1.txt`.

**Tự kiểm tra** — Ba PID trùng cây process ban đầu. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Dùng `./lab renice` để đặt nice của worker sống thành 10. Xem lại bằng ps rồi gửi TERM bằng `./lab kill`. Đọc `cat flush`.

**Tự kiểm tra** — Worker ban đầu ghi đúng PID, nice 10 và TERM. Supervisor còn sống.

Gửi USR1 cho supervisor bằng `./lab kill` đúng một lần sau Q2 để gọi wait và tạo orphan mẫu. Đợi 1 giây, so `cat orphan` với PID của init và đọc lại ps.

**Tự kiểm tra** — Hai child cũ đã được thu gom, supervisor sống, orphan đã được PID 1 nhận.
