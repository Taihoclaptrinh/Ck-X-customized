# Network 02 · Khi nào cần đi qua gateway?

[← Nhật ký học](../README.md)

**26–27/12/2026 · [Đề network-002](../../../facilitator/assets/exams/foundations/network-002/assessment.json)**

## 26/12 · Bài thật và lần điền sai Q1

A có `192.168.1.10/28`, B có `192.168.1.20/24`, gateway là `192.168.1.1`. Cả ba cắm cùng bridge. Mình hỏi vì sao A coi B ở ngoài subnet mà B lại coi A ở trong.

- **Mình đã đoán** A đi thẳng tới cả `.13` lẫn `.16`. Với `/28`, nhóm đầu gồm 16 địa chỉ từ `.0` đến `.15`. Chỉ `.13` thuộc nhóm này. `.16` bắt đầu nhóm kế tiếp.
- **Mình chưa rõ vai trò gateway.** Mỗi máy tra bảng định tuyến của chính nó. Trong lab, A có route trực tiếp `.0/28` và default qua `.1`. A gửi đến `.20` qua gateway, còn B thấy `.10` thuộc `.0/24` nên có thể gửi thẳng.
- **Mình hỏi có phải luôn tìm route trước rồi mới qua gateway?** Trong bảng đang xét, Linux chọn route khớp có prefix dài nhất. Default `0.0.0.0/0` cũng là một route. Một route cụ thể cũng có thể chỉ định gateway. Nếu không có route dùng được, máy có thể báo unreachable.

| Trường | Mình đã điền | Sau khi đối chiếu |
|---|---|---|
| network | `192.168.1.10/28` | `192.168.1.0/28` |
| broadcast | `192.168.1.254` | `192.168.1.15` |
| via | `192.168.1.1` | `192.168.1.1` |

Q1 chấm cả ba trường cùng lúc. Từ **0/25** lúc đầu, lần kiểm tra tiếp theo ghi nhận **25/25**.

## Thử lại với /26

Giả sử A `.10/26`, B `.50/24`, C `.70/24`, chỉ có connected route và default.

| Câu hỏi | Mình trả lời | Điều rút ra |
|---|---|---|
| 1. Subnet của A? | `.0`, broadcast `.64`, 62 host | Broadcast là `.63`. `.64` là đầu subnet kế tiếp. |
| 2. A → B? | Đi thẳng | Đúng, `.50` thuộc `.0–.63`. |
| 3. A → C? | Qua gateway | Đúng, `.70` ngoài phạm vi trên. |
| 4. C → A? | Đi thẳng | Đúng, C dùng `/24`. |
| 5. Gateway tắt, A và B còn liên lạc? | Có | Đúng với kết nối trực tiếp hai chiều trong ví dụ. |
| 6. Gateway tắt, C ping A? | Mình nghĩ C ping A được | Echo Request có thể đến A, Echo Reply vẫn cần gateway. Ping không thành công. |

## 27/12 · Q2, đọc hai lần tcpdump

~~~bash
cd /tmp/exam
./lab a ip route get 192.168.1.20
./lab a ip neigh
./lab b ss -lnt
./lab a tcpdump -nneli eth0 'arp or tcp port 8080'
~~~

Trong terminal khác ở cùng thư mục, gọi `./lab a curl -m 2 http://192.168.1.20:8080/`.

**Lần 1** — Mình bắt được ARP hỏi ai giữ `.1`, sau đó thấy MAC `c2:52:fa:d1:23:70` của gateway. SYN có **IP đích .20, MAC đích của .1**, cùng sequence được gửi lại nhiều lần. B đang LISTEN nhưng gateway của lab không chuyển tiếp. Curl timeout. ARP thành công mới chứng minh tìm thấy next hop.

**Lần 2** — Mình thấy cả B và gateway bắt được SYN. Đọc lại đích mới phát hiện `.10:49756 → .1:8080`. Đây là một lần gọi khác. Port 8080 trên gateway không có listener, gateway trả `RST,ACK` với `ack=213973057` cho `seq=213973056`. Frame xuất hiện ở tcpdump của B chưa chứng minh socket B nhận được nó.

**Lỗi môi trường từng gặp** — Báo thiếu `/proc/18149/cmdline` sau khi jumphost khởi động lại. PID quản lý namespace đã cũ. Phiên đã được khôi phục lúc đó. Khi gặp lại, kiểm tra `cat setup.txt` và `./lab true`.

**Tự thử lại** — Sau khi A dùng `/24`, nếu cache trống thì A sẽ ARP IP nào? Trong SYN tiếp theo, trường nào thay đổi giữa MAC đích và IP đích?

[Tiếp theo · TCP, UDP và socket](network-004.md)
