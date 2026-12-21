Một web server muốn giữ IP nguồn của khách ngoài cluster. Đồng thời client nội bộ chỉ được gọi endpoint cùng node.

1. Client trên host Docker của k3d gọi NodeIP:NodePort. Kube-proxy lập trình iptables, chain Service chọn endpoint rồi DNAT đổi đích thành PodIP:80.
2. Với externalTrafficPolicy Local, chỉ node có endpoint local phục vụ NodePort và tránh bước SNAT của kube-proxy trong đường đi này. Kiểm tra health của node trước khi cân bằng tải.
3. internalTrafficPolicy Local áp dụng cho ClusterIP. Nếu không có endpoint local, client trên node đó không dùng được Service dù Pod khác vẫn khỏe.

Xem /tmp/exam/path.txt theo thứ tự node, NodeIP, NodePort, PodIP. nat.txt và conntrack.txt ghi lúc setup, trước khi đổi policy. Dùng hai Pod ở hai node để so sánh đường đi. Không sửa iptables.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n packets --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
