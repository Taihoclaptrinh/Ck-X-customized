# HPA • Load spikes and cooldown

API nhận tải đột biến, HPA báo unknown. Bạn cần tìm nguyên nhân và tránh giảm replica quá nhanh khi tải vừa hạ.

Làm tuần tự. Đọc kubectl -n scale describe hpa api, top pods và get events. Chờ metrics mới sau rollout. Pod load tự dừng sau 150 giây. Xóa Pod load sau khi quan sát scale-up. Verify cuối dựa trên sự kiện scale nên thực hiện trong phiên khi event còn tồn tại.

## 1. Khôi phục metrics

Deployment api thiếu CPU request. Giữ image, đặt request 200m và limit 500m. Giữ memory request 32Mi và limit 128Mi. Chờ HPA báo ScalingActive=True với số liệu CPU, dù utilization có thể bằng 0.

~~~bash
kubectl -n scale set resources deployment/api --requests=cpu=200m,memory=32Mi --limits=cpu=500m,memory=128Mi
kubectl -n scale describe hpa api
~~~

Request và limit đúng • HPA có CPU metric

## 2. Đặt mục tiêu và giới hạn

Sửa HPA api autoscaling/v2 cho Deployment api, từ 1 đến 3 replica, CPU utilization 50%. Chỉ giảm tối đa 1 Pod mỗi 30 giây, stabilizationWindowSeconds 60. So sánh tốc độ với scale-up mặc định.

~~~bash
kubectl -n scale apply -f - <<'YAML'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: api}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: api}
  minReplicas: 1
  maxReplicas: 3
  metrics:
  - type: Resource
    resource:
      name: cpu
      target: {type: Utilization, averageUtilization: 50}
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 60
      policies:
      - {type: Pods, value: 1, periodSeconds: 30}
YAML
~~~

Target và phạm vi chính xác • Scale down có giới hạn

## 3. Thử tải và phục hồi

Tạo Pod load trong scale để gửi request liên tục đến http://api bằng lệnh bên dưới. Đợi HPA tự tăng lên ít nhất 2 replica. Xóa load, theo dõi cho đến khi Deployment trở về 1 replica Ready. Giữ HPA và events để Verify.

bash /tmp/exam/load.sh

~~~bash
kubectl -n scale run load --image=busybox:1.36 --restart=Never --overrides='{"spec":{"activeDeadlineSeconds":150,"containers":[{"name":"load","image":"busybox:1.36","command":["sh","-c","while true; do wget -qO- http://api >/dev/null; done"],"resources":{"limits":{"cpu":"100m","memory":"32Mi"}}}]}}'
kubectl -n scale get hpa -w
# Ctrl+C sau khi thấy scale-up
kubectl -n scale delete pod load
kubectl -n scale get hpa -w
~~~

HPA đã tự tăng replica • Đã dừng tải và phục hồi
