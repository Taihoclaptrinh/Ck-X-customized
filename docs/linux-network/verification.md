# Kiểm tra 16 lab Linux và Network · 26/12/2026

Nguồn trên main, HEAD `41c85dc` cộng thay đổi chưa commit trong foundations, labs.json, jumphost/Dockerfile, question-service.js và tests/foundations.sh. Mỗi lab khai báo 1 worker. Setup và validator chạy cục bộ trên jumphost privileged Ubuntu 22.04, WSL2 6.6.87.1, Python 3.10.12, iproute2 5.15.0, iptables 1.8.7 nft, Nginx 1.18.0, OpenSSL 3.0.2, jq 1.6.

- Kiểm tra tĩnh mục 5 của AGENTS.md đạt cho 16 ID. Đối chiếu từng file scripts và shared trong tar của facilitator, config, đề, đáp án và prerequisites với source. Cả 16 gói trùng khớp.
- `bash facilitator/tests/foundations.sh` lấy gói đang phục vụ, tạo namespace và tmpfs riêng. Cả 48 tiêu chí trượt trước khi làm, đạt khi chạy đáp án theo thứ tự và đạt khi chấm lại cuối lab. Với câu nộp qN.txt, thay dòng đầu bằng giá trị sai cũng trượt. Mỗi lab có ba tiêu chí, lần lượt 25, 35 và 40 điểm. Đã kiểm tra PID quản lý thoát khi bỏ marker phiên. Cột thời gian chỉ đo script setup bằng SECONDS, 0s là dưới độ phân giải, chưa tính khởi động CK-X hay cluster.
- Ví dụ thử âm gồm HTTP timeout ở Network 02, DNAT chưa đủ để trả lời ở Network 09, report timeout trước khi mở ICMP ở Network 11. Đã sửa lỗi hai dnsmasq tranh pidfile và giữ tài khoản tcpdump trên image mới. Chạy lại Network 05 hai lượt riêng rồi chạy bộ gói cuối.
- Chromium mở trang thật, chọn Other, kiểm tra 16 lựa chọn và mô tả, gọi module web đang phục vụ để render 48 câu và dropdown. API danh mục trả 81 lab, Other có 72.
- Thử API Network 02 với image jumphost mới, SSH, facilitator và Redis tạm trên mạng Docker nội bộ. Dùng phản hồi giả cho restart VNC, thay prepare bằng bước tải tar và chạy setup, không tạo k3d. Phiên đến READY. Q1 trống 0 điểm, sau sửa Q1–Q3 đạt 25, 35, 40. GET questions giữ ba điểm, danh mục trả bestScore 100. Đã dọn stack thử. Không ghi vào Redis đang phục vụ.
- **Chưa kiểm tra** việc khởi tạo k3d, desktop noVNC, bấm Verify và F5 trọn phiên qua giao diện, API chấm 15 lab còn lại, mọi biến thể sai của lệnh và mức RAM đỉnh. Thay script hay tài nguyên chung cần chạy lại test tương ứng. Các hash bên dưới chỉ gồm scripts và shared theo mục 5.

| ID | Setup | SHA256 |
|---|---:|---|
| linux-001 | 0s | `4150f1e67c13842c4a98579428e935b41336e2c1e5ed0e52e77badb816c4ea43` |
| linux-002 | 0s | `624caec32193aa5efc67aaaa60fee89625b41942ca04b6471fd86cad1734afa5` |
| linux-003 | 1s | `648873ca832389285c510e2d23c5c52da237d29082709820fcb3d5755f676700` |
| linux-004 | 0s | `0de27beae670511a9d2719d4c186a26de76f6376f15f3c51a2d00d5f6fffa5f1` |
| linux-005 | 0s | `e709b12b36abba0c754f2df31a3d38df3fda6cc96164bbaa0217155315fdc0c4` |
| linux-006 | 0s | `16b0c6e67ba1a292343f0365adfb85e37581b09fc3028836252126007456c4f2` |
| network-002 | 0s | `ef1b29d6bcd0ed40f5fbab8e2076e14cf27b6fe30fa6429686217b9db9b7466a` |
| network-003 | 1s | `b3f96158b3a68222284268ca4025c8e33b958dd76bad5a98c79a6903ce0c9b44` |
| network-004 | 1s | `365d4b87c491acce626ad9e7fba07a4358219ef35c69d4aa49daa3469ea71ba4` |
| network-005 | 0s | `e9818f2c81990f7d6f01e73d0381053917c5d7269f537e7754043db2545cfc64` |
| network-006 | 1s | `6ad057655e0155d88f0e83f88bc44f694a48c6566f48d9e57bbfa4dd73c650a4` |
| network-007 | 0s | `6bcf17f3ca2d1a8c87b4bfc35a6ebe759b7d9de80a35a49f81646e2e0f29afc3` |
| network-008 | 1s | `4fc5cbb58057db387def10c9bd1626a1cae6d14a103393684ca1d75b88fb02b8` |
| network-009 | 0s | `047bb285c4d9f04f4cea4f39f839f8a9583566aacbd5b3a035f3a3a36ac64bcc` |
| network-010 | 1s | `b24d716f0ae28ff40e047bfc750655cf8b492d71dd2fd467d16160fb529abae2` |
| network-011 | 5s | `ef23cfe5e3d39cb134403fba84814cbeda7822e95d1d4058ba0e3a2b500315e6` |

27/12/2026 · Network 02 · Đã bỏ khóa thừa trong mẫu q2.txt. So tên khóa trước và sau khi ghi đáp án. Kiểm tra tĩnh, gói facilitator và chấm lại Q1–Q3 trong sandbox đạt.
