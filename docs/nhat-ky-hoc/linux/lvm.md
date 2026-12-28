# LVM · Còn 150 GiB mà MySQL vẫn có thể hết chỗ

[← Nhật ký học](../README.md)

**27/12/2026 · Chủ đề mở rộng sau [Linux 03](linux-003.md)**

Mình hỏi thêm về LVM sau khi học inode và dung lượng đĩa. Filesystem ở Linux 03 là tmpfs. Ví dụ dưới đây là bài tập giả định, chưa thao tác trên ổ thật.

## Dữ liệu đi qua những lớp nào?

~~~text
Ổ đĩa hoặc phân vùng → PV → VG → LV → ext4 hoặc XFS → mount point → file
                       pvs  vgs  lvs   df -hT          findmnt -T
~~~

- **Physical Volume** là thiết bị được LVM quản lý, có thể dùng cả đĩa hoặc một phân vùng.
- **Volume Group** gộp các PV. `VFree` là dung lượng chưa cấp cho LV. LVM cấp phát theo các đơn vị gọi là extent.
- **Logical Volume** là thiết bị block logic. Một LV kiểu linear có thể lấy các phần nằm trên nhiều PV.
- **Filesystem** quản lý file và inode. `df` tại một đường dẫn cho biết filesystem đang phục vụ đường dẫn đó.

## Ví dụ đã học

| Thiết bị | Phân bổ trong ví dụ |
|---|---|
| `/dev/sda1` | 100 GiB cho `/`, ngoài LVM |
| `/dev/sdb` | PV 200 GiB, đã cấp 200 GiB cho mysql |
| `/dev/sdc` | PV 300 GiB, cấp 150 GiB cho logs và còn trống 150 GiB trong vg0 |

Hai filesystem ext4 gồm `/var/lib/mysql` còn khoảng 2 GiB trên 200 GiB và `/var/log` còn khoảng 120 GiB trên 150 GiB. Hai con số ở `df` và `VFree` thuộc các lớp khác nhau.

**Thứ tự quan sát trên máy có LVM** — Xác định mount trước, lần ngược xuống LV và các PV.

~~~bash
findmnt -T /var/lib/mysql -o TARGET,SOURCE,FSTYPE
df -hT /var/lib/mysql
df -i /var/lib/mysql
lsblk -f
lvs --segments -o lv_name,seg_size,devices
vgs
pvs
~~~

Mở rộng đi theo chiều ngược lại. Nếu VG đủ chỗ, mở rộng LV rồi mở rộng filesystem tương ứng. ext4 dùng `resize2fs` trên thiết bị, XFS dùng `xfs_growfs` trên điểm mount. Nếu đã tăng LV thì kiểm tra kích thước từng lớp trước khi làm tiếp. Không cấp thêm cùng dung lượng lần hai.

## Bảy tình huống đã đặt ra · Chưa có câu trả lời của mình

1. Đếm PV, VG, LV. Còn bao nhiêu dung lượng VG để cấp phát?
2. MySQL có thể ghi thêm 50 GiB ngay lập tức không?
3. Có thể lấy phần còn trống của sdc để tăng mysql từ 200 lên 300 GiB khi sdb đã hết chỗ không?
4. `lvs` đã báo 300 GiB còn `df` vẫn báo 200 GiB. Kiểm tra và làm gì tiếp?
5. Nếu mysql trải trên cả hai PV theo kiểu linear rồi sdc hỏng, những gì bị ảnh hưởng? LVM tự phục hồi được không?
6. Giả sử `df -h` dùng 40%, `df -i` dùng 100%. Xử lý ENOSPC theo hướng nào?
7. Nếu reboot xong mount MySQL thất bại nhưng ứng dụng vẫn ghi vào thư mục đó, dữ liệu vào đâu? Lệnh nào xác nhận?

**Muốn học tiếp** — Mount, UUID, `/etc/fstab` và mở rộng cloud disk. [On-prem 03](../../../facilitator/assets/exams/onprem/003/assessment.json) có dữ liệu lưu trữ mô phỏng để luyện đọc đường dẫn.
