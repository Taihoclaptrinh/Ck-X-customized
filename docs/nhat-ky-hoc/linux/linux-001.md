# Linux 01 · Worker thoát rồi sao vẫn thấy PID?

[← Nhật ký học](../README.md)

**27/12/2026 · [Đề linux-001](../../../facilitator/assets/exams/foundations/linux-001/assessment.json)**

Mình đã mở bài và xem cách đọc cây tiến trình. Chưa ghi nhận câu trả lời cho bộ tình huống dưới đây.

~~~bash
cd /tmp/exam
./lab ps -eo pid,ppid,stat,ni,args --forest
~~~

Trong lần quan sát đó, supervisor có PID 4. Hai dòng con cùng PPID 4, một worker PID 6 ở trạng thái S, một PID 8 ở Z với `<defunct>`. Nếu làm lại, phải đọc PID mới từ output.

- **S** còn sống và đang ngủ có thể ngắt. **Z** đã thoát, kernel giữ thông tin để parent thu bằng `wait` hoặc `waitpid`.
- **Orphan** có parent cũ đã thoát. Một tiến trình còn sống có thể được init hoặc subreaper nhận.
- **Nice** thay đổi ưu tiên CPU tương đối. Trong bài, worker có handler TERM để ghi dấu trước khi thoát. Supervisor có handler USR1 gọi wait. Cần kiểm tra handler cụ thể trước khi gửi signal cho ứng dụng khác.

## Bài tự kiểm tra còn mở

Giả sử supervisor PID 100 có năm dòng con `101 S`, `102 R`, `103 Z`, `104 Z`, `105 D`.

1. Bao nhiêu child còn sống?
2. Worker 101 và 103 cùng không dùng CPU lúc đo. Chúng khác nhau thế nào?
3. Gửi SIGKILL cho 103 có dọn được dòng đó không?
4. Có 10.000 zombie dù CPU và RAM còn nhiều thì có nguy cơ gì?
5. PID 105 có chắc thoát ngay khi nhận SIGKILL?
6. Những PID nào đóng góp vào load tại mẫu này?
7. Nếu số zombie cứ tăng thì điều tra worker hay supervisor trước?

[Đối chiếu trạng thái D và load](onprem-001.md)
