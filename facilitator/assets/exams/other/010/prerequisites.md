Đội vận hành cần quay lại dữ liệu trước một lần nâng cấp nhưng vẫn giữ bản đang chạy.

1. StorageClass chọn driver. Scheduler chọn node cho Pod trước khi provisioner cấp volume với WaitForFirstConsumer.
2. Snapshot controller liên kết VolumeSnapshot với VolumeSnapshotContent. CSI lưu ảnh tại thời điểm chụp.
3. PVC mới tham chiếu snapshot. So sánh file ở hai Pod để xác nhận hai bản độc lập.

Làm tuần tự. Dùng driver hostpath thử nghiệm trên node có plugin, không phải backup ngoài cluster. Dừng ghi và sync trước khi chụp. Nếu Pending, xem events và CSINode. Retain giữ PV khi xóa claim, không bảo vệ khi hủy lab.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n recovery --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
