Network 07 • TLS, SNI và CA

Khi client dùng tên checkout.shop.test, server trả chứng chỉ mặc định. Team đề xuất tắt xác minh TLS.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Tên máy đứng sau ./lab, ví dụ `./lab a ip route`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

B 192.168.1.20:443 có admin và checkout dưới shop.test. Dùng CA tạm ca.pem. Chỉ sửa proxy.conf. Không in key. Sau mỗi lần sửa proxy.conf chạy `./lab b nginx -p /tmp/exam/ -c proxy.conf -t` rồi `./lab b nginx -p /tmp/exam/ -c proxy.conf -s reload`. Xem `tail access.txt` (connection, host, method, URI, status, upstream_status).

TCP → ClientHello có SNI → server chọn certificate → client kiểm tra chain và tên → HTTP

Chạy `./lab a openssl s_client -connect 192.168.1.20:443 -servername checkout.shop.test </dev/null 2>/dev/null | openssl x509 -noout -issuer -dates -ext subjectAltName`. So với SNI admin.shop.test.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. san là FQDN trả về cho checkout, issuer là CN của CA, same chọn yes/no nếu cả hai nhận cùng tên.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Chạy `./lab a curl --resolve checkout.shop.test:443:192.168.1.20 https://checkout.shop.test/`, sau đó thêm `--cacert ca.pem`. Chưa sửa proxy.

**Nộp kết quả** — Sửa `q2.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. first và second dùng trust hoặc hostname theo lỗi mỗi lần. phase chọn tls/http cho tầng thất bại.

**Tự kiểm tra** — Đủ và đúng các trường trong q2.txt. Chạy `cat q2.txt` và đối chiếu bằng chứng.

Sửa ssl_certificate và ssl_certificate_key của checkout sang checkout.pem và checkout.key, giữ admin. Nạp lại. Dùng curl --resolve và --cacert cho cả hai và unknown.shop.test.

**Tự kiểm tra** — Hai site trả đúng nội dung, tên lạ thất bại với curl 60.
