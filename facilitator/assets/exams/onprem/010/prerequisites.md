Di chuyển workload khỏi một worker, giữ PDB và DaemonSet, đưa node trở lại sau bảo trì.

1. Tạo dư địa trước khi bảo trì
2. Di chuyển theo Eviction API
3. Mở lại node và chuẩn bị thay worker

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Chỉ drain Pod có label app=pay trên worker được chỉ định. Không dừng k3s.
