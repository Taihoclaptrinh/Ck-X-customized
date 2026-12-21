API nhận tải đột biến, HPA báo unknown. Bạn cần tìm nguyên nhân và tránh giảm replica quá nhanh khi tải vừa hạ.

1. Metrics Server cung cấp CPU thực tế. Với target Utilization, HPA cần requests.cpu để tính tỷ lệ.
2. Ví dụ 2 Pod trung bình 75% với target 50% cho đề xuất ceil(2 × 75 / 50) = 3 trước các giới hạn.
3. Khi giảm tải, cửa sổ ổn định giữ đề xuất cao gần đây. Policy tiếp tục giới hạn tốc độ giảm.

Làm tuần tự. Đọc kubectl -n scale describe hpa api, top pods và get events. Chờ metrics mới sau rollout. Pod load tự dừng sau 150 giây. Xóa Pod load sau khi quan sát scale-up. Verify cuối dựa trên sự kiện scale nên thực hiện trong phiên khi event còn tồn tại.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n scale --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
