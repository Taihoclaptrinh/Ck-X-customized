# Linux 03 · Xóa log rồi vì sao df không giảm?

[← Nhật ký học](../README.md)

**27/12/2026 · [Đề linux-003](../../../facilitator/assets/exams/foundations/linux-003/assessment.json)**

## Mình vướng ở chỗ tạo lại file cùng tên

Mình đã hiểu `rm` gỡ tên, Java vẫn ghi qua file descriptor (FD) cũ. Nhưng mình nghĩ khi `touch` lại đúng tên đó, Java sẽ tự tìm đường dẫn mới. Mình cũng hỏi cách lấy lại hoặc giải phóng dữ liệu cũ.

~~~text
Ban đầu           payment.log → inode A ← FD 7 của Java
Sau rm                          inode A ← FD 7 của Java
Sau touch         payment.log → inode B
                                inode A ← FD 7 của Java
~~~

Hàm mở file tra đường dẫn để lấy FD. Những lần `write(fd, ...)` dùng tham chiếu đang mở. Nếu ứng dụng giữ FD thì chỉ khi đóng rồi mở lại đường dẫn, nó mới chuyển sang file mới. Một số thư viện log tự phát hiện rotation và mở lại, cần xem hành vi cụ thể.

## Sáu câu đã trả lời

| Tình huống | Mình nghĩ | Sau khi đối chiếu |
|---|---|---|
| 1. Xóa log Java đang ghi | FD vẫn mở, tiếp tục ghi inode cũ | Đúng, tên biến mất và block vẫn chiếm chỗ. |
| 2. Tạo lại tên file | Java tự kiểm tra lại tên | Tạo file mới không thay đổi FD đang mở. |
| 3. A và B giữ cùng file 30 GB, A thoát | Chưa giải phóng vì B còn giữ | Đúng, phải xét cả tham chiếu còn mở và số hard link. |
| 4. `df -h` dùng 35%, `df -i` dùng 100% | Có thể cạn inode | Đúng. Tìm nơi sinh nhiều file nhỏ và chính sách dọn phù hợp. |
| 5. Load 35, CPU 12%, await 800 ms, aqu-sz 120 | Nghi stuck I/O | Hợp lý. Xem thiết bị có độ trễ cao và thread ở D. |
| 6. Hai tên `app.log` và `backup.log` cùng trỏ inode 20 GB | Mình tưởng xóa một tên mất cả hai | Xóa một tên làm số link giảm 2 → 1. Tên kia vẫn mở được toàn bộ dữ liệu. |

## Bằng chứng từ phiên lab

~~~bash
cd /tmp/exam
./lab df -B1 disk
./lab du -B1 disk
./lab df -i disk
./lab ls -l /proc/$(cat writer.pid)/fd
~~~

Trong lần đo, tmpfs có dung lượng 32 MiB, `df` thấy 8 MiB đã dùng, `du` thấy 0. Writer PID 6 giữ FD 3 tới `checkout.log (deleted)`. Dùng đúng số FD quan sát được ở phiên mới.

~~~bash
./lab stat -Lc 'inode=%i links=%h bytes=%s' /proc/$(cat writer.pid)/fd/3
~~~

Output cũ là `inode=2 links=0 bytes=8388608`. `du` duyệt cây thư mục, `df` lấy số liệu filesystem gồm cả file không còn tên vẫn được mở.

**Muốn lấy lại dữ liệu** — Khi còn FD và đủ quyền đọc, có thể chép nội dung qua `/proc/<PID>/fd/<FD>` sang nơi còn dung lượng trước khi ứng dụng đóng FD. Nếu ứng dụng còn ghi, bản sao có thể thiếu phần cuối. Muốn thu hồi dung lượng thì cho ứng dụng đóng các tham chiếu cuối bằng cơ chế nó hỗ trợ, sau khi đã giữ dữ liệu cần thiết.

**Q3 còn để thực hành** — Lưu bằng chứng Q2 trước. Writer của bài có handler HUP đóng log cũ và mở lại. Khi thử, đối chiếu PID, dòng `reopened`, FD và `df`. Không mặc định Java hay ứng dụng nào khác cũng xử lý HUP theo cách đó.

## Thử lại · Chưa trả lời

Hai tên trỏ inode 999 chứa 10 GB, PID 100 giữ FD 3, PID 200 giữ FD 8. Tự lần theo số link, số tham chiếu và dung lượng sau mỗi bước.

1. Ban đầu link count là bao nhiêu?
2. Xóa tên thứ nhất, có thấy dữ liệu ghi thêm qua tên thứ hai?
3. Xóa nốt tên thứ hai, 10 GB đã được thu hồi chưa?
4. Tạo lại tên thứ nhất rồi PID 100 ghi thêm 5 GB qua FD cũ. File mới lớn bao nhiêu?
5. PID 100 thoát, còn đường nào để lấy lại dữ liệu?
6. PID 200 cũng thoát, giả sử hết tham chiếu thì sao?

[Học tiếp · LVM, dung lượng LV và filesystem](lvm.md)
