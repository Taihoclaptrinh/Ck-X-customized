# API • Watch, informer and reconciliation

Một dashboard hiển thị số replica cũ dù API server đã ghi thay đổi. Tách lỗi quan sát khỏi lỗi controller.

Dùng hai terminal cho phần watch. Q3 là bài phân tích trace của informer, không chạy controller Go. resourceVersion là chuỗi opaque, không dùng phép cộng để đoán phiên bản.

## 1. Quan sát controller tự phục hồi

Chạy kubectl -n control get pods -w. Xóa đúng Pod có UID ghi trong /tmp/exam/old-uid. Giữ nguyên Deployment cart và chờ 2 Pod Ready. Tạo ConfigMap tree có key owner là tên ReplicaSet hiện tại và key child là UID của một Pod đang chạy thuộc ReplicaSet đó.

Deployment quản lý ReplicaSet. ReplicaSet bù Pod thiếu bằng Pod mới có UID khác. Xóa Pod không thay đổi số lượng mong muốn.

~~~bash
old=$(cat /tmp/exam/old-uid)
pod=$(kubectl -n control get pods -o json | jq -r --arg id "$old" '.items[]|select(.metadata.uid==$id)|.metadata.name')
kubectl -n control delete pod "$pod"
kubectl -n control rollout status deploy/cart
kubectl -n control get pods -l app=cart -o json | jq -r '.items[]|[.metadata.ownerReferences[0].name,.metadata.uid]|@tsv'
# Thay hai giá trị từ cùng một dòng
kubectl -n control create cm tree --from-literal=owner=RS_NAME --from-literal=child=POD_UID
~~~

Đã thay Pod cũ và khôi phục đủ replica • UID khớp chuỗi sở hữu

## 2. Sửa observer không nhận event

Cấp observer quyền get, list, watch Pods trong control nhưng không được xóa Pod hoặc đọc Secret. Dùng --as=system:serviceaccount:control:observer với get pods -w và thay đổi một label từ cửa sổ khác.

Client LIST lấy trạng thái và resourceVersion, sau đó WATCH thay đổi. Kiểm tra quyền của chính ServiceAccount chạy observer.

~~~bash
kubectl -n control create role observe --verb=get,list,watch --resource=pods
kubectl -n control create rolebinding observe --role=observe --serviceaccount=control:observer
kubectl -n control get pods -w --as=system:serviceaccount:control:observer
~~~

Được đọc và watch • Không được xóa hoặc xem secret

## 3. Khôi phục cache bị stale

Dữ liệu mô phỏng ở /tmp/exam/cache.txt. Xác định mã HTTP (code), hành động phục hồi (action, LIST hoặc RETRY), phiên bản bắt đầu WATCH mới (start) và key duy nhất còn lại sau event cuối (remaining). Lưu kết luận vào ConfigMap cache với các key code, action, start, remaining.

SharedInformer đồng bộ cache và phát thông báo cho handler. Khi WATCH trả 410 Gone, client cần LIST lại, thay cache và tiếp tục WATCH từ resourceVersion mới.

~~~bash
kubectl -n control create cm cache --from-literal=code=410 --from-literal=action=LIST --from-literal=start=rv-d --from-literal=remaining=cart
~~~

Đọc đúng tín hiệu — code, action • Kết luận — start, remaining
