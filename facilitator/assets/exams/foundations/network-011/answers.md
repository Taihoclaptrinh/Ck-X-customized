# Network 11 • HTTPS treo khi tải file lớn

Client mở được /health qua HTTPS nhưng tải /report bị timeout. Mục tiêu là tìm đúng đoạn mạng và phục hồi mà vẫn giữ firewall.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 10.1.0.10 → R1 → R2 → B 10.2.0.20. Hai LAN MTU 1500, hai đầu link giữa router tên mid. Dùng `./lab a bash get health` hoặc `./lab a bash get report` để kiểm tra HTTPS với DNS cố định qua --resolve. Chỉ sửa firewall trên r2 tại Q3.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Loại từng tầng

So health và report. Với report, chuyển đầu ra sang `>copy.bin` rồi xem `echo $?`. Lặp từ r2, kiểm tra `wc -c copy.bin`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. health là body, rc là mã curl ở a khi tải report, bytes là kích thước file đầy đủ tải ở r2.

~~~bash
printf '%s\n' health=ready rc=28 bytes=65536 > q1.txt
~~~

Health chứng minh có thể hoàn tất TLS. Cùng file tải thành công từ r2 cho thấy cần kiểm tra đoạn đường khác biệt.

## Q2. Đo PMTU

Xem `./lab r2 ip link show mid`. Từ b ping a bằng `./lab b ping -4 -M do -c 1 -W 1 -s 1372 10.1.0.10` rồi tăng một byte. Xem `./lab r2 iptables -nvL OUTPUT`. Đối chiếu tcpdump trên lan và mid.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. mtu là MTU đoạn hẹp, payload là ICMP data tối đa không phân mảnh, icmp là type/code bị chặn dạng số/số.

~~~bash
printf '%s\n' mtu=1400 payload=1372 icmp=3/4 > q2.txt
~~~

IPv4 thường chiếm 20 byte, ICMP 8 byte. Khi không được phân mảnh, R2 cần báo nguồn giảm kích thước.

## Q3. Sửa tối thiểu

Trên r2, chèn một rule ACCEPT đầu OUTPUT chỉ cho ICMP type 3 code 4 tới B. Giữ cả hai rule DROP và MTU. Tải report từ a ba lần, so hash với `cat report.sha256`.

~~~bash
./lab r2 iptables -I OUTPUT 1 -d 10.2.0.20 -p icmp --icmp-type 3/4 -j ACCEPT
./lab a bash get report | sha256sum
~~~

ICMP báo MTU cho B để điều chỉnh segment. Không cần tăng MTU hoặc mở toàn bộ firewall.

## Phỏng vấn

Vì sao packet capture có thể hiển thị segment lớn hơn MTU?

GSO, TSO hoặc GRO có thể làm số đo trên host khác packet trên dây. Đối chiếu nhiều điểm bắt. Dùng tracepath và counter cùng với phép thử kích thước. Nếu kernel đã cache PMTU, lặp lại với client sạch.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
