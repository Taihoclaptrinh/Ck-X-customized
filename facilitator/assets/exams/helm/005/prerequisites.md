Chuyển quyền triển khai chart cho Argo CD. Phát hành qua Git, kiểm chứng self-heal rồi hoàn tác thay đổi bằng một commit mới.

1. Kết nối Application với chart và values production
2. Phát hành qua Git và quan sát drift
3. Rollback bằng Git revert và xác nhận revision

Làm lần lượt trong `/tmp/exam` trên ckad9999. Dùng Helm 3, namespace shop. Giữ lại release và file để chấm lại cuối lab. Không dùng kubectl edit để thay đổi tài nguyên do Helm quản lý. Argo CD Core gọi Helm để render. Chỉ Argo CD quản lý tài nguyên. ./publish.sh chuyển Git bundle vào repo nội bộ chỉ đọc qua git daemon. Không cần tài khoản GitHub. Đợi Synced và Healthy đúng SHA trước mỗi Verify.

Cần mạng để kéo image. Xem `kubectl -n shop get events --sort-by=.lastTimestamp` nếu Pod chưa sẵn sàng.
