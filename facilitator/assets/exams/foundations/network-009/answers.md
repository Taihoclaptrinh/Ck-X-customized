# Network 09 • DNAT, SNAT và conntrack

Client ngoài mạng gọi VIP:8080. Backend chỉ nghe 80 và không có route tới mạng client. Cần xử lý cả hai chiều.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 198.51.100.10 → R (wan 198.51.100.1, lan 10.20.0.1) → B 10.20.0.20:80. VIP là IP wan của r. Chỉ sửa bảng nat qua `./lab r iptables -t nat`, không thêm route cho b.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Ghi tuple ban đầu

Chạy `./lab r timeout 15 tcpdump -nli any tcp` trong terminal thứ hai. So `./lab a curl -m 2 http://198.51.100.1:8080/` và `./lab r curl -m 2 http://10.20.0.20/`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. src là IP client, dst là IP:port trước NAT, backend là IP:port đích mong muốn.

~~~bash
printf '%s\n' src=198.51.100.10 dst=198.51.100.1:8080 backend=10.20.0.20:80 > q1.txt
~~~

Khi chưa có rule, gói đến VIP được xử lý tại router, nơi không có listener 8080.

## Q2. Đổi đích

Thêm một rule PREROUTING trên r với giao thức tcp, đích là VIP, dport 8080, DNAT tới 10.20.0.20:80. Tạo request mới từ a. Quan sát `./lab b timeout 12 tcpdump -ni eth0 tcp` trước Q3. Kiểm tra `./lab b ip route get 198.51.100.10`. Ghi vào `q2.txt` hai khóa src, dst là IP trên SYN ở b khi mới chỉ DNAT.

~~~bash
./lab r iptables -t nat -A PREROUTING -d 198.51.100.1 -p tcp --dport 8080 -j DNAT --to-destination 10.20.0.20:80
./lab a curl -m 2 http://198.51.100.1:8080/ || test $? = 28
printf '%s\n' src=198.51.100.10 dst=10.20.0.20 >q2.txt
~~~

DNAT chỉ thay đích. B thấy nguồn client nhưng không có đường về mạng ngoài.

## Q3. Đổi nguồn có giới hạn

Thêm POSTROUTING SNAT trên r cho TCP từ a đến b port 80, giới hạn `-m conntrack --ctstate DNAT`, nguồn mới 10.20.0.1. Gọi curl VIP:8080 với kết nối mới rồi xem `./lab r conntrack -L -p tcp`. Giữ 8081 đóng.

~~~bash
./lab r iptables -t nat -A POSTROUTING -s 198.51.100.10 -d 10.20.0.20 -p tcp --dport 80 -m conntrack --ctstate DNAT -j SNAT --to-source 10.20.0.1
./lab a curl -m 2 http://198.51.100.1:8080/
./lab r conntrack -L -p tcp
~~~

Sau SNAT, B trả về IP lan của R. Conntrack đảo ánh xạ để A thấy reply đến từ VIP.

## Phỏng vấn

Khi nào có thể giữ IP client? MASQUERADE khác gì SNAT?

Nếu B có đường về A qua cùng R, có thể chỉ cần DNAT trong mô hình này. SNAT đặt nguồn cụ thể. MASQUERADE lấy IP interface ra, phù hợp khi địa chỉ thay đổi. Dùng flow mới sau khi đổi rule.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
