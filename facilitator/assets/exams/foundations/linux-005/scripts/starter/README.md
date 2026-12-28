Linux 05 • Systemd sau reboot

API khởi động trước khi file cấu hình sẵn sàng. Chạy lại bằng tay thì thành công.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Mô phỏng trên boot.txt và hai file unit trong /tmp/exam. Không chạy systemctl trên jumphost. prepare.service tạo /run/shop.ini khi hoàn thành.

Boot target → dependency và ordering → ExecStart → exit code → chính sách restart

Xem `cat boot.txt api.service prepare.service`. Đọc thời điểm lỗi và thời điểm cấu hình sẵn sàng.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. error và ready là giây chính xác có hai chữ số thập phân, errno là tên lỗi viết hoa.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Sửa api.service. Trong [Unit] thêm cả yêu cầu bắt buộc và thứ tự sau prepare.service. Giữ User, ExecStart và các section. Dùng mỗi directive một lần.

**Tự kiểm tra** — Requires và After cùng trỏ prepare.service, dịch vụ vẫn chạy dưới shop.

Trong [Service] sửa Restart để chỉ thử lại khi lỗi và thêm RestartSec đúng 5s. Điền `q3.txt` với exit0 và exit1 chọn restart hoặc stop khi chương trình tự thoát. Đọc lại `cat api.service`.

**Tự kiểm tra** — Chính sách restart đúng và dự đoán đúng hai exit code. Chạy `cat q3.txt` và đối chiếu bằng chứng.
