Ba sự cố đều báo ứng dụng chậm hoặc mất Pod. Phân biệt giới hạn container với node pressure trước khi chỉnh tài nguyên.

1. Kiểm tra lastState.terminated.reason và restartCount. Exit 137 một mình không đủ kết luận OOM. Đặt request cho scheduler và limit dựa trên đỉnh đã đo.
2. CPU quota khiến tiến trình bị chờ. Đo phần trăm chu kỳ throttled bằng delta nr_throttled chia delta nr_periods. Không suy ra phần trăm CPU bị mất từ tỷ số này.
3. Kubelet có thể evict Pod khi node thiếu dung lượng. Eviction khác container restart và không được PDB bảo đảm. Xem eviction message trước khi chọn tài nguyên cần giới hạn.

Số liệu sự cố mô phỏng, workload worker thật để thực hành thay đổi. Không tạo áp lực lên host. Áp dụng các thay đổi cộng dồn, giữ nguyên các request đã sửa.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n pressure --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
