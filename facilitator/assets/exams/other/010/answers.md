# CSI • Snapshot and recovery

Đội vận hành cần quay lại dữ liệu trước một lần nâng cấp nhưng vẫn giữ bản đang chạy.

Làm tuần tự. Dùng driver hostpath thử nghiệm trên node có plugin, không phải backup ngoài cluster. Dừng ghi và sync trước khi chụp. Nếu Pending, xem events và CSINode. Retain giữ PV khi xóa claim, không bảo vệ khi hủy lab.

## 1. Cấp volume theo node

Tạo StorageClass local-csi dùng hostpath.csi.k8s.io, WaitForFirstConsumer và Retain. Tạo PVC ledger RWO 1Gi. Dùng nodeSelector lab.ckx.io/csi=ready cho cả hai Pod để chọn node có plugin. Quan sát Pending rồi tạo Pod ledger (busybox:1.36, sleep 86400) mount claim ở /data. Ghi v1 vào /data/version rồi sync.

~~~bash
kubectl -n recovery apply -f - <<'YAML'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: local-csi}
provisioner: hostpath.csi.k8s.io
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Retain
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: ledger}
spec:
  storageClassName: local-csi
  accessModes: [ReadWriteOnce]
  resources:
    requests: {storage: 1Gi}
---
apiVersion: v1
kind: Pod
metadata: {name: ledger}
spec:
  nodeSelector: {lab.ckx.io/csi: ready}
  containers:
  - name: app
    image: busybox:1.36
    command: [sleep, "86400"]
    volumeMounts:
    - {name: disk, mountPath: /data}
  volumes:
  - name: disk
    persistentVolumeClaim: {claimName: ledger}
YAML
kubectl -n recovery wait --for=condition=Ready pod/ledger --timeout=180s
kubectl -n recovery exec ledger -- sh -c 'echo v1 >/data/version && sync'
~~~

Class dùng CSI, cấp muộn và giữ PV • Claim Bound và file đọc được

## 2. Chụp trạng thái nhất quán

Dùng class csi-hostpath-snapclass tạo snapshot before từ ledger. Đợi readyToUse và tìm tên VolumeSnapshotContent. Chỉ sau khi sẵn sàng mới ghi v2 vào file nguồn.

~~~bash
kubectl -n recovery apply -f - <<'YAML'
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata: {name: before}
spec:
  volumeSnapshotClassName: csi-hostpath-snapclass
  source: {persistentVolumeClaimName: ledger}
YAML
kubectl -n recovery wait --for=jsonpath='{.status.readyToUse}'=true volumesnapshot/before --timeout=180s
kubectl -n recovery exec ledger -- sh -c 'echo v2 >/data/version && sync'
~~~

Đúng source và class • Đã liên kết và có thể phục hồi

## 3. Chứng minh phục hồi

Tạo PVC restored cùng class và kích thước với dataSource là before. Mount vào Pod restored tại /data. Chứng minh file phục hồi còn v1 trong khi ledger đang là v2.

~~~bash
kubectl -n recovery apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: restored}
spec:
  storageClassName: local-csi
  accessModes: [ReadWriteOnce]
  resources:
    requests: {storage: 1Gi}
  dataSource: {name: before, kind: VolumeSnapshot, apiGroup: snapshot.storage.k8s.io}
---
apiVersion: v1
kind: Pod
metadata: {name: restored}
spec:
  nodeSelector: {lab.ckx.io/csi: ready}
  containers:
  - name: app
    image: busybox:1.36
    command: [sleep, "86400"]
    volumeMounts:
    - {name: disk, mountPath: /data}
  volumes:
  - name: disk
    persistentVolumeClaim: {claimName: restored}
YAML
kubectl -n recovery wait --for=condition=Ready pod/restored --timeout=180s
kubectl -n recovery exec restored -- cat /data/version
kubectl -n recovery exec ledger -- cat /data/version
~~~

PVC mới Bound từ snapshot • Hai bản khác nhau
