Network 08 • Firewall giữa hai LAN

Router R gọi được B:8080. A đi qua R lại timeout. Guest cùng LAN A phải tiếp tục bị chặn.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 10.10.1.10 và guest .99 → R (eth0 10.10.1.1, lan1 10.10.2.1) → B 10.10.2.20. B mở 8080 và 9090. Chỉ sửa iptables trên r qua `./lab r iptables`. Dùng curl -m 2 cho mọi thử nghiệm.

Gói tới router → quyết định route → INPUT nếu đích local hoặc FORWARD nếu đi xuyên → POSTROUTING

So `./lab r iptables -nvL` trước và sau `./lab r curl -m 2 http://10.10.2.20:8080/` rồi lặp từ a. Suy ra chain của gói đi từ R và từ A khi qua R.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. local, transit là tên chain viết hoa, policy là chính sách mặc định trên chain transit.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Chỉ cho phép kết nối TCP mới từ a đến B port 8080. Cho packet ESTABLISHED qua hai chiều bằng `-m conntrack --ctstate`. Giữ FORWARD DROP. Xem counter và thử curl từ a.

**Tự kiểm tra** — A nhận checkout-ok, default DROP và có rule theo trạng thái.

Dùng `./lab guest curl -m 2 http://10.10.2.20:8080/` và thử a tới 9090, sau đó thử lại cả hai port từ r. Ghi `q3.txt` với guest8080, a9090, r9090 chọn timeout hoặc ok.

**Tự kiểm tra** — Đúng dự đoán, guest và cổng phụ bị chặn, cả hai listener sống, A vẫn dùng được 8080. Chạy `cat q3.txt` và đối chiếu bằng chứng.
