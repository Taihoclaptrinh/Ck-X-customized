# Ownership • Orphans and finalizers

Dọn workload hết hạn, giữ workload chuyển giao và xử lý một bản ghi bị kẹt khi xóa.

Chỉ thao tác trong owners. Không dùng --force. Xem metadata.ownerReferences và metadata.finalizers. Verify chấm trạng thái cuối, không phân biệt hai lệnh tạo cùng kết quả.

## 1. Xóa dây chuyền

Xóa Deployment old bằng foreground propagation. Đợi ReplicaSet ban đầu và Pod app=old biến mất.

Foreground deletion giữ owner trong khi garbage collector xử lý dependent có blockOwnerDeletion.

~~~bash
kubectl -n owners delete deployment old --cascade=foreground
~~~

Deployment và ReplicaSet cũ đã mất • Không còn Pod cũ

## 2. Bàn giao workload

Xóa Deployment keep bằng orphan. Giữ ReplicaSet gốc không còn owner và scale chính ReplicaSet lên 2 Pod Ready.

Orphan propagation giữ ReplicaSet và gỡ ownerReference. ReplicaSet vẫn duy trì Pod sau khi Deployment biến mất.

~~~bash
kubectl -n owners delete deploy keep --cascade=orphan
kubectl -n owners scale rs/$(cat /tmp/exam/keep) --replicas=2
~~~

RS gốc đã tách • RS vẫn reconcile

## 3. Hoàn tất cleanup trước khi xóa

ConfigMap invoice đã có deletionTimestamp. Đóng vai controller training.ckx.io/archive, sao chép nguyên data sang ConfigMap archive rồi gỡ đúng finalizer của mình. Quan sát đối tượng biến mất.

deletionTimestamp là yêu cầu xóa. Controller phải hoàn tất công việc rồi mới gỡ finalizer thuộc trách nhiệm của nó.

~~~bash
kubectl -n owners get cm invoice -o json | jq '{apiVersion,kind,metadata:{name:"archive"},data}' | kubectl apply -f -
kubectl -n owners patch cm invoice --type=json -p '[{"op":"test","path":"/metadata/finalizers/0","value":"training.ckx.io/archive"},{"op":"remove","path":"/metadata/finalizers/0"}]'
~~~

Bản lưu đủ dữ liệu • Yêu cầu xóa hoàn tất
