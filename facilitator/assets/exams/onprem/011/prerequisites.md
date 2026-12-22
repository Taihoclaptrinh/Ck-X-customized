Tính quorum, kiểm tra hạn certificate rồi tạo snapshot thật và phục hồi sang một instance độc lập.

1. Có hai API server khỏe, được dừng một máy?
2. Chốt mốc trước triển khai
3. Khởi động bản phục hồi riêng

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Hồ sơ HA là mẫu. Hai Pod etcd chỉ listen loopback của từng Pod, không phải datastore của k3s.
