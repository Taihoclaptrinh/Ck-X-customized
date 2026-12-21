# Scheduling • Spread vs anti-affinity

Checkout cần phân tán replica trên ba node. Quy tắc cứng có thể chặn Pod thứ tư hoặc làm rollout đứng yên.

Ba Deployment dùng image pause nhỏ và chiến lược Recreate để tránh surge khi mỗi node chỉ nhận một bản sao. Dùng kubectl -n placement get pods -o wide và kubectl get nodes -L lab-zone. Chờ cả ba node Ready.

## 1. Cách ly cache

Giữ 3 replica cache. Dùng requiredDuringSchedulingIgnoredDuringExecution cho Pod anti-affinity với app=cache và kubernetes.io/hostname. Mỗi node chỉ chạy một cache.

~~~bash
kubectl -n placement patch deploy cache --type=merge -p '{"spec": {"template": {"spec": {"affinity": {"podAntiAffinity": {"requiredDuringSchedulingIgnoredDuringExecution": [{"labelSelector": {"matchLabels": {"app": "cache"}}, "topologyKey": "kubernetes.io/hostname"}]}}}}}}'
kubectl -n placement rollout status deploy/cache
~~~

Điều kiện cứng đúng selector • Ba node riêng biệt

## 2. Cân bằng hai zone

Giữ 5 replica web. Thêm hai topologySpreadConstraints cho app=web theo lab-zone và kubernetes.io/hostname. Dùng maxSkew 1 và DoNotSchedule cho cả hai. Kiểm tra phân bố zone 3/2 và node 2/2/1.

~~~bash
kubectl -n placement patch deploy web --type=merge -p '{"spec": {"template": {"spec": {"topologySpreadConstraints": [{"maxSkew": 1, "topologyKey": "lab-zone", "whenUnsatisfiable": "DoNotSchedule", "labelSelector": {"matchLabels": {"app": "web"}}}, {"maxSkew": 1, "topologyKey": "kubernetes.io/hostname", "whenUnsatisfiable": "DoNotSchedule", "labelSelector": {"matchLabels": {"app": "web"}}}]}}}}'
kubectl -n placement rollout status deploy/web
~~~

Cả hai constraint cùng chọn web • Đủ 5 Pod và cân bằng hai chiều

## 3. Giải cứu replica thứ tư

Đọc events của batch Pending. Bỏ required podAntiAffinity cũ và thay bằng spread theo hostname cho app=batch, maxSkew 1, DoNotSchedule. Giữ 4 replica và 3 node. Giải thích vì sao 2/1/1 hợp lệ.

~~~bash
kubectl -n placement patch deploy batch --type=merge -p '{"spec": {"template": {"spec": {"affinity": null, "topologySpreadConstraints": [{"maxSkew": 1, "topologyKey": "kubernetes.io/hostname", "whenUnsatisfiable": "DoNotSchedule", "labelSelector": {"matchLabels": {"app": "batch"}}}]}}}}'
kubectl -n placement rollout status deploy/batch
~~~

Đã thay điều kiện loại trừ • Bốn Pod Ready trên ba node
