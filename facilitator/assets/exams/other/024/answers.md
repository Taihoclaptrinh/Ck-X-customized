# Rollout • PDB, shutdown and availability

Một đợt bảo trì trùng lúc cập nhật web. Cần giữ ít nhất hai replica và tránh nhận request mới khi Pod đang dừng.

Đã có Deployment site 3 replica và client. Theo dõi kubectl -n release get pods -w ở terminal thứ hai. Verify lấy mẫu HTTP và kiểm tra cấu hình, không chứng minh mọi request trong toàn bộ rollout đều thành công.

## 1. Ngân sách bảo trì

Tạo PDB site dùng minAvailable 2, chỉ chọn app=site. Chờ disruptionsAllowed bằng 1 khi đủ 3 Pod khỏe. Dự đoán trạng thái nếu mất thêm một Pod.

PDB giới hạn voluntary eviction qua Eviction API. Xóa Pod trực tiếp hoặc rollout của Deployment không dùng cùng cơ chế đó.

~~~bash
kubectl -n release create pdb site --selector=app=site --min-available=2
~~~

Chọn đúng workload • Được phép gián đoạn một Pod

## 2. Dành thời gian cho request đang chạy

Đặt terminationGracePeriodSeconds 30. Thêm lifecycle.preStop.exec.command bằng mảng sleep và chuỗi 5 cho nginx. Chờ rollout xong. Tính thời gian còn lại trước khi kubelet buộc dừng.

Đồng hồ grace period bắt đầu trước preStop. Trong lúc endpoint bị rút khỏi Service, khoảng đệm giúp proxy cập nhật. Tiến trình vẫn cần xử lý tín hiệu dừng.

~~~bash
kubectl -n release patch deploy site --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/lifecycle","value":{"preStop":{"exec":{"command":["sleep","5"]}}}}]'
~~~

Có khoảng đệm 5 giây • Đủ replica mới

## 3. Cập nhật không giảm capacity

Đặt RollingUpdate maxUnavailable 0, maxSurge 1, minReadySeconds 5. Thêm readiness HTTP / trên 80, đổi image sang nginx:1.28-alpine. Trước khi đổi chạy kubectl -n release exec client -- sh -c 'for i in $(seq 1 60); do wget -qO- http://site >/dev/null || echo failed; sleep 1; done' trong terminal khác. Kiểm tra rollout và lỗi HTTP.

Readiness quyết định khi nào nhận traffic. maxUnavailable và maxSurge giới hạn rollout. minReadySeconds yêu cầu Pod duy trì Ready trước khi được tính Available.

~~~bash
kubectl -n release patch deploy site --type=json -p '[{"op":"add","path":"/spec/minReadySeconds","value":5},{"op":"replace","path":"/spec/strategy/rollingUpdate","value":{"maxUnavailable":0,"maxSurge":1}},{"op":"add","path":"/spec/template/spec/containers/0/readinessProbe","value":{"httpGet":{"path":"/","port":80}}},{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.28-alpine"}]'
kubectl -n release rollout status deploy/site
~~~

Thông số rollout • Rollout hoàn tất và Service trả nội dung
