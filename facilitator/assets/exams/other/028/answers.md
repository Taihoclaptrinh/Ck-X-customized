# KEDA • Scale from zero with Redis

Worker rảnh suốt đêm nhưng đơn hàng có thể đến bất cứ lúc nào. Dùng độ dài queue để bật và tắt worker.

Worker dùng pause để độ dài queue đứng yên khi quan sát. Bạn thay worker lấy đơn bằng redis-cli. Verify Q2 khi queue còn dữ liệu. Để chấm lại cả lab, lưu bằng chứng vào ConfigMap như đề.

## 1. Nối trigger

Tạo ScaledObject orders cho consumer, Redis redis.queue.svc.cluster.local:6379 list orders, listLength 5. Min 0, max 3, pollingInterval 5s, cooldownPeriod 30s. Đợi Ready và HPA xuất hiện.

KEDA theo dõi Redis ngay khi không có Pod. ScaledObject cấu hình trigger và tạo HPA do operator quản lý.

~~~bash
kubectl -n queue apply -f - <<'YAML'
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata: {name: orders}
spec:
  scaleTargetRef: {name: consumer}
  minReplicaCount: 0
  maxReplicaCount: 3
  pollingInterval: 5
  cooldownPeriod: 30
  triggers:
  - type: redis
    metadata:
      address: redis.queue.svc.cluster.local:6379
      listName: orders
      listLength: "5"
YAML
~~~

Thông số trigger • KEDA quản lý HPA

## 2. Tạo backlog

RPUSH 12 phần tử vào orders. Đợi consumer có 3 Pod Ready. Lưu output kubectl get deploy consumer -o json thành key peak.json trong ConfigMap evidence. Verify kiểm tra bản chụp và event scale chứ không đòi giữ tải sau Q3.

KEDA kích hoạt từ 0. HPA điều chỉnh từ 1 trở lên. 12 đơn chia cho mục tiêu 5 cho 3 replica sau làm tròn.

~~~bash
kubectl -n queue exec redis -- redis-cli RPUSH orders {1..12}
kubectl -n queue wait --for=jsonpath='{.status.readyReplicas}'=3 deploy/consumer --timeout=180s
kubectl -n queue get deploy consumer -o json >/tmp/exam/peak.json
kubectl -n queue create cm evidence --from-file=/tmp/exam/peak.json
~~~

Bản chụp đủ 3 replica đúng UID • Có sự kiện HPA tăng lên 3

## 3. Scale về 0

Lấy 12 phần tử bằng LPOP orders 12. Giữ nguyên consumer và ScaledObject. Đợi Active=False, Ready=True, replica về 0. So sánh cooldown với pollingInterval.

Khi queue trống, KEDA đợi cooldown trước khi trả về 0. Xem events để phân biệt mất kết nối với queue rỗng.

~~~bash
kubectl -n queue exec redis -- redis-cli LPOP orders 12
kubectl -n queue get deploy -w
~~~

Queue rỗng và worker ngừng • Trigger vẫn hoạt động đúng
