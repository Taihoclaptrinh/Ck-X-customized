Một lần sửa tay khiến cluster lệch khỏi Git. Cần giới hạn phạm vi triển khai và khôi phục trạng thái mong muốn.

1. AppProject giới hạn kho mã, đích và loại tài nguyên. Repo server render Kustomize ở commit cố định.
2. Application controller so sánh manifest với cluster rồi sync khi có sai lệch.
3. Self-heal sửa drift. Prune xóa tài nguyên được quản lý đã biến mất khỏi nguồn.

Dùng Argo CD Core qua kubectl, không cần UI. Làm tuần tự. Nginx thay image cũ để quan sát đồng bộ tài nguyên, không dùng để thử giao diện guestbook. Xem status.conditions và operationState khi lỗi.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n argocd --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
