# Network 05 • DNS, NSS và TTL

API đã chuyển từ .19 sang .20. Nhóm DNS bảo bản ghi đã đúng nhưng ứng dụng vẫn đi tới địa chỉ cũ.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Máy a dùng hosts trước DNS. Server .53 cache record từ .20, cùng mạng 192.168.1.0/24. File hosts ở /tmp/exam được mount riêng vào sandbox. Sau khi sửa chạy `cp hosts hosts.active` để nạp lại cấu hình.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Tách DNS khỏi NSS

So `./lab a getent ahostsv4 api.shop.test` và `./lab a dig +short @192.168.1.53 api.shop.test`. Xem `cat hosts` và dòng hosts trong nsswitch.conf.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. getent và dig là hai IPv4 ban đầu, source chọn files/dns cho nguồn getent ưu tiên.

~~~bash
printf '%s\n' getent=192.168.1.19 dig=192.168.1.20 source=files > q1.txt
~~~

getent dùng NSS. dig hỏi máy chủ DNS trực tiếp nên bỏ qua entry cũ trong hosts.

## Q2. Khôi phục ứng dụng

Xóa riêng dòng api.shop.test trong hosts, nạp lại như trên, giữ localhost. Thử `./lab a curl -m 2 http://api.shop.test:8080/` và getent.

~~~bash
sed -i '/api.shop.test/d' hosts
cp hosts hosts.active
~~~

Bỏ alias cũ để ứng dụng theo DNS khi có thay đổi mới.

## Q3. Theo dõi TTL

Chạy `./lab a bash flip` một lần để hỏi cache, đổi zone gốc rồi hỏi gốc và cache ngay sau đó. Sau 11 giây chạy `./lab a dig @192.168.1.53 cache.shop.test +noall +answer`. Điền before, origin, final là IP cũ, IP gốc mới và IP cache sau TTL trong `q3.txt`.

~~~bash
./lab a bash flip
sleep 11
printf '%s\n' before=192.168.1.19 origin=192.168.1.20 final=192.168.1.20 >q3.txt
~~~

Bài dùng TTL 10 giây. Resolver có thể trả record cũ đến khi cache hết hạn.

## Phỏng vấn

Vì sao sửa DNS rồi ứng dụng vẫn dùng IP cũ?

getent đi theo NSS của máy. dig hỏi DNS trực tiếp. Sau khi bỏ override, còn phải xét TTL, cache riêng của ứng dụng và kết nối HTTP được tái sử dụng.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
