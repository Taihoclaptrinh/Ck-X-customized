# Linux 01 • Worker đã thoát nhưng vẫn còn PID

Đã dừng xử lý đơn nhưng bảng tiến trình vẫn còn một worker. Nếu cứ gửi SIGKILL thì có giải phóng được PID này không?

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Supervisor sinh hai child. Một worker xử lý TERM, một child đã exit. Dùng PID nhìn thấy bên trong ./lab. Không gửi tín hiệu tới PID 1.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Vẽ cây tiến trình

Xem `./lab ps -eo pid,ppid,stat,ni,args`. So PPid và State của từng child bằng `./lab cat /proc/PID/status` (thay PID bằng số). Điền ba PID vào `q1.txt`.

~~~bash
./lab ps -eo pid,ppid,stat,ni,args
read -r p w z <tree
printf 'parent=%s\nworker=%s\nzombie=%s\n' "$p" "$w" "$z" >q1.txt
~~~

Hai child cùng PPID. Z là tiến trình đã trả mã thoát, parent chưa gọi wait.

## Q2. Hạ ưu tiên rồi dừng mềm

Dùng `./lab renice` để đặt nice của worker sống thành 10. Xem lại bằng ps rồi gửi TERM bằng `./lab kill`. Đọc `cat flush`.

~~~bash
read -r p w z <tree
./lab renice 10 -p "$w"
./lab kill -TERM "$w"
sleep .2
cat flush
~~~

Handler TERM ghi dấu trước khi thoát. SIGKILL làm mất cơ hội flush.

## Q3. Thu gom và đối chiếu

Gửi USR1 cho supervisor bằng `./lab kill` đúng một lần sau Q2 để gọi wait và tạo orphan mẫu. Đợi 1 giây, so `cat orphan` với PID của init và đọc lại ps.

~~~bash
read -r p w z <tree
./lab kill -USR1 "$p"
sleep 1
cat orphan
~~~

USR1 yêu cầu supervisor gọi wait. Orphan mẫu quan sát PPID mới sau khi parent trung gian thoát.

## Phỏng vấn

Zombie có đang lấy CPU không? Vì sao kill -9 không dọn được nó?

Child đã exit, kernel giữ trạng thái để parent đọc. Parent gọi waitpid để thu gom. Orphan còn sống có thể được init hoặc subreaper nhận. Nice chỉ điều chỉnh mức ưu tiên CPU tương đối.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
