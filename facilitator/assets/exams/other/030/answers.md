# Packet traces • conntrack, IPVS and Cilium

Cùng một Service được triển khai trên ba cụm khác nhau. Xác định nơi tra bảng chuyển tiếp và lý do request đi sai.

Cả ba bài dùng dữ liệu mô phỏng rút gọn. Cluster CK-X vẫn dùng iptables. Các câu này luyện đọc trace, không cài Cilium hay chuyển proxy mode.

## 1. Đọc tuple hai chiều

Dữ liệu mô phỏng ở /tmp/exam/nat.txt. Ghi IP nguồn ban đầu (client), IP nguồn backend thấy (source), IP:cổng thực tế của backend (target), kiểu dịch địa chỉ (mode, SNAT/DNAT/BOTH). Lưu kết luận vào ConfigMap nat với các key client, source, target, mode.

Conntrack lưu tuple gốc và chiều phản hồi. Đảo source và destination của tuple phản hồi để thấy gói đã dịch. So sánh hai đầu để phân biệt SNAT và DNAT.

~~~bash
kubectl -n dataplane create cm nat --from-literal=client=198.51.100.4 --from-literal=source=192.0.2.11 --from-literal=target=10.42.1.9:8080 --from-literal=mode=BOTH
~~~

Đọc đúng tín hiệu — client, source • Kết luận — target, mode

## 2. Real server bị rút tải

Dữ liệu mô phỏng ở /tmp/exam/ipvs.txt. Ghi virtual IP:cổng (vip), thuật toán (scheduler), IP được nhận kết nối mới (next), số kết nối active ở server đã rút tải (active). Lưu kết luận vào ConfigMap ipvs với các key vip, scheduler, next, active.

IPVS ánh xạ virtual service tới real server. Với round robin thường, weight 0 không nhận kết nối mới, nhưng kết nối đang tồn tại có thể tiếp tục.

~~~bash
kubectl -n dataplane create cm ipvs --from-literal=vip=10.96.1.8:80 --from-literal=scheduler=rr --from-literal=next=10.42.2.11 --from-literal=active=8
~~~

Đọc đúng tín hiệu — vip, scheduler • Kết luận — next, active

## 3. BPF lookup hay policy

Dữ liệu mô phỏng ở /tmp/exam/bpf.txt. Ghi ID backend (id), IP Pod (ip), nguyên nhân (cause, POLICY hoặc LOOKUP), port cần cho phép ở đích sau dịch địa chỉ (port). Lưu kết luận vào ConfigMap bpf với các key id, ip, cause, port.

Khi Cilium thay kube-proxy, kiểm tra Service và backend trong BPF map, sau đó đối chiếu Hubble với policy. Một backend hợp lệ không đảm bảo policy cho phép.

~~~bash
kubectl -n dataplane create cm bpf --from-literal=id=17 --from-literal=ip=10.42.3.5 --from-literal=cause=POLICY --from-literal=port=8443
~~~

Đọc đúng tín hiệu — id, ip • Kết luận — cause, port
