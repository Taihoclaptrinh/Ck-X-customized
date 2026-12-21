Một dashboard hiển thị số replica cũ dù API server đã ghi thay đổi. Tách lỗi quan sát khỏi lỗi controller.

1. Deployment quản lý ReplicaSet. ReplicaSet bù Pod thiếu bằng Pod mới có UID khác. Xóa Pod không thay đổi số lượng mong muốn.
2. Client LIST lấy trạng thái và resourceVersion, sau đó WATCH thay đổi. Kiểm tra quyền của chính ServiceAccount chạy observer.
3. SharedInformer đồng bộ cache và phát thông báo cho handler. Khi WATCH trả 410 Gone, client cần LIST lại, thay cache và tiếp tục WATCH từ resourceVersion mới.

Dùng hai terminal cho phần watch. Q3 là bài phân tích trace của informer, không chạy controller Go. resourceVersion là chuỗi opaque, không dùng phép cộng để đoán phiên bản.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n control --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
