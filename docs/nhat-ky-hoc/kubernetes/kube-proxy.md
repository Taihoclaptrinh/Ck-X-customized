# kube-proxy · Từ ClusterIP đến Pod

[← Nhật ký học](../README.md) · [Phỏng vấn K8s · Câu 13](phong-van-kien-truc.md) · [Ôn TCP handshake](../network/network-004.md)

## 28/12/2026 · Lượt 1 · Gói SYN đầu tiên

Mình muốn học kube-proxy. Ví dụ giả định dùng Linux, kube-proxy ở chế độ iptables, Service ClusterIP thông thường và hai Pod checkout Ready. Các IP dưới đây chỉ dùng minh họa.

**Trước khi gọi** — Service có selector khớp các Pod checkout. EndpointSlice controller cập nhật danh sách backend. kube-proxy trên mỗi node theo dõi Service và EndpointSlice qua API server rồi cài quy tắc chuyển tiếp vào kernel của node đó.

**Khi gọi** — Frontend gọi `http://checkout.shop.svc.cluster.local`. DNS trả về ClusterIP. Frontend mở kết nối TCP tới cổng 80. Giả sử quy tắc chọn Pod B.

~~~text
Đích SYN lúc rời frontend      10.96.0.50:80      Service checkout
Đích SYN sau DNAT trên node    10.244.2.8:8080    Pod B
~~~

DNAT thay đổi địa chỉ và cổng đích. Kernel thực thi quy tắc khi xử lý gói. Conntrack ghi nhớ ánh xạ của kết nối để các gói sau đi cùng backend và xử lý chiều trả lời. Xem [Virtual IPs and Service Proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/#proxy-mode-iptables).

**Tình huống đang mở** — Chỉ tiến trình kube-proxy trên node của frontend vừa dừng. Quy tắc iptables còn nguyên, backend vẫn Ready, mạng bình thường. Một kết nối TCP mới đến `10.96.0.50:80` có thành công không? Mình chưa trả lời.

## Khi thực hành Network 01

[Q1](../../../facilitator/assets/exams/other/020/assessment.json) dùng Pod `clients/front` gọi Service `services/api` ở cổng 5678. Đọc Service để biết IP ảo, port và selector. Đối chiếu EndpointSlice để tìm IP backend, port và điều kiện ready. Cuối cùng gọi từ đúng Pod nguồn để kiểm tra đường truyền và nội dung HTTP.

~~~bash
kubectl -n services get svc api -o yaml
kubectl -n services get endpointslice -l kubernetes.io/service-name=api -o yaml
kubectl -n clients exec front -- curl -v --max-time 4 http://api.services.svc.cluster.local:5678
~~~

Chưa thực hành lượt này. Các lệnh trên giúp quan sát cấu hình và kết quả gọi, chưa xác nhận chế độ proxy của cluster.
