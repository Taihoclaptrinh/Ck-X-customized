# Linux 04 • Quyền traverse, ACL và SGID

Agent cần đọc một file cấu hình đã biết tên. Nhóm vận hành muốn cùng sửa dữ liệu, tài khoản guest không được đọc.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Thư mục conf có app.ini. Dùng UID số 2101 cho agent, 2102 và 2103 cho ops, 2104 cho guest. Chạy thử dưới UID bằng `./lab setpriv --reuid=2101 --regid=2101 --clear-groups cat conf/app.ini`. Ops dùng GID 2200. Chỉ sửa trong /tmp/exam.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Khoanh vùng EACCES

Xem `namei -l conf/app.ini` và `getfacl -n conf conf/app.ini`. Agent cần đi qua thư mục nhưng không liệt kê được, chỉ đọc file đã biết tên.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. dir và file là mode ACL tối thiểu cho agent dạng rwx, dùng dấu - cho quyền không cấp.

~~~bash
printf '%s\n' dir=--x file=r-- > q1.txt
~~~

Quyền x cho phép tra cứu tên. Đọc danh sách cần r trên thư mục.

## Q2. Cấp quyền tối thiểu

Dùng `setfacl -m` cấp ACL riêng UID 2101 trên conf và app.ini. Giữ owner root, group và other không có quyền. Thử đọc và liệt kê với agent, đọc với guest.

~~~bash
setfacl -m u:2101:--x conf
setfacl -m u:2101:r-- conf/app.ini
~~~

ACL cấp quyền cho một UID và bị giới hạn bởi mask. Chạy thử bằng root sẽ bỏ qua nhiều kiểm tra.

## Q3. Chia sẻ file mới

Đặt group 2200 và mode 2770 cho shared. Từ UID 2102, GID 2200 dùng umask 0007 tạo shared/order với nội dung ok. Cho 2103 cùng GID sửa được. Guest bị chặn. Kiểm tra bằng `stat shared shared/order`.

~~~bash
chgrp 2200 shared
chmod 2770 shared
./lab setpriv --reuid=2102 --regid=2200 --clear-groups sh -c 'umask 0007; echo ok >shared/order'
~~~

Mode khởi điểm 0666 kết hợp umask 0007 cho 0660.

## Phỏng vấn

SGID trên thư mục khác SUID trên executable thế nào?

SGID thư mục giúp file mới kế thừa group. SUID trên executable phù hợp có thể đổi effective UID khi chạy. ACL mask giới hạn quyền hiệu lực của named user và group. Không tạo binary SUID trong bài.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
