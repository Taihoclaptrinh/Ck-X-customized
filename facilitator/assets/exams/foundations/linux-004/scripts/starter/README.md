Linux 04 • Quyền traverse, ACL và SGID

Agent cần đọc một file cấu hình đã biết tên. Nhóm vận hành muốn cùng sửa dữ liệu, tài khoản guest không được đọc.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Thư mục conf có app.ini. Dùng UID số 2101 cho agent, 2102 và 2103 cho ops, 2104 cho guest. Chạy thử dưới UID bằng `./lab setpriv --reuid=2101 --regid=2101 --clear-groups cat conf/app.ini`. Ops dùng GID 2200. Chỉ sửa trong /tmp/exam.

UID và group → quyền traverse từng thư mục → ACL và mask → quyền trên file

Xem `namei -l conf/app.ini` và `getfacl -n conf conf/app.ini`. Agent cần đi qua thư mục nhưng không liệt kê được, chỉ đọc file đã biết tên.

**Nộp kết quả** — Sửa `q1.txt`, điền mỗi giá trị sau dấu bằng, giữ nguyên tên khóa. dir và file là mode ACL tối thiểu cho agent dạng rwx, dùng dấu - cho quyền không cấp.

**Tự kiểm tra** — Đủ và đúng các trường trong q1.txt. Chạy `cat q1.txt` và đối chiếu bằng chứng.

Dùng `setfacl -m` cấp ACL riêng UID 2101 trên conf và app.ini. Giữ owner root, group và other không có quyền. Thử đọc và liệt kê với agent, đọc với guest.

**Tự kiểm tra** — Chỉ agent đọc được checkout qua tên đã biết, không ghi, không liệt kê.

Đặt group 2200 và mode 2770 cho shared. Từ UID 2102, GID 2200 dùng umask 0007 tạo shared/order với nội dung ok. Cho 2103 cùng GID sửa được. Guest bị chặn. Kiểm tra bằng `stat shared shared/order`.

**Tự kiểm tra** — SGID, group, owner và quyền thực tế của file đúng 0660.
