# Kubernetes · Vì sao node còn RAM mà container vẫn bị kill?

[← Nhật ký học](../README.md)

**23/12/2026 · Ôn sau [On-prem 01](../linux/onprem-001.md)**

## Lượt 1 · Giới hạn của một container

1. **Mình giải thích** ứng dụng cần 600 MiB, limit 512 MiB nên OOMKilled. Đúng hướng. Điều quyết định là mức sử dụng bộ nhớ bị tính vào cgroup và khả năng thu hồi khi chạm giới hạn. Chỉ yêu cầu cấp vùng nhớ ảo chưa đủ dự đoán OOM.
2. **Mình nghĩ** cgroup cấp đúng 512 MiB kể cả khi node dư RAM. Cần chỉnh chữ “cấp”. Limit là giới hạn, ứng dụng dùng bao nhiêu thì bộ nhớ được cấp dần theo nhu cầu. Bộ nhớ còn trống của node không tự nâng limit.
3. **Mình trả lời** quá CPU sẽ chậm đi. Đúng với CPU quota, khi hết ngân sách thì tác vụ chờ chu kỳ sau. Nếu ứng dụng bị restart, cần kiểm tra thêm probe, signal và lý do lần thoát trước.

## Lượt 2 · 10 Pod trên node còn 2 CPU và 4 GiB

Mỗi Pod request 100m và 256 MiB, limit 1 CPU và 1 GiB. Giả sử đây là dung lượng còn có thể xếp theo requests, không có ràng buộc khác.

| Câu | Mình trả lời | Đối chiếu |
|---|---|---|
| 1. Có xếp đủ 10 Pod? | Có | Đúng theo giả định. Scheduler xét requests và phần allocatable còn lại sau các requests đã xếp. |
| 2. Tổng requests? | 1000m và 2560 MiB nhưng ghi dấu lớn hơn, nhầm 2 core là 2048m | **1000m < 2000m**, **2560 MiB < 4096 MiB**. CPU dùng hệ 1000, GiB sang MiB dùng 1024. |
| 3. Tổng limits? | 10000m và 10 GiB | Đúng. Tổng này lớn hơn khả năng node, có rủi ro khi cùng tăng tải. |
| 4. Cả 10 Pod đều muốn dùng 900 MiB? | Chắc 5–6 Pod bị OOM | Nhu cầu tổng là 9000 MiB. Có áp lực bộ nhớ trước khi đạt mức đó. Không suy ra được số Pod chết chỉ từ phép chia. |

**Cách điều tra** — Kubelet có thể evict Pod khi node thiếu tài nguyên. Kernel có thể OOM kill một tiến trình trong cgroup hoặc khi node cạn bộ nhớ. Kiểm tra `kubectl describe pod`, Events, `lastState.terminated.reason` và áp lực trên node. Container restart trong Pod cũ và Pod bị thay thế là hai dấu hiệu khác nhau.

**Liên hệ** — [Linux 02](../linux/linux-002.md) có một ví dụ node C còn 4096 MiB available nhưng cgroup checkout vừa tăng bộ đếm OOM kill.
