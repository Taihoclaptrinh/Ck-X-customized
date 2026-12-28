# Network 06 • HTTP Host, route và keep-alive

Proxy trả 404 cho checkout mặc dù backend trả 200. Sau khi sửa route, client mở quá nhiều kết nối.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

B 192.168.1.20:8080 chạy Nginx. Backend Python ở 127.0.0.1:9000 trên b. Sau mỗi lần sửa proxy.conf chạy `./lab b nginx -p /tmp/exam/ -c proxy.conf -t` rồi `./lab b nginx -p /tmp/exam/ -c proxy.conf -s reload`. Xem `tail access.txt` (connection, host, method, URI, status, upstream_status).

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Xác định ai trả lỗi

So `./lab a curl -i http://192.168.1.20:8080/health` và cùng lệnh thêm `-H "Host: shop.test"`. Dùng access.txt và `cat proxy.conf` để tìm nơi sinh lỗi.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. ip và name chọn proxy/backend theo nơi tạo 404 khi gọi IP và khi dùng Host đúng. path ghi đường dẫn sai upstream nhận.

~~~bash
printf '%s\n' ip=proxy name=backend path=/wrong > q1.txt
~~~

Dấu gạch ngang ở upstream_status cho thấy request đầu không gọi backend. 404 thứ hai đến từ đường dẫn proxy_pass gửi đi.

## Q2. Sửa route

Chỉ sửa proxy_pass trong location /health để chuyển nguyên URI. Nạp lại, gọi GET /health và POST /orders bằng `-d test` với Host shop.test. Thử Host lạ.

~~~bash
sed -i 's|9000/wrong|9000|' proxy.conf
./lab b nginx -p /tmp/exam/ -c proxy.conf -t
./lab b nginx -p /tmp/exam/ -c proxy.conf -s reload
sleep .5
~~~

Nginx giữ URI gốc khi proxy_pass không chỉ định URI thay thế trong location này.

## Q3. Chứng minh reuse

Trong cùng một lệnh curl HTTP/1.1, truyền URL /health hai lần. Thử lại với Connection: close. Chạy `./lab a bash compare` sau khi sửa để lưu bốn dòng access vào `reuse.txt`. So cột đầu.

~~~bash
./lab a bash compare
~~~

curl dùng lại TCP cho hai transfer trong một tiến trình khi server và client giữ kết nối.

## Phỏng vấn

HTTP 502 khác 504 như thế nào?

502 thường chỉ proxy không nhận được phản hồi upstream hợp lệ, 504 là chờ upstream quá hạn. Đọc log và thời gian upstream trước khi kết luận. Keep-alive cho phép dùng lại TCP nếu cả hai bên hỗ trợ.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
