# Network 04 • TCP, UDP và vòng đời socket

API TCP chạy trên 8080. Client từ máy khác nhận connection refused. Dịch vụ UDP echo dùng cùng số cổng vẫn hoạt động.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A .10 và B .20 trong 192.168.1.0/24. TCP ban đầu bind loopback trên b. UDP echo chạy cổng 8080 LAN. Các script client, restart và udp chạy qua ./lab.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Tách giao thức

Đọc `./lab b ss -lntu`. So `./lab a python3 udp-client.py` và `./lab a curl -m 2 http://192.168.1.20:8080/`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. tcp và udp là IP bind ban đầu, echo chọn yes/no nếu nhận lại đúng payload.

~~~bash
printf '%s\n' tcp=127.0.0.1 udp=192.168.1.20 echo=yes > q1.txt
~~~

TCP và UDP có không gian port riêng. TCP bind loopback không nhận SYN tới IP LAN.

## Q2. Mở đúng interface

Đổi file `bind` thành đúng IP LAN của b. Chạy `./lab b bash restart`. Dùng `./lab b timeout 15 tcpdump -ni eth0 tcp port 8080` ở terminal khác trong lúc curl. Giữ UDP.

~~~bash
echo 192.168.1.20 >bind
./lab b bash restart
sleep .3
~~~

Sau SYN, SYN-ACK và ACK, server có thể accept socket kết nối.

## Q3. Ai đóng trước?

Gọi `./lab a curl http://192.168.1.20:8080/hold` giữ 6 giây. Dùng `./lab b ss -tan` khi đang chờ và ngay sau khi nhận EOF. Đối chiếu tcpdump với FIN đầu tiên.

**Nộp kết quả** — Sửa `q3.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. during là trạng thái kết nối trong ss, first là a/b gửi FIN trước, after là trạng thái chờ của bên đó, dùng tên viết hoa như ss.

~~~bash
printf '%s\n' during=ESTAB first=b after=TIME-WAIT > q3.txt
~~~

HTTP/1.0 của lab kết thúc body bằng cách đóng kết nối từ server.

## Phỏng vấn

Tại sao TCP và UDP có thể dùng cùng port 8080?

Kernel phân biệt giao thức và địa chỉ socket. Bind LAN cho TCP riêng. Khi đóng tuần tự, bên chủ động đóng thường đi qua TIME-WAIT để xử lý segment cũ và ACK cuối.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
