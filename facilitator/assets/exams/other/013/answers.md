# RBAC • On-call access review

Đội trực cần đọc log, CI cần xem rollout, còn ứng dụng chỉ được đọc đúng một ConfigMap. Một binding cũ đang cấp thừa quyền.

Ba tình huống độc lập. Dùng RoleBinding tại namespace đích, giữ nguyên ServiceAccount và các tài nguyên hệ thống. Verify thử cả quyền cần có lẫn các quyền bị cấm.

## 1. 01 · Cho phép đọc log

Cấp ops:triage quyền get/list/watch pods và get pods/log chỉ trong live. Cấm đọc Secret, tạo Pod, exec, xóa Pod và đọc Pod trong stage. Dùng Role và RoleBinding tên triage trong live.

Role định nghĩa hành động. Binding ở live liên kết quyền với danh tính ở ops. pods/log là subresource riêng nên quyền get pods không đủ.

~~~bash
kubectl -n live create role triage --verb=get,list,watch --resource=pods
kubectl -n live patch role triage --type=json -p '[{"op":"add","path":"/rules/-","value":{"apiGroups":[""],"resources":["pods/log"],"verbs":["get"]}}]'
kubectl -n live create rolebinding triage --role=triage --serviceaccount=ops:triage
~~~

Đọc được Pod và log • Không thể exec, sửa hoặc đọc Secret và stage

## 2. 02 · Tái sử dụng quyền giữa hai môi trường

Tạo ClusterRole rollout-view cho get/list/watch deployments.apps. Dùng hai RoleBinding cùng tên rollout-view ở live và stage cho ops:pipeline. Không cho patch, scale, đọc Secret hoặc xem Deployment ở ops. Không dùng ClusterRoleBinding.

ClusterRole dùng chung danh sách quyền. Mỗi RoleBinding chỉ cấp trong namespace của nó. Thử cùng lệnh ở ops để xác nhận ranh giới.

~~~bash
kubectl create clusterrole rollout-view --verb=get,list,watch --resource=deployments.apps
for ns in live stage; do
  kubectl -n "$ns" create rolebinding rollout-view --clusterrole=rollout-view --serviceaccount=ops:pipeline
done
~~~

Hai binding dùng chung ClusterRole • Đọc hai namespace, không scale hoặc mở toàn cluster

## 3. 03 · Thu hồi quyền tồn dư

ops:reader được đọc quá nhiều. Giữ Role legacy cho nhóm khác, thu hồi binding old-reader. Chỉ cho get configmaps/public-settings ở live. Không được list/watch, đọc internal-settings hay cập nhật dữ liệu. Thử can-i trước và sau khi sửa.

Xem subjects và roleRef trước khi bỏ binding. Quyền get giới hạn theo tên không cho phép liệt kê toàn bộ ConfigMap.

~~~bash
kubectl -n live delete rolebinding old-reader
kubectl -n live create role settings --verb=get --resource=configmaps --resource-name=public-settings
kubectl -n live create rolebinding settings --role=settings --serviceaccount=ops:reader
~~~

Giữ legacy, đọc được đúng ConfigMap • Không quyền rộng hoặc ghi
