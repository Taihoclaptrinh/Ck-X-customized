Network 06 • HTTP Host, route và keep-alive

Proxy trả 404 cho checkout mặc dù backend trả 200. Sau khi sửa route, client mở quá nhiều kết nối.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

B 192.168.1.20:8080 chạy Nginx. Backend Python ở 127.0.0.1:9000 trên b. Sau mỗi lần sửa proxy.conf chạy `./lab b nginx -p /tmp/exam/ -c proxy.conf -t` rồi `./lab b nginx -p /tmp/exam/ -c proxy.conf -s reload`. Xem `tail access.txt` (connection, host, method, URI, status, upstream_status).

TCP → Host chọn virtual host → method và path → upstream → status, headers, body

So `./lab a curl -i http://192.168.1.20:8080/health` và cùng lệnh thêm `-H "Host: shop.test"`. Dùng access.txt và `cat proxy.conf` để tìm nơi sinh lỗi.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. ip và name chọn proxy/backend theo nơi tạo 404 khi gọi IP và khi dùng Host đúng. path ghi đường dẫn sai upstream nhận.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Chỉ sửa proxy_pass trong location /health để chuyển nguyên URI. Nạp lại, gọi GET /health và POST /orders bằng `-d test` với Host shop.test. Thử Host lạ.

**Tự kiểm tra** — GET 200 ready từ upstream, POST 201 created, host lạ trả 404.

Trong cùng một lệnh curl HTTP/1.1, truyền URL /health hai lần. Thử lại với Connection: close. Chạy `./lab a bash compare` sau khi sửa để lưu bốn dòng access vào `reuse.txt`. So cột đầu.

**Tự kiểm tra** — Hai request đầu dùng chung connection, cặp sau tách kết nối, cả bốn có 200 từ backend.
