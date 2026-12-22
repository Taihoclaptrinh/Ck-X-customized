# On-prem 08 • Storage • Khôi phục sổ giao dịch

Bảo vệ PV của StatefulSet, sao lưu dữ liệu tĩnh và khôi phục sang volume độc lập. Đọc lỗi CSI sau attach.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Dùng local-path thật, không cần CSI bên ngoài. Hồ sơ CSI riêng là mẫu.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n vault "$@"; }
```

## Q1. Xác định nơi dữ liệu tồn tại

Từ ledger-0 lần tới PVC, PV và StorageClass. Ghi `pv` tên PV, `node` tên node, `binding` theo volumeBindingMode vào `q1.txt`. Đặt reclaimPolicy của riêng PV đó thành Retain. Xuất /data/orders.csv ra `backup.csv` trên jumphost, không TTY.

```bash
k get sts,pod,pvc -o wide
pv=$(k get pvc data-ledger-0 -o jsonpath='{.spec.volumeName}')
kubectl get pv "$pv" -o yaml
kubectl patch pv "$pv" -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
echo "pv=$pv" > q1.txt
echo "node=$(k get po ledger-0 -o jsonpath='{.spec.nodeName}')" >> q1.txt
echo "binding=$(kubectl get sc local-path -o jsonpath='{.volumeBindingMode}')" >> q1.txt
k exec ledger-0 -- cat /data/orders.csv > backup.csv
```

**StatefulSet → PVC → local-path → PV gắn với node**

WaitForFirstConsumer cho phép chọn vị trí trước khi cấp volume. Retain không tạo bản sao và không bảo vệ khi mất node. File này đứng yên. Với DB đang ghi cần công cụ backup nhất quán theo engine.

**Điều gì xảy ra nếu node chứa local-path biến mất dù reclaim policy là Retain?**

Retain ngăn quy trình reclaim tự xóa dữ liệu sau khi claim bị xóa. Nó không sao chép dữ liệu sang máy khác. Pod có thể Pending vì PV ràng buộc node đã mất.

## Q2. Phục hồi mà không đọc nhầm ổ cũ

Trước khi apply, sửa cả accessModes và claimName trong `restore.yaml` để reader dùng PVC restored độc lập, local-path ReadWriteOnce. Khôi phục backup.csv vào `/restore/orders.csv`. Giữ ledger-0 và bản gốc. Nếu đã tạo sai, chỉ tạo lại reader và restored.

```bash
sed -i 's/ReadWriteMany/ReadWriteOnce/;s/claimName: data-ledger-0/claimName: restored/' restore.yaml
k apply -f restore.yaml
k wait --for=condition=Ready pod/reader --timeout=180s
k exec -i reader -- sh -c 'cat > /restore/orders.csv' < backup.csv
k get pvc -o wide
k exec reader -- sha256sum /restore/orders.csv
sha256sum backup.csv
```

**backup → PVC mới → Pod reader → checksum**

ReadWriteOnce giới hạn ở một node, nhiều Pod trên node đó vẫn có thể dùng chung volume. Chỉ thấy cùng dữ liệu chưa đủ chứng minh đã khôi phục độc lập.

**Ba checksum trùng đã đủ nghiệm thu một database đang chạy chưa?**

Chưa. File đang thay đổi có thể không nhất quán giữa các trang dữ liệu và WAL. Cần phương pháp backup của engine, khởi động bản restore riêng và kiểm tra nghiệp vụ.

## Q3. Bound, attached nhưng FailedMount

Đọc `csi.txt`. Ghi `driver`, `rpc` đầu tiên lỗi, `node` cần xem log, `objects` (etcd/app) cho Kubernetes object, `rows` (etcd/app) cho bản ghi DB và `loss_min` số phút dữ liệu có nguy cơ mất. Dùng `q3.txt`.

```bash
cat csi.txt
printf '%s\n' driver=rbd.csi.ceph.com rpc=NodePublishVolume node=w2 objects=etcd rows=app loss_min=68 > q3.txt
```

**ControllerPublish → NodeStage → NodePublish → mount**

Attach đã thành công. Đọc log node plugin và quyền target ở w2. Phân biệt lỗi map thiết bị RBD/iSCSI với quyền export của NFS. Snapshot etcd chứa object, không chứa các hàng DB. Bản 10:15 thiếu tối đa 68 phút tới 11:23.

**Nếu VolumeAttachment vẫn false thì bạn sẽ đổi hướng điều tra ra sao?**

Với driver cần attach, kiểm tra external-attacher, ControllerPublishVolume và khả năng backend gắn volume vào đúng node trước. Một số driver như NFS không cần bước attach, phải kiểm tra đặc tính driver.
