Network 04 • TCP, UDP và vòng đời socket

API TCP chạy trên 8080. Client từ máy khác nhận connection refused. Dịch vụ UDP echo dùng cùng số cổng vẫn hoạt động.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A .10 và B .20 trong 192.168.1.0/24. TCP ban đầu bind loopback trên b. UDP echo chạy cổng 8080 LAN. Các script client, restart và udp chạy qua ./lab.

bind → listen → SYN → SYN-ACK → ACK → accept → dữ liệu → FIN

Đọc `./lab b ss -lntu`. So `./lab a python3 udp-client.py` và `./lab a curl -m 2 http://192.168.1.20:8080/`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. tcp và udp là IP bind ban đầu, echo chọn yes/no nếu nhận lại đúng payload.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Đổi file `bind` thành đúng IP LAN của b. Chạy `./lab b bash restart`. Dùng `./lab b timeout 15 tcpdump -ni eth0 tcp port 8080` ở terminal khác trong lúc curl. Giữ UDP.

**Tự kiểm tra** — TCP chỉ bind IP LAN, trả checkout-ok, UDP echo đúng nonce.

Gọi `./lab a curl http://192.168.1.20:8080/hold` giữ 6 giây. Dùng `./lab b ss -tan` khi đang chờ và ngay sau khi nhận EOF. Đối chiếu tcpdump với FIN đầu tiên.

**Nộp kết quả** — Sửa `q3.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. during là trạng thái kết nối trong ss, first là a/b gửi FIN trước, after là trạng thái chờ của bên đó, dùng tên viết hoa như ss.

**Tự kiểm tra** — Đủ và đúng các trường trong q3.txt. Chạy `cat q3.txt` và đối chiếu bằng chứng.
