Network 10 • Tự dựng mạng cho hai container

Hai tiến trình cần có IP riêng, cùng nghe port 8080 và liên lạc qua bridge. Không dùng Docker để dựng topology bên trong bài.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Chưa có red hay blue. Dùng `./lab ip` cho namespace ngoài của bài. Khi tạo xong, dùng `./lab red` hoặc `./lab blue` cho lệnh bên trong. Không sử dụng Docker hay NAT.

Process → socket trong netns → eth0 → veth peer → bridge học MAC → peer bên kia → socket đích

Dùng `./lab ip netns add` tạo red và blue. Bật lo ở cả hai. So `./lab red readlink /proc/self/ns/net` với blue. Xem `./lab ip netns list`.

**Tự kiểm tra** — Hai namespace có inode riêng và loopback UP.

Tạo bridge br-lab, hai cặp veth. Đầu ngoài vr nối eth0 trong red, vb nối eth0 trong blue. Gắn vr và vb vào bridge. Bật các link, đặt eth0 của red 10.44.0.10/24, blue 10.44.0.20/24. Kiểm tra `./lab bridge link` và ping giữa hai máy.

**Tự kiểm tra** — Bridge UP, hai port và peer đúng, IP /24 và ping thông.

Chạy `./lab red bash serve red` và `./lab blue bash serve blue` một lần. Từ red curl localhost:8080 và 10.44.0.20:8080. Hạ vb bằng `./lab ip link set vb down`, chạy `bash outage` lưu bằng chứng. Bật lại vb và xem `./lab bridge fdb show`.

**Tự kiểm tra** — Có bằng chứng ngắt link, hai HTTP cùng cổng hoạt động trở lại đúng hướng.
