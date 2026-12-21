Frontend không kết nối được API. Sau khi phục hồi, cần giới hạn cả hai chiều mà vẫn cho phép DNS.

1. DNS trả ClusterIP ngay cả khi không có backend. Selector của Service quyết định Pod nào xuất hiện trong EndpointSlice.
2. Ingress chọn Pod đích. Đặt namespaceSelector và podSelector trong cùng một peer để buộc cả hai điều kiện đúng.
3. Egress chọn nguồn. Khi đã cô lập nguồn và đích, cả hai phía phải cho phép. Phân biệt curl 6 (DNS), 7 (kết nối) và 28 (timeout).

Làm tuần tự. Đã có front và guest trong clients, impostor trong services. front và impostor có role=frontend. Dùng kubectl -n clients exec front -- curl -v --max-time 4 http://api.services.svc.cluster.local:5678. Đợi vài giây để CNI áp dụng policy.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n services --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
