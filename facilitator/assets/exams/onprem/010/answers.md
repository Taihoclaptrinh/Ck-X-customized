# On-prem 10 • Maintenance • Drain bị chặn

Di chuyển workload khỏi một worker, giữ PDB và DaemonSet, đưa node trở lại sau bảo trì.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Chỉ drain Pod có label app=pay trên worker được chỉ định. Không dừng k3s.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n maint "$@"; }
```

## Q1. Tạo dư địa trước khi bảo trì

Dòng 1 của `workers` là target, dòng 2 là spare. Đọc `pay.yaml` và trạng thái PDB. Cho cả hai node vào pool pay. Giữ nguyên hai replica, đặt minAvailable tuyệt đối để còn ít nhất một Pod khi drain và cho phép đúng một eviction lúc cả hai Ready.

```bash
cat workers pay.yaml
k get pdb
kubectl label node "$(tail -1 workers)" pool=pay
k patch pdb pay --type=merge -p '{"spec":{"minAvailable":1}}'
k get ds,pdb,pods -o wide
```

**PDB → currentHealthy − desiredHealthy → eviction budget**

Hai replica khỏe và minAvailable 2 nghĩa là chưa được đuổi Pod nào. Bài này cho phép hạ SLO xuống một Pod. Nếu phải giữ hai Pod, tăng số replica khỏe trước. PDB không bảo vệ khỏi mọi sự cố phần cứng.

**Nếu SLO yêu cầu luôn có hai Pod khỏe, có thể giảm minAvailable để drain nhanh hơn không?**

Giảm minAvailable vi phạm SLO đó. Cần chuẩn bị đủ vị trí, tăng số replica khỏe và đợi PDB cho phép trước khi drain. Bài này cho phép tạm còn một replica.

## Q2. Di chuyển theo Eviction API

Cordon target rồi drain có selector `app=pay`, ignore DaemonSet. Không force, không bỏ qua eviction. Đợi hai Pod Ready trên spare. Lưu JSON Node khi đang cordon vào `during.json` trước khi uncordon. Đối chiếu UID cũ trong `before`.

```bash
target=$(head -1 workers)
kubectl cordon "$target"
kubectl drain "$target" --pod-selector=app=pay --ignore-daemonsets --timeout=180s
kubectl get node "$target" -o json > during.json
k get pods -o wide
k get pdb
```

**cordon → eviction → ReplicaSet → scheduler → spare**

Cordon chỉ ngăn placement mới thông thường. Lần eviction tiếp theo có thể phải đợi Pod thay thế Ready. Watch vẫn chạy. Đây là drain có lọc, chưa đủ để tắt máy vật lý. Verify chấm trạng thái và UID, không ghi lại lệnh đã dùng.

**Vì sao DaemonSet watch còn trên target không có nghĩa drain thất bại?**

Lần drain này chọn app=pay và bỏ qua DaemonSet. Agent theo node vẫn cần hoạt động. Để tắt máy thật, phải kiểm kê cả các Pod ngoài selector và các volume cục bộ.

## Q3. Mở lại node và chuẩn bị thay worker

Trước khi uncordon, kiểm tra Ready, DiskPressure và watch trên target. Lưu Node JSON vào `return.json` sau khi uncordon. Trong `q3.txt` ghi `runtime` và `kubelet` đúng chuỗi nodeInfo. Không chủ động dời lại Pod pay.

```bash
target=$(head -1 workers)
kubectl describe node "$target"
k get po -o wide
kubectl uncordon "$target"
kubectl get node "$target" -o json > return.json
jq -r '.status.nodeInfo|"runtime=\(.containerRuntimeVersion)\nkubelet=\(.kubeletVersion)"' return.json > q3.txt
```

**Ready + dung lượng + node agent → uncordon → lịch mới**

Uncordon không tự cân bằng lại Pod. Khi thay node thật, thêm node mới theo công cụ quản lý cluster, xác nhận phiên bản tương thích, mạng, volume và DaemonSet trước khi drain. Chỉ xóa object node cũ sau khi ngừng agent và xử lý dữ liệu cục bộ.

**Khi bổ sung worker mới trong lần nâng cấp, ngoài Ready cần so thêm gì?**

So phiên bản kubelet với API server theo chính sách version skew của bản triển khai, kiểm tra CNI, CSI, DNS, labels, taints, capacity và node agents. Uncordon không yêu cầu tái phân bố Pod.
