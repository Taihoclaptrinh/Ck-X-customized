# VPA • Right-size requests

Web luôn xin 250m CPU dù hầu như không có tải. Cần kiểm tra khuyến nghị trước khi áp dụng.

Chỉ cài recommender, dùng Metrics Server của K3s. Chờ vài chu kỳ thu thập. Khi status trống hãy xem kubectl -n sizing describe vpa web và kubectl top pods -n sizing.

## 1. Thu thập baseline

Tạo VPA web cho Deployment web ở chế độ Off. Đợi có target CPU và memory. Đọc kết quả từng container.

Metrics Server cung cấp số đo. VPA recommender tổng hợp lịch sử và đưa ra lowerBound, target, upperBound theo container.

~~~bash
kubectl -n sizing apply -f - <<'YAML'
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata: {name: web}
spec:
  targetRef: {apiVersion: apps/v1, kind: Deployment, name: web}
  updatePolicy: {updateMode: "Off"}
YAML
kubectl -n sizing describe vpa web
~~~

Không tự cập nhật • Có dữ liệu thật

## 2. Giới hạn recommendation

Đặt container policy wildcard *, RequestsOnly, minAllowed 25m/64Mi, maxAllowed 200m/192Mi. So sánh target với uncappedTarget.

minAllowed và maxAllowed chặn khuyến nghị quá nhỏ hoặc vượt ngân sách. uncappedTarget cho thấy giá trị trước giới hạn.

~~~bash
kubectl -n sizing apply -f - <<'YAML'
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata: {name: web}
spec:
  targetRef: {apiVersion: apps/v1, kind: Deployment, name: web}
  updatePolicy: {updateMode: "Off"}
  resourcePolicy:
    containerPolicies:
    - containerName: "*"
      controlledValues: RequestsOnly
      minAllowed: {cpu: 25m, memory: 64Mi}
      maxAllowed: {cpu: 200m, memory: 192Mi}
YAML
~~~

Floor và RequestsOnly • Ceiling

## 3. Thử thay đổi có kiểm soát

Đội ứng dụng chọn ngân sách thử nghiệm 100m/128Mi sau khi đọc target. Đặt requests này trên web, giữ limits 500m/320Mi. Chờ rollout thành công. So sánh với target để xác định phần dự phòng.

Off chỉ khuyến nghị. Dùng rollout thủ công và theo dõi latency dưới tải thực trước khi mang sizing sang production.

~~~bash
kubectl -n sizing set resources deploy/web --requests=cpu=100m,memory=128Mi --limits=cpu=500m,memory=320Mi
~~~

Requests mới và limits cũ • Pod mới sẵn sàng
