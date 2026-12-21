Một đợt bảo trì trùng lúc cập nhật web. Cần giữ ít nhất hai replica và tránh nhận request mới khi Pod đang dừng.

1. PDB giới hạn voluntary eviction qua Eviction API. Xóa Pod trực tiếp hoặc rollout của Deployment không dùng cùng cơ chế đó.
2. Đồng hồ grace period bắt đầu trước preStop. Trong lúc endpoint bị rút khỏi Service, khoảng đệm giúp proxy cập nhật. Tiến trình vẫn cần xử lý tín hiệu dừng.
3. Readiness quyết định khi nào nhận traffic. maxUnavailable và maxSurge giới hạn rollout. minReadySeconds yêu cầu Pod duy trì Ready trước khi được tính Available.

Đã có Deployment site 3 replica và client. Theo dõi kubectl -n release get pods -w ở terminal thứ hai. Verify lấy mẫu HTTP và kiểm tra cấu hình, không chứng minh mọi request trong toàn bộ rollout đều thành công.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n release --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
