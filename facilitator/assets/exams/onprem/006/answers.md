# On-prem 06 • Network • VIP vào được, tải lớn bị treo

Đọc route, bond, VLAN và bộ đếm ACL. Tính MTU cho VXLAN và xác định ai vận hành từng chặng.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Hồ sơ mạng mô phỏng của một DC riêng. Không thay đổi mạng máy thật.

```bash
cd /tmp/exam
```

## Q1. Ba mạng trên một node

Đọc `dc.txt`. Từ địa chỉ w3, tính `subnet` dạng CIDR đã chuẩn hóa. Ghi `vlan`, `bond` (tên interface), `pod_route` (prefix cụ thể nhất đi tới backend api), `dev` (interface đi ra), `service_cidr`. Dùng `q1.txt`.

```bash
cat dc.txt
printf '%s\n' subnet=172.18.17.64/26 vlan=217 bond=bond0 pod_route=10.244.4.0/24 dev=vxlan0 service_cidr=10.96.0.0/12 > q1.txt
```

**NIC → bond0 → VLAN 217 | Pod đích → vxlan0**

/26 chia dải cuối thành các khối 64 địa chỉ. Đường /24 thắng /16 và default. Service IP là địa chỉ ảo do dataplane xử lý. Dùng ip route get với IP Pod và đối chiếu CNI.

**Nếu bỏ route /24, gói đến backend sẽ đi đâu?**

Route /16 vẫn khớp nên gói đi qua gateway 172.18.17.66 trên ops. Default chưa được dùng. Đường mới có thể mất cách đóng gói overlay dù vẫn có route.

## Q2. Health check không tới controller

Theo `dc.txt`, ghi `vip`, `owner` của VIP, `port` cần cho phép từ adc7, `rule` (số thứ tự ACL đang chặn) và `node` duy nhất nên healthy khi Local. Tại sao ss không thấy listener NodePort? Dùng `q2.txt`.

```bash
cat dc.txt
printf '%s\n' vip=192.0.2.45 owner=netops port=30443 rule=50 node=w3 > q2.txt
```

**DNS → VIP → ADC → NodePort → endpoint local**

ADC chuyển 443 thành 30443. Mở đúng nguồn và port trước deny. Local chỉ chuyển đến endpoint ở node nhận gói. DNAT trong kernel không cần ứng dụng listen trên NodePort.

**Nếu đổi externalTrafficPolicy sang Cluster thì w4 có thể chuyển tiếp đến đâu?**

Khi đường liên node hoạt động, w4 có thể chọn backend trên w3. Đổi policy không mở ACL. Cần đánh giá thêm việc giữ IP nguồn và chi phí chuyển tiếp qua node khác.

## Q3. PMTU black hole giữa hai worker

Dựa trên trace cuối `dc.txt`, tính `pod_mtu` tối đa, `icmp_payload` IPv4 lớn nhất không phân mảnh (không IP options), `outer_bytes` khi payload 1423, `icmp_type` và `icmp_code` cần cho PMTUD. Dùng `q3.txt`.

```bash
tail -5 dc.txt
printf '%s\n' pod_mtu=1450 icmp_payload=1422 outer_bytes=1501 icmp_type=3 icmp_code=4 > q3.txt
```

**payload + ICMP + IP + VXLAN → PMTU**

1500 trừ 50 còn 1450 cho IP bên trong, trừ thêm 20 và 8 còn 1422. Gói kế tiếp vượt một byte. Khớp MTU trên toàn đường overlay và cho phép phản hồi fragmentation needed. Kiểm tra lại cả hai chiều với DF.

**Vì sao handshake TCP có thể thành công trong khi truyền file lớn bị treo?**

Gói SYN và ACK nhỏ hơn ngưỡng. Khi gửi segment lớn, thiết bị có thể bỏ gói vượt PMTU. Nếu ICMP phản hồi bị chặn, bên gửi khó điều chỉnh kích thước và phải retransmit.
