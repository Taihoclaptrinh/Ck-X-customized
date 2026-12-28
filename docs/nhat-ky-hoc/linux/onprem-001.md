# On-prem 01 · Load cao nhưng CPU còn rảnh

[← Nhật ký học](../README.md)

**23/12/2026 · [Đề onprem-001](../../../facilitator/assets/exams/onprem/001/assessment.json)**

## Q1 · Tách hai sự cố

Dữ liệu mô phỏng của [incident.txt](../../../facilitator/assets/exams/onprem/001/scripts/starter/incident.txt) có 4 vCPU, load 12.80, CPU idle 33%, iowait 55%. Uploader PID 708 có 11 thread ở D, kernel báo lỗi I/O trên `vdb`. Collector ở cgroup khác bị giới hạn CPU.

| Mình đã trả lời | Điều rút ra sau khi hỏi lại |
|---|---|
| 1. `kill -9` ép tiến trình chết ngay, kill thường an toàn hơn. | SIGTERM cho ứng dụng cơ hội dọn dẹp. SIGKILL không thể bắt nhưng tác vụ đang chờ không ngắt được có thể chưa thoát ngay. |
| 2. Tăng CPU limit collector sẽ không giảm load, chưa biết vì sao. | Tăng quota có thể giúp collector. Các thread uploader vẫn chờ I/O trên `vdb`. |
| 3. Chưa hiểu vì sao CPU rảnh vẫn throttle. | Cgroup có ngân sách CPU riêng. Trong 100 chu kỳ mới có 75 chu kỳ từng bị throttle. Không thể suy ra mất 75% thời gian CPU. |
| 4. Swap dùng 318 MiB chưa đủ kết luận thiếu RAM. | Đúng. Đo thêm `si/so`, MemAvailable và độ trễ. Ở đây `si=so=0`. |

**Mình thử tóm tắt** load dựa trên tổng số tiến trình, có cái chạy CPU và cái chờ I/O. Điểm cần chỉnh là Linux tính trung bình theo thời gian của tác vụ runnable, gồm cả đang chạy, và tác vụ ngủ không ngắt được được tính vào load. Trong bài là R và D. Tác vụ ngủ S và zombie Z không cộng vào như vậy.

## Lượt hai · Vì sao không cộng hai mẫu 20 và 19?

Tình huống có 8 CPU, load 20, `90 us, 8 sy, 2 id, 0 wa`. Hai mẫu `vmstat` lần lượt có `r=20` và `r=19`.

1. Mình nghi nghẽn CPU dựa vào 90 us. Hướng đúng, thêm bằng chứng 2% idle và nhiều tác vụ runnable suốt hai mẫu.
2. Mình cộng thành 39 rồi nghĩ load 20 còn thấp. Đây là hai ảnh chụp khác thời điểm. So từng mẫu với 8 CPU cho thấy hàng đợi đáng chú ý.
3. Mình chưa hiểu lý do phải nâng RAM. Với 10 GiB available, 2 GiB swap đã dùng nhưng không có swap I/O trong mẫu, chưa đủ lý do nâng RAM.
4. Mình muốn xem các tiến trình chạy. Giữ hướng đó, xem theo thread và CPU thực dùng để tìm đúng workload.

~~~bash
vmstat 1 5
ps -eLo pid,tid,stat,wchan:24,comm
top -H
~~~

## Q2 · Từ PodSpec đến kernel

Mình nói “chỉ mới hiểu cách tính”. Đối chiếu hai container trong cùng Pod `latency/collector` đã giúp tách hai khái niệm. Namespace quyết định các tài nguyên tiến trình nhìn thấy. Cgroup theo dõi và giới hạn mức sử dụng tài nguyên.

| Dữ liệu mình lấy trong phiên đó | reader | witness |
|---|---|---|
| net namespace | 4026533692 | 4026533692 |
| pid namespace | 4026533919 | 4026533928 |
| mount namespace | 4026533918 | 4026533927 |
| `cpu.max` | `25000 100000` | `max 100000` |
| `memory.max` | `67108864` | `max` |

Cùng net cho phép gọi qua localhost. PID tách biệt giải thích vì sao mỗi bên có PID 1. Reader có tổng ngân sách 25 ms CPU trong chu kỳ 100 ms, tương đương 250m, và giới hạn 64 MiB RAM. `max` ở witness vẫn chịu giới hạn từ cgroup cha và tài nguyên node.

~~~bash
kubectl -n latency exec collector -c reader -- ls -l /proc/1/ns
kubectl -n latency exec collector -c reader -- cat /sys/fs/cgroup/cpu.max
kubectl -n latency exec collector -c reader -- cat /sys/fs/cgroup/memory.max
~~~

Đổi `reader` thành `witness` để so. Số định danh namespace thay đổi giữa các phiên.

**Ôn tiếp** — Nếu reader chạy hai thread đồng thời trên hai CPU, chúng dùng chung hay mỗi thread có riêng 25 ms? Xem [Pod và runtime](../kubernetes/pod-va-runtime.md) và [RAM, swap](linux-002.md).
