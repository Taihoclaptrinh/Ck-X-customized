# Network 08 • Firewall giữa hai LAN

Router R gọi được B:8080. A đi qua R lại timeout. Guest cùng LAN A phải tiếp tục bị chặn.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 10.10.1.10 và guest .99 → R (eth0 10.10.1.1, lan1 10.10.2.1) → B 10.10.2.20. B mở 8080 và 9090. Chỉ sửa iptables trên r qua `./lab r iptables`. Dùng curl -m 2 cho mọi thử nghiệm.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Tìm chain

So `./lab r iptables -nvL` trước và sau `./lab r curl -m 2 http://10.10.2.20:8080/` rồi lặp từ a. Suy ra chain của gói đi từ R và từ A khi qua R.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. local, transit là tên chain viết hoa, policy là chính sách mặc định trên chain transit.

~~~bash
printf '%s\n' local=OUTPUT transit=FORWARD policy=DROP > q1.txt
~~~

Traffic do router tạo đi qua OUTPUT. FORWARD xử lý gói đi xuyên qua router.

## Q2. Cho đúng một luồng

Chỉ cho phép kết nối TCP mới từ a đến B port 8080. Cho packet ESTABLISHED qua hai chiều bằng `-m conntrack --ctstate`. Giữ FORWARD DROP. Xem counter và thử curl từ a.

~~~bash
./lab r iptables -A FORWARD -m conntrack --ctstate ESTABLISHED -j ACCEPT
./lab r iptables -A FORWARD -s 10.10.1.10 -d 10.10.2.20 -p tcp --dport 8080 -m conntrack --ctstate NEW -j ACCEPT
~~~

Một kết nối cần cả SYN đi và phản hồi quay lại. Trạng thái cho phép gói trả lời mà không mở kết nối mới từ B.

## Q3. Thử sai có đối chứng

Dùng `./lab guest curl -m 2 http://10.10.2.20:8080/` và thử a tới 9090, sau đó thử lại cả hai port từ r. Ghi `q3.txt` với guest8080, a9090, r9090 chọn timeout hoặc ok.

~~~bash
printf '%s\n' guest8080=timeout a9090=timeout r9090=ok >q3.txt
~~~

Thử từ router loại trừ lỗi server trước khi công nhận firewall đã chặn đúng.

## Phỏng vấn

Tại sao thêm rule đúng nhưng counter vẫn bằng 0?

Có thể gói bị rule kết thúc phía trước xử lý, sai interface, sai namespace hoặc đi qua chain khác. So thứ tự rule với đường đi thực tế. Chỉ thao tác trên router tạm.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
