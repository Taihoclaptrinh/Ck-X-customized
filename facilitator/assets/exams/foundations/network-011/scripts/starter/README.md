Network 11 • HTTPS treo khi tải file lớn

Client mở được /health qua HTTPS nhưng tải /report bị timeout. Mục tiêu là tìm đúng đoạn mạng và phục hồi mà vẫn giữ firewall.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 10.1.0.10 → R1 → R2 → B 10.2.0.20. Hai LAN MTU 1500, hai đầu link giữa router tên mid. Dùng `./lab a bash get health` hoặc `./lab a bash get report` để kiểm tra HTTPS với DNS cố định qua --resolve. Chỉ sửa firewall trên r2 tại Q3.

DNS → TCP → TLS → HTTP → gói DF quá lớn → ICMP type 3 code 4 → nguồn giảm kích thước

So health và report. Với report, chuyển đầu ra sang `>copy.bin` rồi xem `echo $?`. Lặp từ r2, kiểm tra `wc -c copy.bin`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. health là body, rc là mã curl ở a khi tải report, bytes là kích thước file đầy đủ tải ở r2.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Xem `./lab r2 ip link show mid`. Từ b ping a bằng `./lab b ping -4 -M do -c 1 -W 1 -s 1372 10.1.0.10` rồi tăng một byte. Xem `./lab r2 iptables -nvL OUTPUT`. Đối chiếu tcpdump trên lan và mid.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. mtu là MTU đoạn hẹp, payload là ICMP data tối đa không phân mảnh, icmp là type/code bị chặn dạng số/số.

**Tự kiểm tra** — Đủ và đúng các trường trong q2.txt. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Trên r2, chèn một rule ACCEPT đầu OUTPUT chỉ cho ICMP type 3 code 4 tới B. Giữ cả hai rule DROP và MTU. Tải report từ a ba lần, so hash với `cat report.sha256`.

**Tự kiểm tra** — Ba bản tải đúng hash, health còn tốt, MTU và giới hạn 9090 giữ nguyên.
