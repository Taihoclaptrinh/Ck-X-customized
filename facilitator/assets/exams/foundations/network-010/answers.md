# Network 10 • Tự dựng mạng cho hai container

Hai tiến trình cần có IP riêng, cùng nghe port 8080 và liên lạc qua bridge. Không dùng Docker để dựng topology bên trong bài.

Làm tuần tự trên ckad9999. Chạy `cd /tmp/exam`. Giữ các file và kết quả đến cuối bài. Mọi lệnh tác động tiến trình, mount hoặc mạng phải qua `./lab`. Nếu thiếu dữ liệu, kiểm tra `cat setup.txt` và `./lab true` trước khi sửa.

Chưa có red hay blue. Dùng `./lab ip` cho namespace ngoài của bài. Khi tạo xong, dùng `./lab red` hoặc `./lab blue` cho lệnh bên trong. Không sử dụng Docker hay NAT.

Chạy một lần trong terminal của phiên học.

~~~bash
cd /tmp/exam
~~~

## Q1. Tạo hai network stack

Dùng `./lab ip netns add` tạo red và blue. Bật lo ở cả hai. So `./lab red readlink /proc/self/ns/net` với blue. Xem `./lab ip netns list`.

~~~bash
for n in red blue; do
  ./lab ip netns add "$n"
  ./lab "$n" ip link set lo up
done
~~~

Mỗi namespace có loopback, bảng route và tập socket riêng.

## Q2. Nối bridge

Tạo bridge br-lab, hai cặp veth. Đầu ngoài vr nối eth0 trong red, vb nối eth0 trong blue. Gắn vr và vb vào bridge. Bật các link, đặt eth0 của red 10.44.0.10/24, blue 10.44.0.20/24. Kiểm tra `./lab bridge link` và ping giữa hai máy.

~~~bash
./lab ip link add br-lab type bridge
./lab ip link set br-lab up
for n in red blue; do
  if [[ $n == red ]]; then dev=vr; last=10; else dev=vb; last=20; fi
  ./lab ip link add "$dev" type veth peer name eth0 netns "$n"
  ./lab ip link set "$dev" master br-lab
  ./lab ip link set "$dev" up
  ./lab "$n" ip addr add "10.44.0.$last/24" dev eth0
  ./lab "$n" ip link set eth0 up
done
~~~

Bridge học MAC của hai veth. Xem bảng FDB sau khi có traffic.

## Q3. Gửi request và gây lỗi

Chạy `./lab red bash serve red` và `./lab blue bash serve blue` một lần. Từ red curl localhost:8080 và 10.44.0.20:8080. Hạ vb bằng `./lab ip link set vb down`, chạy `bash outage` lưu bằng chứng. Bật lại vb và xem `./lab bridge fdb show`.

~~~bash
./lab red bash serve red
./lab blue bash serve blue
sleep .4
./lab ip link set vb down
bash outage
./lab ip link set vb up
~~~

Hạ vb chỉ làm mất đường tới blue. Socket loopback của red vẫn phục vụ.

## Phỏng vấn

Hai container trong cùng Pod có thể cùng bind 0.0.0.0:8080/TCP như ở đây không?

Thông thường chúng chia sẻ network namespace nên bind thứ hai xung đột nếu không có cơ chế chia sẻ socket. Ở đây red và blue có network stack riêng. Bridge chuyển frame theo MAC, router không cần tham gia cùng subnet.

## Làm lại

Để sửa một đáp án dạng file, thay giá trị rồi Verify lại. Để hoàn tác cả topology hoặc khôi phục PID ban đầu, lưu ghi chú bên ngoài rồi kết thúc phiên và mở lại lab.
