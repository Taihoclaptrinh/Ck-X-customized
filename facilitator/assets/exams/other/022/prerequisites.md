Dọn workload hết hạn, giữ workload chuyển giao và xử lý một bản ghi bị kẹt khi xóa.

1. Foreground deletion giữ owner trong khi garbage collector xử lý dependent có blockOwnerDeletion.
2. Orphan propagation giữ ReplicaSet và gỡ ownerReference. ReplicaSet vẫn duy trì Pod sau khi Deployment biến mất.
3. deletionTimestamp là yêu cầu xóa. Controller phải hoàn tất công việc rồi mới gỡ finalizer thuộc trách nhiệm của nó.

Chỉ thao tác trong owners. Không dùng --force. Xem metadata.ownerReferences và metadata.finalizers. Verify chấm trạng thái cuối, không phân biệt hai lệnh tạo cùng kết quả.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n owners --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
