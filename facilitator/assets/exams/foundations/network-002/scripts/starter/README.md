Network 02 • Subnet, ARP và đường đi tới checkout

A phải gọi được checkout trên B qua cùng bridge. Sơ đồ chuẩn là 192.168.1.0/24. A dùng .10, B dùng .20, gateway .1. Chỉ được đổi cấu hình IP trên A.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Máy a, b và gw nối cùng br0. Gateway không forward. Chạy `./lab a ip -br addr` rồi so với b. Chỉ sửa a ở Q3.

A chọn route → xác định next hop → ARP để tìm MAC → bridge chuyển frame → B nhận TCP → trả HTTP

Đọc `./lab a ip addr`, `./lab a ip route get 192.168.1.20`. Ghi mạng hiện tại của a, broadcast và next hop.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. network dạng CIDR, broadcast và via dùng IPv4.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Xem `./lab b ss -lnt`. Mở terminal khác tại /tmp/exam chạy `./lab a timeout 12 tcpdump -neli eth0 arp`. Ở terminal đầu chạy `./lab a ip neigh flush dev eth0`, `./lab a curl -m 2 http://192.168.1.20:8080/` rồi `./lab a ip neigh`. Điền neighbor là IP được hỏi MAC, mac chữ thường và port của HTTP vào `q2.txt`.

**Tự kiểm tra** — Bộ IP và MAC của next hop ban đầu cùng cổng HTTP khớp phiên hiện tại. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Trên a, dùng `./lab a ip addr del` và `./lab a ip addr add` sửa prefix eth0 về /24. Giữ .10 và khôi phục default qua .1 nếu bị mất. Xem route get, thử lại curl và đọc neighbor.

**Tự kiểm tra** — Đích .20 đi trực tiếp, còn gateway .1, body checkout-ok và MAC đúng b.
