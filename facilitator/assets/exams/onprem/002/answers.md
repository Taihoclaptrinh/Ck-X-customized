# On-prem 02 • Linux • Node mất liên lạc sau reboot

Đọc hai lần boot, sửa thứ tự khởi động runtime, phân biệt lệch giờ với certificate hết hạn và lên kế hoạch vá kernel.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Hồ sơ Ubuntu mô phỏng. Chỉ sửa bản sao trong thư mục bài tập.

```bash
cd /tmp/exam
```

## Q1. Race khi boot

So sánh hai lần boot trong `boot.txt`. Viết drop-in `10-runtime.conf` có [Unit] với quan hệ phụ thuộc bắt buộc và thứ tự với containerd.service. Thêm [Service] để tự khởi động lại khi lỗi sau 5s. Dùng một dòng riêng cho mỗi directive. Trong `q1.txt` ghi `gap_ms` từ lúc dial lỗi đến runtime ready và `reload` là động từ systemctl để đọc lại unit.

```bash
cat boot.txt
cat > 10-runtime.conf <<'EOF'
[Unit]
Requires=containerd.service
After=containerd.service
[Service]
Restart=on-failure
RestartSec=5s
EOF
printf 'gap_ms=4300\nreload=daemon-reload\n' > q1.txt
```

**boot → dependency → READY=1 → kubelet**

Requires kéo service vào transaction. After quy định thứ tự. Type=notify khiến systemd đợi thông báo sẵn sàng. Trên máy thật cần daemon-reload rồi start lại kubelet và đọc journal của boot hiện tại. Retry không sửa được endpoint sai.

**Nếu chỉ thêm After mà containerd bị disable, lần boot sau có chắc chạy được không?**

After không tự yêu cầu start containerd. Requires cùng After giúp kéo dependency vào và chờ startup. Nếu runtime khởi động nhưng sai đường dẫn socket, vẫn cần sửa endpoint chứ không chỉ retry.

## Q2. TLS sau khi kubelet lên lại

Đọc `access.txt`. Ghi `ssh_port`, `unit` được phép restart qua sudo (gồm .service), `offset_s` = giờ node trừ giờ chuẩn tính bằng giây, `protocol` (tcp/udp) và `port` của luồng phải mở tới time server. Dùng `q2.txt`.

```bash
cat access.txt
printf '%s\n' ssh_port=2222 unit=chrony.service offset_s=-720 protocol=udp port=123 > q2.txt
```

**ACL → NTP → clock → hiệu lực TLS**

Node chậm 12 phút. Chứng chỉ đã có hiệu lực theo bastion. Mở đúng luồng, xác minh chronyc tracking và timedatectl trước khi nghĩ tới rotate. Restart chrony đơn thuần không thay đổi ACL.

**Vì sao đổi certificate ngay lúc này có thể tái diễn lỗi?**

Certificate mới thường cũng có mốc bắt đầu hiệu lực. Nếu node còn chậm giờ, nó vẫn có thể từ chối cert mới. Sau khi khôi phục NTP, kiểm tra offset và log TLS cùng lúc.

## Q3. Cửa sổ vá kernel

Đọc `patch.txt`. Ghi `running`, `target` (đầy đủ phiên bản), `reboot` (yes/no để chạy target theo quy trình boot), `device` đang báo lỗi, `return` (cordoned/uncordoned ngay khi thấy lỗi). Dùng `q3.txt`.

```bash
cat patch.txt
printf '%s\n' running=6.8.0-44-generic target=6.8.0-49-generic reboot=yes device=nvme0 return=cordoned > q3.txt
```

**package → boot → kernel log → quyết định nhận tải**

rc chỉ còn cấu hình. Kiểm tra repository và bản vá bằng apt-cache policy, mô phỏng apt-get -s upgrade trước cửa sổ bảo trì. Sau drain và reboot, đối chiếu uname -r, journalctl -b -k, dmesg, đồng bộ giờ và trạng thái Ready. Khoanh vùng lỗi NVMe trước uncordon.

**Nếu kubelet báo Ready nhưng I/O timeout lặp lại thì nên đưa workload dữ liệu trở về chưa?**

Giữ cordon. Ready chỉ phản ánh các kiểm tra kubelet đang báo. Cần đánh giá đường lưu trữ, log lỗi theo khoảng thời gian và kiểm tra đọc ghi trên vùng thử riêng trước khi trả tải.
