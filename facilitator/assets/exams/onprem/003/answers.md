# On-prem 03 • Linux • Còn 38 GiB vẫn ENOSPC

Lần theo partition, LVM và mount bị sai sau reboot. Sửa fstab mẫu và quyền đọc file cho tiến trình non-root.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Topology và lỗi inode là dữ liệu mẫu. Quyền file thực hành thật trong /tmp/exam.

```bash
cd /tmp/exam
```

## Q1. Khoanh vùng filesystem

Dùng `storage.txt`. Ghi `source` đang chứa file mới dưới /srv/orders, `exhausted` (bytes/inodes/extents), `partition` backing cho LV đích (đường dẫn /dev), `free_gib` còn trong VG và `dir` chứa nhiều inode nhất theo hồ sơ. Dùng `q1.txt`.

```bash
cat storage.txt
printf '%s\n' source=/dev/vda1 exhausted=inodes dir=/srv/orders/sessions partition=/dev/vdb2 free_gib=16 > q1.txt
```

**mount lỗi → ghi vào root → cạn inode**

df -h chỉ đo block. df -i và findmnt -T xác nhận nơi ghi thật. Mở rộng LV khác sẽ không cấp thêm inode cho root. Giữ file cần khôi phục và đối chiếu dữ liệu ở cả hai cây trước khi mount.

**Nếu xóa một file 10 GiB thay vì 100.000 file nhỏ thì giải phóng bao nhiêu inode?**

Với file thường chỉ có một hard link và không còn mở, xóa file lớn chỉ thu lại một inode. Kiểm tra chính sách giữ session và tránh dọn nhầm dữ liệu chưa được chuyển về volume.

## Q2. Khôi phục điểm gắn

Chỉnh `fstab` mẫu, giữ root. Dùng UUID filesystem của LV, mount bắt buộc /srv/orders với ext4, đúng ba option defaults,nodev,nosuid, dump 0 và fsck pass 2. Đọc `storage.txt` để biết mount cứu hộ. Không mount thật.

```bash
sed -i '2cUUID=9a101337-2244-4175-88aa-01aa11224455 /srv/orders ext4 defaults,nodev,nosuid 0 2' fstab
findmnt --fstab --tab-file ./fstab
```

**partition → PV LVM → VG → LV → ext4 → mount**

Dùng UUID ext4 chứ không dùng UUID PV LVM. Trên máy thật dừng writer, sao lưu và hợp nhất file phát sinh ở root, tháo mount cứu hộ trước khi gắn lại. Thêm RequiresMountsFor=/srv/orders vào unit của writer để tránh ghi nhầm.

**Mount lại ngay sẽ làm gì với file đã ghi nhầm ở root?**

Mount che các file phía dưới nhưng chúng vẫn chiếm inode trên root. Phải dừng writer, lưu và hợp nhất các bản ghi trước khi đưa mount vào sử dụng. Tránh ghi đồng thời qua đường cứu hộ.

## Q3. Cho phép đọc, cấm liệt kê

File `spool/queue` do UID 1200 quản lý. Nhóm GID 2300 chỉ được đi xuyên thư mục và đọc file đã biết tên, không được liệt kê hoặc ghi. Owner có toàn quyền thư mục và rw trên file. Others không có quyền. Đặt owner và group cho cả hai, giữ nguyên dữ liệu.

```bash
ls -ldn spool spool/queue
chown 1200:2300 spool spool/queue
chmod 710 spool
chmod 640 spool/queue
stat -c '%u:%g %a %n' spool spool/queue
```

**UID/GID → traverse → read**

Bit x trên thư mục cho phép tra tên, bit r cho phép liệt kê. Với volume trong Pod cần đối chiếu cả UID, nhóm bổ sung, fsGroup và cách driver áp quyền. Kiểm tra bằng tài khoản root có thể che lỗi.

**Vì sao file có mode 0640 nhưng tiến trình đúng nhóm vẫn có thể nhận Permission denied?**

Cần quyền traverse ở mọi thư mục cha và đúng nhóm thực tế trong tiến trình. Có thể kiểm tra bằng namei -l trên máy có công cụ, đối chiếu /proc/PID/status và ACL nếu có.
