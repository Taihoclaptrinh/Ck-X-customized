Cùng một Service được triển khai trên ba cụm khác nhau. Xác định nơi tra bảng chuyển tiếp và lý do request đi sai.

1. Conntrack lưu tuple gốc và chiều phản hồi. Đảo source và destination của tuple phản hồi để thấy gói đã dịch. So sánh hai đầu để phân biệt SNAT và DNAT.
2. IPVS ánh xạ virtual service tới real server. Với round robin thường, weight 0 không nhận kết nối mới, nhưng kết nối đang tồn tại có thể tiếp tục.
3. Khi Cilium thay kube-proxy, kiểm tra Service và backend trong BPF map, sau đó đối chiếu Hubble với policy. Một backend hợp lệ không đảm bảo policy cho phép.

Cả ba bài dùng dữ liệu mô phỏng rút gọn. Cluster CK-X vẫn dùng iptables. Các câu này luyện đọc trace, không cài Cilium hay chuyển proxy mode.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n dataplane --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
