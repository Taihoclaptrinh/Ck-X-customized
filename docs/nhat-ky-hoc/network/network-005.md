# Network 05 · Dig đúng IP mà curl vẫn gọi nhầm máy

[← Nhật ký học](../README.md)

**27/12/2026 · [Đề network-005](../../../facilitator/assets/exams/foundations/network-005/assessment.json)**

## Lượt đầu · Mình nghĩ phải chờ 24 giờ

Trong lab, `api.shop.test` đã chuyển từ `192.168.1.19` sang `192.168.1.20`. Máy A có `hosts: files dns` và còn dòng cũ trong `/etc/hosts`.

| Câu | Câu trả lời ban đầu | Điều đã làm rõ |
|---|---|---|
| 1. Hai công cụ trả gì? | `getent` ra .19, `dig` ra .20, chưa giải thích được dig | `getent` theo NSS. `dig @192.168.1.53` hỏi DNS server chỉ định. |
| 2. Curl có truy vấn DNS cho IPv4 này? | Chưa biết | Trong cấu hình bài, `files` đã tìm thấy nên không cần truy vấn bản ghi A. |
| 3. DNS chết có chuyển sang NSS? | Mình nghĩ DNS lỗi thì tìm qua NSS | NSS đã điều phối từ đầu. Máy vẫn có thể lấy .19 từ hosts. |
| 4. Nếu `hosts: dns files`? | Chưa biết | Khi DNS trả thành công thì .20 được chọn trước. |
| 5. Chờ 24 giờ sẽ cập nhật? | Mình nghĩ DNS cần 24 giờ | Dòng tĩnh trong hosts không có TTL. Chờ thêm cũng không tự xóa nó. |
| 6. Sửa ở đâu? | Lúc đầu chưa rõ, sau đó định đổi thứ tự NSS | Chỉ bỏ dòng override của API sẽ giới hạn ảnh hưởng trong đúng tên cần sửa. |

## Lượt hai · Tự kể lại luồng

- Mình dự đoán máy A mở TCP tới `10.0.0.1` nếu tên cần tìm đã map về đó trong hosts. Đúng với thứ tự ưu tiên đang xét.
- Khi đổi ví dụ sang `facebook.com` và không thấy tên trong hosts, mình đã lần được đến `/etc/resolv.conf` và nameserver `192.168.1.53`. File cấu hình cho biết hỏi máy nào, resolver mới là thành phần gửi truy vấn.
- Quay lại lab, mình giải thích được vì sao DNS tắt mà vẫn ra .19. **Phân giải được IP và kết nối thành công là hai việc riêng**. Ứng dụng ở .19 đã dừng.
- Mình hỏi “phương án 3 là gì?”. Đó là bỏ mapping cũ để lần sau DNS đổi thì ứng dụng có thể theo DNS, giữ nguyên các tên khác như localhost.

## Q1–Q3 · Cách tự phân biệt khi gặp lại

~~~bash
cd /tmp/exam
./lab a grep '^hosts:' /etc/nsswitch.conf
./lab a cat /etc/hosts
./lab a getent ahostsv4 api.shop.test
./lab a dig +short @192.168.1.53 api.shop.test
./lab a curl -4 -v -m 2 http://api.shop.test:8080/
~~~

**Q2** — Sau khi ghi nhận trạng thái cũ, sửa file `hosts` của lab rồi `cp hosts hosts.active` để sandbox nhận thay đổi. Đối chiếu `getent` với dòng `Trying` của curl.

**Q3** — Tên thử TTL là `cache.shop.test`. Bài dùng `.53` làm cache và `.20` làm nguồn. Theo kịch bản, chạy `./lab a bash flip` một lần. Nguồn đổi từ .19 sang .20, cache có thể còn .19. Sau 11 giây, hỏi lại với `./lab a dig @192.168.1.53 cache.shop.test +noall +answer`. TTL của bài là 10 giây. Đây là kết quả dự kiến khi làm lại, phiên cũ đã kết thúc lúc ôn Q2–Q3.

**Còn muốn thử** — Nếu giảm TTL từ 86400 xuống 60 ngay lúc chuyển IP thì cache cũ còn tác dụng bao lâu? Nếu DNS mới đã đúng mà app dùng lại kết nối TCP cũ thì sao?

[Từ IP sang TCP](network-004.md) · [Giữ tên miền nhưng ép IP với --resolve](network-007.md)
