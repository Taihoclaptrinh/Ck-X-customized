# Network 07 • TLS, SNI và CA

Khi client dùng tên checkout.shop.test, server trả chứng chỉ mặc định. Team đề xuất tắt xác minh TLS.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

B 192.168.1.20:443 có admin và checkout dưới shop.test. Dùng CA tạm ca.pem. Chỉ sửa proxy.conf. Không in key. Sau mỗi lần sửa proxy.conf chạy `./lab b nginx -p /tmp/exam/ -c proxy.conf -t` rồi `./lab b nginx -p /tmp/exam/ -c proxy.conf -s reload`. Xem `tail access.txt` (connection, host, method, URI, status, upstream_status).

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. So chứng chỉ

Chạy `./lab a openssl s_client -connect 192.168.1.20:443 -servername checkout.shop.test </dev/null 2>/dev/null | openssl x509 -noout -issuer -dates -ext subjectAltName`. So với SNI admin.shop.test.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. san là FQDN trả về cho checkout, issuer là CN của CA, same chọn yes/no nếu cả hai nhận cùng tên.

~~~bash
printf '%s\n' san=admin.shop.test issuer=CKX-Lab same=yes > q1.txt
~~~

Nginx chọn sai cặp chứng chỉ ở virtual host checkout.

## Q2. Phân biệt trust và hostname

Chạy `./lab a curl --resolve checkout.shop.test:443:192.168.1.20 https://checkout.shop.test/`, sau đó thêm `--cacert ca.pem`. Chưa sửa proxy.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. first và second dùng trust hoặc hostname theo lỗi mỗi lần. phase chọn tls/http cho tầng thất bại.

~~~bash
printf '%s\n' first=trust second=hostname phase=tls > q2.txt
~~~

CA tin cậy giải quyết chain. Client vẫn so khớp tên URL với SAN trước khi gửi HTTP.

## Q3. Sửa chọn certificate

Sửa ssl_certificate và ssl_certificate_key của checkout sang checkout.pem và checkout.key, giữ admin. Nạp lại. Dùng curl --resolve và --cacert cho cả hai và unknown.shop.test.

~~~bash
sed -i '/server_name checkout/,/return 200 checkout/s/admin\./checkout./g' proxy.conf
./lab b nginx -p /tmp/exam/ -c proxy.conf -t
./lab b nginx -p /tmp/exam/ -c proxy.conf -s reload
sleep .5
~~~

SNI được gửi trong ClientHello. Mỗi site cần cert và private key tương ứng.

## Phỏng vấn

Vì sao sửa HTTP Host không giải quyết được lỗi TLS?

Server cần chọn chứng chỉ trong handshake, trước khi đọc HTTP Host. --resolve giữ tên URL cho SNI và hostname verification, chỉ thay địa chỉ kết nối.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
