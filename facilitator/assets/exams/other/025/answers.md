# Resources • OOM, throttling and eviction

Ba sự cố đều báo ứng dụng chậm hoặc mất Pod. Phân biệt giới hạn container với node pressure trước khi chỉnh tài nguyên.

Số liệu sự cố mô phỏng, workload worker thật để thực hành thay đổi. Không tạo áp lực lên host. Áp dụng các thay đổi cộng dồn, giữ nguyên các request đã sửa.

## 1. Chẩn đoán lần restart

Hồ sơ worker cũ có reason OOMKilled, exit 137, RSS thường 48Mi, đỉnh 92Mi, limit 64Mi. Trên Deployment worker mô phỏng ứng dụng đã sửa, đặt request memory 64Mi và limit 128Mi. Chờ Ready.

Kiểm tra lastState.terminated.reason và restartCount. Exit 137 một mình không đủ kết luận OOM. Đặt request cho scheduler và limit dựa trên đỉnh đã đo.

~~~bash
kubectl -n pressure set resources deployment/worker --requests=memory=64Mi --limits=memory=128Mi
~~~

Memory được cấp theo yêu cầu • Workload phục hồi

## 2. Định lượng CPU throttling

Mẫu cgroup mô phỏng trong 60s có nr_periods từ 1000 lên 1600, nr_throttled từ 120 lên 270. Tạo ConfigMap cpu với percent là số nguyên phần trăm chu kỳ throttled. Đặt CPU request 100m và limit 400m cho worker, giữ RAM.

CPU quota khiến tiến trình bị chờ. Đo phần trăm chu kỳ throttled bằng delta nr_throttled chia delta nr_periods. Không suy ra phần trăm CPU bị mất từ tỷ số này.

~~~bash
kubectl -n pressure create cm cpu --from-literal=percent=25
kubectl -n pressure set resources deploy/worker --requests=memory=64Mi,cpu=100m --limits=memory=128Mi,cpu=400m
~~~

Tính theo delta • Đúng ngân sách CPU

## 3. Node đầy đĩa hay thiếu RAM

Dữ liệu mô phỏng ở /tmp/exam/node-event.txt. Xác định condition True (condition), reason của Pod (reason), resource cần giới hạn (resource) và PDB có chặn được lần này không (protected, yes/no). Lưu kết luận vào ConfigMap node-event với các key condition, reason, resource, protected.

Kubelet có thể evict Pod khi node thiếu dung lượng. Eviction khác container restart và không được PDB bảo đảm. Xem eviction message trước khi chọn tài nguyên cần giới hạn.

~~~bash
kubectl -n pressure create cm node-event --from-literal=condition=DiskPressure --from-literal=reason=Evicted --from-literal=resource=ephemeral-storage --from-literal=protected=no
~~~

Đọc đúng tín hiệu — condition, reason • Kết luận — resource, protected
