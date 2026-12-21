Đội trực cần đọc log, CI cần xem rollout, còn ứng dụng chỉ được đọc đúng một ConfigMap. Một binding cũ đang cấp thừa quyền.

1. ServiceAccount thuộc ops nhưng quyền truy cập do binding ở namespace đích quyết định.
2. API server phân biệt pods, pods/log và pods/exec. Kiểm tra từng verb bằng kubectl auth can-i --as=system:serviceaccount:ops:triage -n live get pods.
3. RBAC cộng tất cả quyền được cấp. Thêm Role hẹp không thu hồi quyền rộng đã có. Dùng resourceNames khi biết chính xác tên đối tượng.

Ba tình huống độc lập. Dùng RoleBinding tại namespace đích, giữ nguyên ServiceAccount và các tài nguyên hệ thống. Verify thử cả quyền cần có lẫn các quyền bị cấm.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n ops --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
