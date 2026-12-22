# On-prem 01 • Linux • Load cao, CPU rảnh

Phân biệt nghẽn I/O và quota CPU. Đọc cgroup, PID namespace và nạp lại cấu hình không làm mất tiến trình.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Số liệu node là mẫu. Pod collector chạy thật.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n latency "$@"; }
```

## Q1. Tách hai nút thắt

Đọc `incident.txt`. Trong `q1.txt` ghi `pid` của process bị chặn, `state` (ký tự), `device` (tên kernel), `swap_io` (active/idle trong hai mẫu) và `throttled_pct` (% chu kỳ bị throttle trong khoảng đo, số nguyên). Vì sao kill -9 có thể chưa giải quyết được?

```bash
cat incident.txt
printf 'pid=708\nstate=D\ndevice=vdb\nswap_io=idle\nthrottled_pct=75\n' > q1.txt
```

**I/O vdb → D → load tăng | quota → throttling**

Load tính cả tác vụ ngủ không ngắt được. Signal có thể phải chờ I/O kết thúc. si/so bằng 0 dù swap đang chứa trang cũ. Chênh lệch 75/100 là tỷ lệ chu kỳ bị giới hạn, không phải 75% thời gian CPU bị mất.

**Nếu nâng limit CPU của collector, load của worker có nhất thiết giảm không?**

Không. Throttle của collector và thread D của uploader thuộc hai đường chờ khác nhau. Sau khi xử lý thiết bị, so lại b, wa và số thread D. Load 15 phút còn có thể cao một lúc.

## Q2. Từ PodSpec xuống kernel

Đọc `kubectl get pod collector -o yaml` và `/proc/1/ns` của cả hai container qua exec. Trong `q2.txt` ghi `net`, `pid` (same/different theo inode namespace), `quota_us` ứng với limit nếu period là 100000 µs và `memory_bytes` theo limit reader. So với cpu.max và memory.max nếu dùng cgroup v2.

```bash
k get pod collector -o yaml
for c in reader witness; do
  k exec collector -c "$c" -- sh -c 'readlink /proc/1/ns/net; readlink /proc/1/ns/pid'
done
k exec collector -c reader -- sh -c 'cat /proc/1/cgroup; cat /sys/fs/cgroup/cpu.max /sys/fs/cgroup/memory.max' 
printf 'net=same\npid=different\nquota_us=25000\nmemory_bytes=67108864\n' > q2.txt
```

**Pod → namespace mạng chung → hai PID 1 → cgroup riêng**

Hai PID 1 có thể thuộc hai không gian PID khác nhau. Request 50m phục vụ xếp lịch và trọng số CPU. Limit 250m tương ứng 1/4 chu kỳ. Cgroup cha cũng có thể giới hạn container.

**Nếu witness bind cùng IP và port với reader, tách PID namespace có ngăn xung đột không?**

Hai tiến trình dùng chung network namespace nên có thể tranh cùng socket. PID namespace chỉ điều khiển cách nhìn thấy tiến trình. Trong khi đó CPU quota có thể áp riêng từng container.

## Q3. Đổi mức thu thập khi đang chạy

Xem cách PID 1 bắt signal trong `collector.yaml`. Ghi dòng `verbose` vào `/tmp/next` trong reader, gửi signal thích hợp tới đúng PID để nạp lại. Giữ Pod, không sửa active trực tiếp. Đối chiếu log và số lần restart.

```bash
k exec collector -c reader -- sh -c 'echo verbose > /tmp/next; kill -HUP 1'
sleep 2
k logs collector -c reader
k exec collector -c reader -- cat /tmp/active
```

**SIGHUP → trap → nạp cấu hình → log**

HUP chỉ có ý nghĩa reload vì tiến trình đã đăng ký handler. TERM yêu cầu dừng, KILL không thể bị bắt. PID 1 ở đây là shell của reader.

**Nếu đổi ConfigMap qua biến môi trường rồi gửi HUP thì tiến trình có tự thấy giá trị mới không?**

Biến môi trường được cấp khi container khởi chạy. Handler ở đây chủ động đọc lại file. Với env, thường phải tạo Pod mới. Với file, cần bảo đảm file đã được cập nhật trước khi reload.
