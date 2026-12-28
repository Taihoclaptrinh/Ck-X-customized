# Network 04 · LISTEN rồi, tại sao vẫn bị từ chối?

[← Nhật ký học](../README.md)

**27/12/2026 · [Đề network-004](../../../facilitator/assets/exams/foundations/network-004/assessment.json)**

## Sáu câu về socket

Trên B, TCP bind `127.0.0.1:8080`, còn UDP bind `192.168.1.20:8080`. Mình đã liên hệ lỗi với handshake. Bước cần xem trước tiên là socket nào khớp với **giao thức, địa chỉ đích và port đích** trong network namespace đó.

| Câu | Mình nghĩ lúc đầu | Sau khi đối chiếu |
|---|---|---|
| 1. Vì sao cùng port? | Hai giao thức có vùng riêng? | Đúng. TCP và UDP có không gian port riêng. |
| 2. B gọi chính IP LAN của B lại lỗi? | Có thể TCP handshake thất bại | Listener chỉ bind loopback. Kể cả B gọi chính B qua địa chỉ LAN thì địa chỉ đích vẫn không khớp. TCP qua loopback cũng thực hiện handshake. |
| 3. A gọi `127.0.0.1`? | Về A | Đúng, về loopback trong network namespace A. |
| 4. Tại sao LISTEN mà bị refused? | Có mở nhưng kết nối fail | LISTEN thuộc một socket cụ thể. Trong bài không có listener TCP khớp `.20:8080` nên máy đích có thể trả RST. |
| 5. TCP bind `0.0.0.0` thì sao? | Có thể vào được | Đúng khi đường đi cho phép. Socket nhận kết nối tới các địa chỉ IPv4 cục bộ, kể cả IP LAN. |
| 6. Gửi UDP thành công chứng minh server sống? | Chưa rõ | Cần quan sát phản hồi hoặc kiểm tra bên nhận. UDP không có bước bắt tay xác nhận trước khi gửi. |

~~~bash
cd /tmp/exam
./lab b ss -lntu
./lab b curl -m 2 http://127.0.0.1:8080/
./lab a curl -m 2 http://192.168.1.20:8080/
./lab a python3 udp-client.py
~~~

## Mình đã mô tả lại TCP handshake thế nào?

Mình đã kể đúng thứ tự A chọn source port tạm, gửi SYN với SEQ 100, B phản hồi bằng SEQ 500 và ACK 101, A gửi ACK 501. Chỗ cần nói chính xác là **mỗi chiều có dãy số riêng**.

~~~text
A → B   SYN       seq=100                A chuyển sang SYN-SENT
B → A   SYN,ACK   seq=500  ack=101       B đang SYN-RECEIVED
A → B   ACK       seq=101  ack=501       A đã vào ESTABLISHED
                                         B nhận ACK hợp lệ mới ESTABLISHED
~~~

ACK 101 do B gửi nghĩa là B đang chờ số 101 của **A**. SYN và ACK là hai cờ trên cùng segment thứ hai. Trong ví dụ này A tự chọn port nguồn vì ứng dụng chưa bind trước.

## Mình hỏi có cộng LEN vào SEQ hay ACK không?

Có. Giả sử nhận liên tục, không mất gói. Mỗi byte dữ liệu tiến một số thứ tự, SYN và FIN mỗi cờ chiếm thêm một số. ACK thuần không chiếm số.

~~~text
A → B   seq=101  ack=501  len=200
B → A   seq=501  ack=301  len=0
~~~

B đã nhận các byte 101 đến 300. Gửi lại cùng đoạn dữ liệu vẫn dùng số cũ. Cờ ACK xác nhận số tiếp theo đang chờ, kể cả khi nhận sai thứ tự.

**Còn muốn thử** — Nếu A gửi FIN ngay sau 200 byte trên thì B ACK số nào? Khi server chủ động đóng sau HTTP/1.0, bên nào thường giữ TIME-WAIT?

[Đối chiếu SYN gửi lại và RST](network-002.md) · [Sau TCP là TLS](network-007.md)
