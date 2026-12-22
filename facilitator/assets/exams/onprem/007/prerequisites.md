Khôi phục đường từ DNS tới Pod qua Traefik, EndpointSlice và NetworkPolicy. Chứng minh client ngoài phạm vi bị chặn.

1. Service có DNS nhưng không có backend
2. Đưa route về đúng controller
3. Mở đúng một đường HTTP

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Dùng Traefik và network policy controller mặc định của k3s. Đợi kube-system/traefik Ready.
