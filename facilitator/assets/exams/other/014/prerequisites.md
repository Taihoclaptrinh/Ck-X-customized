Các nhóm dùng chung cluster. Một container thiếu requests, một nhóm đòi quá nhiều CPU và một Pod yêu cầu quyền vượt chính sách.

1. API server nhận Pod sau bước xác thực và phân quyền. LimitRange có thể điền giá trị mặc định cho từng container.
2. ResourceQuota so sánh yêu cầu với ngân sách còn lại của namespace. Xem cột Used và Hard bằng describe.
3. Pod Security Admission kiểm tra cấu hình bảo mật. Dùng dry-run phía server để thấy lỗi trước khi tạo Pod.

Ba namespace độc lập. Chú ý namespace trong đề. Lỗi admission xuất hiện ngay khi gửi yêu cầu. Pod Pending đã qua admission và cần xem scheduler events.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n sandbox --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
