# Network 02 • Subnet, ARP và đường đi tới checkout

A phải gọi được checkout trên B qua cùng bridge. Sơ đồ chuẩn là 192.168.1.0/24. A dùng .10, B dùng .20, gateway .1. Chỉ được đổi cấu hình IP trên A.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Máy a, b và gw nối cùng br0. Gateway không forward. Chạy `./lab a ip -br addr` rồi so với b. Chỉ sửa a ở Q3.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Vẽ lại mạng

Đọc `./lab a ip addr`, `./lab a ip route get 192.168.1.20`. Ghi mạng hiện tại của a, broadcast và next hop.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. network dạng CIDR, broadcast và via dùng IPv4.

~~~bash
printf '%s\n' network=192.168.1.0/28 broadcast=192.168.1.15 via=192.168.1.1 > q1.txt
~~~

/28 chỉ gồm .0 đến .15. Dù hai máy chung bridge, a coi .20 là đích ngoài subnet.

## Q2. Theo dấu lần gọi đầu tiên

Xem `./lab b ss -lnt`. Mở terminal khác tại /tmp/exam chạy `./lab a timeout 12 tcpdump -neli eth0 arp`. Ở terminal đầu chạy `./lab a ip neigh flush dev eth0`, `./lab a curl -m 2 http://192.168.1.20:8080/` rồi `./lab a ip neigh`. Điền neighbor là IP được hỏi MAC, mac chữ thường và port của HTTP vào `q2.txt`.

~~~bash
./lab a curl -m 2 http://192.168.1.20:8080/ || test $? = 28
mac=$(./lab a ip -j neigh show 192.168.1.1 | jq -r '.[0].lladdr')
printf 'neighbor=192.168.1.1\nmac=%s\nport=8080\n' "$mac" >q2.txt
~~~

Client ARP cho next hop được chọn. Gateway không chuyển tiếp nên HTTP timeout dù server đang LISTEN.

## Q3. Khôi phục đường trực tiếp

Trên a, dùng `./lab a ip addr del` và `./lab a ip addr add` sửa prefix eth0 về /24. Giữ .10 và khôi phục default qua .1 nếu bị mất. Xem route get, thử lại curl và đọc neighbor.

~~~bash
./lab a ip addr del 192.168.1.10/28 dev eth0
./lab a ip addr add 192.168.1.10/24 dev eth0
./lab a ip route replace default via 192.168.1.1
./lab a curl -m 2 http://192.168.1.20:8080/
~~~

Bridge chuyển frame trực tiếp tới b khi a biết MAC đích.

## Phỏng vấn

Vì sao gateway vẫn có thể nằm trong bảng neighbor sau khi sửa? Nếu gọi một IP ngoài LAN, frame đầu tiên gửi đến MAC nào?

A ban đầu là /28, mạng .0 đến .15 nên .20 phải đi qua .1. Xóa địa chỉ có thể làm mất default route. Khôi phục nó sau khi thêm /24. Neighbor cũ có thể còn cache. Đi ngoài LAN dùng MAC của next hop trên đường đã chọn. ip neigh cho thấy kết quả phân giải, không phải bản ghi từng gói ARP.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
