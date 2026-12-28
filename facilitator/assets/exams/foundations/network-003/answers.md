# Network 03 • SYN tới đích nhưng thiếu đường về

Client A gọi B qua router R. SYN tới B nhưng không có phản hồi về A. Không được dùng NAT.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 10.10.1.10/24 → R .1 mỗi LAN → B 10.10.2.20/24. HTTP 8080 mở trên cả hai. Không dùng NAT. Chỉ sửa route trên b ở Q3.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. So hai chiều

So `./lab a ip route get 10.10.2.20` với `./lab b ip route get 10.10.1.10`. Xem bảng route của b.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. out và back là IP next hop chiều đi và về, prefix là CIDR cụ thể thắng default ở b.

~~~bash
printf '%s\n' out=10.10.1.1 back=10.10.2.254 prefix=10.10.1.0/24 > q1.txt
~~~

Route cụ thể hơn được xét trước default. Hai chiều ra quyết định độc lập.

## Q2. Chứng minh nơi mất gói

Từ terminal khác chạy `./lab b timeout 15 tcpdump -nli eth0 "arp or tcp port 8080"`. Gọi `./lab a curl -m 2 http://10.10.2.20:8080/`. So `./lab b ip neigh` và `./lab b ss -lnt`.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. syn và listener chọn yes/no nếu thấy SYN đến và server listen. arp là IP b hỏi nhưng không được trả lời.

~~~bash
printf '%s\n' syn=yes listener=yes arp=10.10.2.254 > q2.txt
~~~

B nhận SYN. Thiếu MAC của next hop chiều về khiến phản hồi không tới A.

## Q3. Sửa đường về

Thay route 10.10.1.0/24 trên b qua router r bằng `./lab b ip route replace`. Giữ default. Gọi curl cả hai chiều qua 8080.

~~~bash
./lab b ip route replace 10.10.1.0/24 via 10.10.2.1
~~~

Server có thể xử lý HTTP sau khi cả hai đầu hoàn tất TCP handshake.

## Phỏng vấn

Route /24 metric 500 có thua default metric 10 không?

Trong cùng bảng, với hai route unicast hợp lệ, prefix dài hơn thắng. Dùng ip route replace 10.10.1.0/24 via 10.10.2.1 trên B. Luôn kiểm tra cả đường trả về.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
