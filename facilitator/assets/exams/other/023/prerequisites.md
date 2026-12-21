Một Pod chạy được nhưng đội vận hành nhầm lẫn ID sandbox, địa chỉ mạng và driver cấp đĩa.

1. Kubelet gọi CRI để tạo Pod sandbox và container trong sandbox. UID Pod, sandbox ID và containerID là ba giá trị khác nhau.
2. CNI cấu hình mạng cho sandbox. Đối chiếu plugin đầu tiên với IP Pod và PodCIDR của node.
3. StorageClass chọn provisioner. local-path của K3s không phải CSI. Một PV do CSI cấp có spec.csi.driver và volumeHandle.

Q1–2 dùng bản chụp lúc setup tại /tmp/exam. Không xóa Pod sample. Q3 dùng hồ sơ mô phỏng, có thể thực hành tiếp bằng lab CSI Snapshot and recovery.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n plumbing --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
