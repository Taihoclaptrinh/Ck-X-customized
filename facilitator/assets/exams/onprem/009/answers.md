# On-prem 09 • Scheduling • Rollout không có Ready

Gỡ FailedScheduling, tách startup khỏi readiness và tính số replica HPA từ request.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Dùng hai worker. HPA được chấm theo spec và mẫu metrics cố định.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n scale "$@"; }
```

## Q1. Có máy rảnh, Pod vẫn Pending

Đọc Events, node labels và taints. Sửa `shop.yaml` rồi apply. Dùng request CPU 200m, limit 500m, giữ memory, nodeSelector và hard anti-affinity theo hostname. Thêm toleration Equal chỉ cho dedicated=shop:NoSchedule. Hai Pod phải được gán lên hai worker khác nhau. Chưa cần Ready.

```bash
k describe pods
kubectl get nodes -L pool
kubectl describe nodes | grep -E 'Taints|Allocatable|cpu'
sed -i 's/requests: {cpu: 90/requests: {cpu: 200m/;s/limits: {cpu: 90/limits: {cpu: 500m/; /nodeSelector:/a\      tolerations: [{key: dedicated, operator: Equal, value: shop, effect: NoSchedule}]' shop.yaml
k apply -f shop.yaml
k get pods -o wide
```

**nodeSelector → taint → request → anti-affinity**

Toleration chỉ cho phép xếp lịch. Request được so với phần allocatable còn lại sau các request đã đặt. Anti-affinity bắt buộc tách hostname. Lab bắt đầu với maxUnavailable 2 để thay được cả hai Pod lỗi. Câu sau sẽ thu hẹp ngân sách gián đoạn.

**Nếu chỉ tăng CPU của máy mà bỏ qua taint thì điều gì còn chặn?**

Node trong pool vẫn từ chối Pod không có toleration phù hợp. Toleration mở khả năng vào node, còn selector và anti-affinity tiếp tục giới hạn vị trí.

## Q2. Kubelet có đang tự tạo vòng lặp restart?

Dựa trên Events và log nginx, sửa cả liveness và readiness về HTTP / port 80. Thêm startupProbe cùng URL, periodSeconds 2, failureThreshold 15. Giữ maxSurge 0, hạ maxUnavailable xuống 1 và giải thích vì sao không dùng 0 unavailable với hai hostname hiện có.

```bash
k describe pod -l app=shop
k logs -l app=shop --tail=10
sed -i 's/maxUnavailable: 2/maxUnavailable: 1/;s|path: /live|path: /|;s|path: /ready|path: /|; /livenessProbe:/i\        startupProbe: {httpGet: {path: /, port: 80}, periodSeconds: 2, failureThreshold: 15}' shop.yaml
k apply -f shop.yaml
k rollout status deploy/shop
```

**startup → liveness và readiness → rollout**

Startup cho phép khoảng 30 giây trước khi kết luận lỗi. Liveness thất bại liên tiếp dẫn đến restart. Readiness sai làm backend mất điều kiện phục vụ. Khi chỉ có hai vị trí, cần giải phóng một vị trí trước khi tạo bản thay thế.

**Nếu readiness sai nhưng liveness đúng thì restartCount và traffic thay đổi thế nào?**

Pod có thể chạy liên tục mà vẫn không Ready. Service thông thường loại endpoint đó khỏi traffic. Liveness thất bại đủ ngưỡng mới khiến kubelet khởi động lại container.

## Q3. HPA đề xuất nhiều hơn sức chứa

Theo `metrics.txt` ghi `avg_pct`, `desired` (làm tròn lên trước giới hạn), `capacity` theo hard anti-affinity vào `q3.txt`. Tạo HPA shop nhắm Deployment shop, CPU Utilization 60%, min 2, max bằng capacity hiện tại để tránh Pod Pending.

```bash
cat metrics.txt
printf 'avg_pct=75\ndesired=3\ncapacity=2\n' > q3.txt
k apply -f - <<'EOF'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: shop}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: shop}
  minReplicas: 2
  maxReplicas: 2
  metrics:
  - type: Resource
    resource:
      name: cpu
      target: {type: Utilization, averageUtilization: 60}
EOF
k describe hpa shop
```

**300m / 400m → 75% → ceil(2 × 75/60) → 3 → giới hạn 2**

CPU utilization lấy request làm mẫu số. Trần tạm này khóa số replica ở 2, chưa có khả năng scale out. Muốn mở trần phải bổ sung worker phù hợp hoặc thay đổi ràng buộc phân bố sau khi đánh giá rủi ro.

**Nếu tăng gấp đôi CPU request, cùng mức dùng, tỷ lệ sẽ thay đổi ra sao?**

Utilization giảm một nửa còn 37,5%. Phép tính thô ra ceil(2 × 37,5 / 60) = 2. Tuy vậy request lớn hơn có thể khiến scheduler khó tìm node hơn.
