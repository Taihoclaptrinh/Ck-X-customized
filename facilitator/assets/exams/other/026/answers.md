# Scheduling • Priority and preemption

Một slot duy nhất đang bận. Batch quan trọng có được phép đẩy workload cũ đi hay chỉ đứng đầu hàng chờ?

Làm đúng thứ tự, giữ waiting trong hàng đợi và không tự xóa low. Hai manifest đã có trong /tmp/exam. Pod pause chỉ chiếm slot scheduler, không chạy server.

## 1. Xếp thứ tự

Tạo hai PriorityClass không globalDefault. queued giá trị -50, Never. urgent giá trị -10, PreemptLowerPriority. So sánh với offline.

PriorityClass là tài nguyên toàn cluster. Điểm cao hơn đứng trước trong hàng đợi. Các mức âm giữ ưu tiên dưới Pod hệ thống thông thường.

~~~bash
kubectl -n priority apply -f - <<'YAML'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: queued}
value: -50
globalDefault: false
preemptionPolicy: Never
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: urgent}
value: -10
globalDefault: false
preemptionPolicy: PreemptLowerPriority
YAML
~~~

queued • urgent

## 2. Xác định lý do Pending

Apply waiting.yaml vào priority. Giữ nodeSelector và hostPort. Xem describe, lưu ConfigMap queue có key reason lấy từ condition PodScheduled=False của waiting.

HostPort giống nhau trên cùng node gây xung đột scheduler mà không cần tiêu thụ nhiều RAM. Never không chủ động đẩy Pod khác đi.

~~~bash
kubectl -n priority apply -f /tmp/exam/waiting.yaml
kubectl -n priority describe pod waiting
kubectl -n priority create cm queue --from-literal=reason=Unschedulable
~~~

Không tự preempt • Scheduler xác nhận xung đột

## 3. Quan sát preemption

Apply urgent.yaml. Đợi urgent Ready, kiểm tra low đã biến mất và waiting vẫn Pending. Xem events có reason Preempted hoặc Preempting.

PreemptLowerPriority cho phép giải phóng slot. Pod không có controller sẽ không được tái tạo. Xem sự kiện trên Pod nạn nhân trước khi event hết hạn.

~~~bash
kubectl -n priority apply -f /tmp/exam/urgent.yaml
kubectl -n priority get events --sort-by=.lastTimestamp
~~~

Urgent giữ slot • Scheduler evict low
