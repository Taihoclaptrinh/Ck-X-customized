# Linux 05 • Systemd sau reboot

API khởi động trước khi file cấu hình sẵn sàng. Chạy lại bằng tay thì thành công.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Mô phỏng trên boot.txt và hai file unit trong /tmp/exam. Không chạy systemctl trên jumphost. prepare.service tạo /run/shop.ini khi hoàn thành.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Dựng timeline

Xem `cat boot.txt api.service prepare.service`. Đọc thời điểm lỗi và thời điểm cấu hình sẵn sàng.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. error và ready là giây chính xác có hai chữ số thập phân, errno là tên lỗi viết hoa.

~~~bash
printf '%s\n' error=1.32 ready=2.40 errno=ENOENT > q1.txt
~~~

API đọc file trước khi prepare hoàn tất. Restart tay có thể che mất race.

## Q2. Sửa dependency

Sửa api.service. Trong [Unit] thêm cả yêu cầu bắt buộc và thứ tự sau prepare.service. Giữ User, ExecStart và các section. Dùng mỗi directive một lần.

~~~bash
sed -i '/^Description=/a Requires=prepare.service\nAfter=prepare.service' api.service
~~~

Requires yêu cầu dependency. After điều khiển thứ tự.

## Q3. Kiểm tra restart

Trong [Service] sửa Restart để chỉ thử lại khi lỗi và thêm RestartSec đúng 5s. Điền `q3.txt` với exit0 và exit1 chọn restart hoặc stop khi chương trình tự thoát. Đọc lại `cat api.service`.

~~~bash
sed -i 's/^Restart=no/Restart=on-failure\nRestartSec=5s/' api.service
printf '%s\n' exit0=stop exit1=restart >q3.txt
~~~

Đây là kiểm tra unit tĩnh. Trên VM cần daemon-reload, thử restart và đọc journalctl -u api -b.

## Phỏng vấn

After có tự kéo prepare vào transaction không?

After quy định thứ tự khi cả hai cùng được lên lịch. Requires kéo dependency vào. Với oneshot này, hoàn tất thành công mới đảm bảo file đã được tạo. Trên jumphost PID 1 là bash.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
