Một client không phân giải được tên nội bộ. Cluster cần danh tính DNS riêng cho từng shard khi thay Pod.

1. So sánh resolv.conf của probe và broken. Nếu kube-dns có endpoint và probe tra được tên, hãy kiểm tra cấu hình resolver của client lỗi trước khi sửa CoreDNS.
2. Headless Service trả địa chỉ Pod. serviceName của StatefulSet cùng tên Service tạo miền con cho ordinal. Xem cả EndpointSlice lẫn DNS.
3. StatefulSet tạo lại Pod với tên ordinal cũ nhưng UID mới. IP có thể được tái sử dụng. Chờ DNS cache hết hạn nếu nhận NXDOMAIN tạm thời.

Dùng nslookup với tên đầy đủ. Không cần sửa Corefile toàn cluster. Nếu probe cũng lỗi, xem kubectl -n kube-system get svc,endpointslice và logs deploy/coredns.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n discovery --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
