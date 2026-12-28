# Network 07 · Vì sao kết nối được cổng 443 mà Nginx chưa nhận GET?

[← Nhật ký học](../README.md)

**27/12/2026 · [Đề network-007](../../../facilitator/assets/exams/foundations/network-007/assessment.json)**

Q1 đã Verify **25/25**. Đã xem hai lỗi của Q2. Chưa có điểm Verify cho Q2 và Q3 ở lần kiểm tra gần nhất.

**Câu hỏi của mình** — Mình biết SNI nằm trong ClientHello, nhưng từ lúc TCP kết nối xong đến lúc Nginx đọc được đường dẫn thì hai bên đã trao đổi những gì?

## Q1 · Cùng IP, hai tên miền

Máy A `192.168.1.10` gọi máy B `192.168.1.20:443`. B chạy Nginx cho hai website. Mình đoán checkout dùng nhầm cert. Để kiểm tra, giữ nguyên IP và chỉ đổi SNI.

~~~bash
cd /tmp/exam
./lab a openssl s_client -connect 192.168.1.20:443 -servername checkout.shop.test </dev/null 2>/dev/null |
  openssl x509 -noout -issuer -ext subjectAltName
~~~

Lặp lại với `-servername admin.shop.test`. Kết quả quan sát trước khi sửa như sau.

| SNI máy A gửi | SAN máy B trả | CA ký | Khớp tên? |
|---|---|---|---|
| `checkout.shop.test` | `admin.shop.test` | `CKX-Lab` | Không |
| `admin.shop.test` | `admin.shop.test` | `CKX-Lab` | Có |

Hai chứng chỉ trả về có cùng fingerprint. Khi đọc `proxy.conf`, mình thấy **chính block checkout cũng trỏ tới `admin.pem` và `admin.key`**. Nginx có thể chọn đúng block theo SNI mà vẫn trả sai cert. Chỉ nhìn cert trả về chưa đủ để kết luận client quên gửi SNI.

## Sáu câu mình đã trả lời

### 1. Curl có gửi GET khi tên trên chứng chỉ sai?

**Lúc đầu** mình chỉ nghĩ tới nguyên nhân cấu hình nhầm cert, chưa hiểu đề hỏi hành động tiếp theo của client.

**Sau khi xem trace**, curl đóng kết nối khi xác minh thất bại. TCP đã kết nối, Nginx đã gửi cert, còn `GET /` chưa xuất hiện. Vì vậy access log HTTP có thể trống.

### 2. Khi nào Nginx biết mình đang truy cập website nào?

**Mình trả lời** hai website có thể chung Load Balancer, nên cần SNI ở ClientHello. Mình cũng nhắc đến host và path.

**Điểm cần tách** là thời điểm đọc từng trường. Đây là luồng kết nối mới dùng TLS 1.2 và ECDHE trong lab, rút gọn từ trace.

~~~text
Máy A                                         Nginx trên B
  |--- SYN, SYN-ACK, ACK giữa hai máy ------------|  IP và port
  |--- ClientHello, SNI checkout.shop.test ------>|  Chọn cấu hình TLS
  |<-- ServerHello ------------------------------|  Thống nhất TLS và bộ mã
  |<-- Certificate, ServerKeyExchange có chữ ký --|  Danh tính và tham số khóa
  |<-- ServerHelloDone --------------------------|
  |--- ClientKeyExchange ----------------------->|  Hai bên tính khóa phiên
  |<-- ChangeCipherSpec, Finished hai chiều ---->|  Kiểm tra trao đổi
  |    curl hoàn tất xác minh tên trong lần thử có ca.pem
  |--- GET / và Host --------------------------->|  Chỉ khi xác minh thành công
~~~

Server ký thông tin trao đổi khóa, client kiểm tra bằng public key trên cert. Hai bên dùng khóa phiên để bảo vệ dữ liệu HTTP. Sau khi giải mã request, Nginx mới đọc được đường dẫn. Luồng minh họa trước đó dùng TLS 1.3, còn kết nối thực tế báo `SSL connection using TLSv1.2`. Xem [thứ tự bản tin TLS 1.2](https://www.rfc-editor.org/rfc/rfc5246.html#section-7.3).

### 3. Wildcard `*.shop.test` bao phủ những tên nào?

**Mình chọn A, B, C.** Cần bỏ C. Dấu `*` chỉ khớp một nhãn bên trái theo [quy tắc wildcard](https://www.rfc-editor.org/rfc/rfc9525.html#section-6.3).

- A, B khớp với `admin.shop.test` và `checkout.shop.test`.
- C có hai cấp là `api.checkout.shop.test`. D là `shop.test`, thiếu một cấp. E là địa chỉ IP, cần IP SAN tương ứng.

### 4. Cert đúng tên nhưng máy A chưa tin CA nội bộ?

**Mình đoán** curl có thể trả nội dung kèm cảnh báo. Với cấu hình mặc định của bài, curl dừng và trả mã thoát 60. `--cacert ca.pem` cung cấp CA cho lần gọi đó, curl vẫn kiểm tra tên trong URL. Xem [xác minh chứng chỉ của curl](https://curl.se/docs/sslcerts.html).

### 5. Có thể dùng `-H 'Host: checkout.shop.test'` với URL là IP?

**Mình đoán không**, nhưng chưa giải thích được. HTTP Host được gửi quá muộn để chọn chứng chỉ. Khi URL chứa IP, curl xác minh IP đó. Dùng [`--resolve`](https://everything.curl.dev/usingcurl/connections/name.html) để chọn IP kết nối mà vẫn giữ tên trong URL cho SNI, xác minh tên và HTTP Host.

### 6. Có file `checkout.pem` thì giả làm server được chưa?

**Mình trả lời chưa**, vì thiếu private key. Cần nhớ hai chữ ký khác nhau. CA ký chứng chỉ để xác nhận danh tính gắn với public key. Server dùng private key tương ứng ký thông tin trao đổi khóa của phiên này. Client có thể nhận bản sao cert công khai mà vẫn kiểm tra được bằng chứng sở hữu khóa.

## Q2 · Hai lần curl cùng lỗi 60

~~~bash
cd /tmp/exam
./lab a curl -v --resolve checkout.shop.test:443:192.168.1.20 https://checkout.shop.test/
./lab a curl -v --cacert ca.pem --resolve checkout.shop.test:443:192.168.1.20 https://checkout.shop.test/
wc -l access.txt
~~~

| Thử nghiệm | Dòng quyết định trong trace | Kết luận |
|---|---|---|
| Kho CA mặc định | `unable to get local issuer certificate` | `first=trust` |
| Thêm `ca.pem` | `subjectAltName does not match checkout.shop.test` | `second=hostname` |

Cả hai thất bại khi xác minh TLS, nên `phase=tls`. Lần hai có cả `Finished` và dòng báo TLS 1.2 rồi curl vẫn từ chối tên. Cả hai lần đều thiếu `> GET /` và `access.txt` giữ nguyên 0 dòng. Mã 60 là mã thoát của curl.

**Điểm học tiếp** — Giữ cấu hình hiện tại để thử admin làm đối chứng. Tìm `> GET /`, `< HTTP/1.1 200 OK` và dòng mới trong access log, sau đó hoàn thiện `q2.txt` và Verify Q2.

~~~bash
./lab a curl -v --cacert ca.pem --resolve admin.shop.test:443:192.168.1.20 https://admin.shop.test/
tail access.txt
~~~

**Q3 chưa xác nhận** — Chỉ đổi cặp cert và key trong block checkout, kiểm tra cấu hình rồi reload như đề. Đích cần kiểm chứng là checkout và admin trả đúng nội dung, tên lạ bị từ chối. Không ghi nội dung private key vào sổ.

## Sáu tình huống tiếp theo · Chưa trả lời

1. Curl mặc định lỗi issuer, thêm `company-ca.pem` thì được 200. Có cần thay cert Ingress không?
2. Đã tin CA nhưng SAN sai cho payment. Kiểm tra gì trong Ingress và Secret? Có cần restart Pod không?
3. Thêm `-k` thì được HTTP 200. Điều gì bị bỏ qua? Dữ liệu còn được mã hóa không?
4. TLS đã xác minh được nhưng nhận 502. Nên lần theo request đến thành phần nào?
5. Với `https://checkout.shop.test/api/orders`, IP, port, domain, method và path xuất hiện ở bước nào?
6. Nếu cert hết hạn, TCP, quá trình nhận cert, HTTP GET và backend sẽ đi được tới đâu?

Ôn liền mạch với [DNS và NSS](network-005.md) và [TCP handshake](network-004.md).
