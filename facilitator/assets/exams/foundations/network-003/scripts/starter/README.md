Network 03 • SYN tới đích nhưng thiếu đường về

Client A gọi B qua router R. SYN tới B nhưng không có phản hồi về A. Không được dùng NAT.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 10.10.1.10/24 → R .1 mỗi LAN → B 10.10.2.20/24. HTTP 8080 mở trên cả hai. Không dùng NAT. Chỉ sửa route trên b ở Q3.

Tra route phía gửi → R forward → đích tra route trả về độc lập → TCP kết nối

So `./lab a ip route get 10.10.2.20` với `./lab b ip route get 10.10.1.10`. Xem bảng route của b.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. out và back là IP next hop chiều đi và về, prefix là CIDR cụ thể thắng default ở b.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Từ terminal khác chạy `./lab b timeout 15 tcpdump -nli eth0 "arp or tcp port 8080"`. Gọi `./lab a curl -m 2 http://10.10.2.20:8080/`. So `./lab b ip neigh` và `./lab b ss -lnt`.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. syn và listener chọn yes/no nếu thấy SYN đến và server listen. arp là IP b hỏi nhưng không được trả lời.

**Tự kiểm tra** — Đủ và đúng các trường trong q2.txt. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Thay route 10.10.1.0/24 trên b qua router r bằng `./lab b ip route replace`. Giữ default. Gọi curl cả hai chiều qua 8080.

**Tự kiểm tra** — B chọn .1 cho cả prefix và default, hai HTTP trả checkout-ok và client-ok.
