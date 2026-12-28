Network 09 • DNAT, SNAT và conntrack

Client ngoài mạng gọi VIP:8080. Backend chỉ nghe 80 và không có route tới mạng client. Cần xử lý cả hai chiều.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

A 198.51.100.10 → R (wan 198.51.100.1, lan 10.20.0.1) → B 10.20.0.20:80. VIP là IP wan của r. Chỉ sửa bảng nat qua `./lab r iptables -t nat`, không thêm route cho b.

PREROUTING DNAT → route → FORWARD → POSTROUTING SNAT → conntrack ánh xạ chiều về

Chạy `./lab r timeout 15 tcpdump -nli any tcp` trong terminal thứ hai. So `./lab a curl -m 2 http://198.51.100.1:8080/` và `./lab r curl -m 2 http://10.20.0.20/`.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. src là IP client, dst là IP:port trước NAT, backend là IP:port đích mong muốn.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Thêm một rule PREROUTING trên r với giao thức tcp, đích là VIP, dport 8080, DNAT tới 10.20.0.20:80. Tạo request mới từ a. Quan sát `./lab b timeout 12 tcpdump -ni eth0 tcp` trước Q3. Kiểm tra `./lab b ip route get 198.51.100.10`. Ghi vào `q2.txt` hai khóa src, dst là IP trên SYN ở b khi mới chỉ DNAT.

**Tự kiểm tra** — Đúng tuple sau DNAT và rule VIP giới hạn đúng port còn hoạt động. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Thêm POSTROUTING SNAT trên r cho TCP từ a đến b port 80, giới hạn `-m conntrack --ctstate DNAT`, nguồn mới 10.20.0.1. Gọi curl VIP:8080 với kết nối mới rồi xem `./lab r conntrack -L -p tcp`. Giữ 8081 đóng.

**Tự kiểm tra** — HTTP thành công, conntrack khớp tuple hai chiều và chỉ SNAT luồng DNAT.
