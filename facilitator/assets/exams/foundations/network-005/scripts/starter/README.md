Network 05 • DNS, NSS và TTL

API đã chuyển từ .19 sang .20. Nhóm DNS bảo bản ghi đã đúng nhưng ứng dụng vẫn đi tới địa chỉ cũ.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Máy a dùng hosts trước DNS. Server .53 cache record từ .20, cùng mạng 192.168.1.0/24. File hosts ở /tmp/exam được mount riêng vào sandbox. Sau khi sửa chạy `cp hosts hosts.active` để nạp lại cấu hình.

Ứng dụng → getaddrinfo → NSS → hosts hoặc resolver → cache → authoritative server

So `./lab a getent ahostsv4 api.shop.test` và `./lab a dig +short @192.168.1.53 api.shop.test`. Xem `cat hosts` và dòng hosts trong nsswitch.conf.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. getent và dig là hai IPv4 ban đầu, source chọn files/dns cho nguồn getent ưu tiên.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Xóa riêng dòng api.shop.test trong hosts, nạp lại như trên, giữ localhost. Thử `./lab a curl -m 2 http://api.shop.test:8080/` và getent.

**Tự kiểm tra** — Không override, DNS .53, localhost còn nguyên, getent và HTTP đúng.

Chạy `./lab a bash flip` một lần để hỏi cache, đổi zone gốc rồi hỏi gốc và cache ngay sau đó. Sau 11 giây chạy `./lab a dig @192.168.1.53 cache.shop.test +noall +answer`. Điền before, origin, final là IP cũ, IP gốc mới và IP cache sau TTL trong `q3.txt`.

**Tự kiểm tra** — Ghi đúng ba IP, cache và gốc thực sự trả record mới. Chạy `cat q3.txt` và đối chiếu bằng chứng.
