# Node • CRI, CNI and storage

Một Pod chạy được nhưng đội vận hành nhầm lẫn ID sandbox, địa chỉ mạng và driver cấp đĩa.

Q1–2 dùng bản chụp lúc setup tại /tmp/exam. Không xóa Pod sample. Q3 dùng hồ sơ mô phỏng, có thể thực hành tiếp bằng lab CSI Snapshot and recovery.

## 1. Ghép sandbox với Pod

Đọc sandbox.json và node.json. Tạo ConfigMap runtime với engine là tên runtime bỏ phiên bản, sandbox là ID CRI đầy đủ và uid là UID của sample.

Kubelet gọi CRI để tạo Pod sandbox và container trong sandbox. UID Pod, sandbox ID và containerID là ba giá trị khác nhau.

~~~bash
kubectl -n plumbing create cm runtime --from-literal=engine=containerd --from-literal=sandbox="$(jq -r .id /tmp/exam/sandbox.json)" --from-literal=uid="$(kubectl -n plumbing get pod sample -o jsonpath='{.metadata.uid}')"
~~~

Đúng runtime và sandbox • Khớp UID Pod

## 2. Đọc CNI chain

Tạo ConfigMap network với plugin là type đầu tiên trong cni.json, cidr là PodCIDR từ node.json và ip là IP Pod sample từ API. Đừng dùng IP node.

CNI cấu hình mạng cho sandbox. Đối chiếu plugin đầu tiên với IP Pod và PodCIDR của node.

~~~bash
kubectl -n plumbing create cm network --from-literal=plugin="$(jq -r '.plugins[0].type' /tmp/exam/cni.json)" --from-literal=cidr="$(jq -r .cidr /tmp/exam/node.json)" --from-literal=ip="$(kubectl -n plumbing get pod sample -o jsonpath='{.status.podIP}')"
~~~

Đúng plugin và dải IP • Đúng IP của sandbox

## 3. Phân loại lỗi gắn volume

Dữ liệu mô phỏng ở /tmp/exam/mount.txt. Lấy tên PV có CSI (pv), mã volume (handle), RPC thất bại (rpc) và thành phần cần xem logs (node hoặc controller cho key component). Lưu kết luận vào ConfigMap mount với các key pv, handle, rpc, component.

StorageClass chọn provisioner. local-path của K3s không phải CSI. Một PV do CSI cấp có spec.csi.driver và volumeHandle.

~~~bash
kubectl -n plumbing create cm mount --from-literal=pv=db --from-literal=handle=vol-28 --from-literal=rpc=NodePublishVolume --from-literal=component=node
~~~

Đọc đúng tín hiệu — pv, handle • Kết luận — rpc, component
