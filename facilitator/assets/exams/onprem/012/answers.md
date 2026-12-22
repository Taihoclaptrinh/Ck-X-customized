# On-prem 12 • Capstone • Pod xanh, checkout vẫn lỗi

Đi từ DNS và EndpointSlice tới quyền file trong container. Dùng bằng chứng để rollback đúng revision rồi xác minh từ client.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Các lỗi nằm trong workload thật. Setup tạo lần lượt hai revision. Đợi file incident.json xuất hiện.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n checkout "$@"; }
```

## Q1. Từ DNS đến EndpointSlice

Đợi `incident.json`. Từ client phân giải checkout.checkout.svc.cluster.local. Sửa duy nhất selector của Service checkout, giữ ClusterIP. Ghi `ip` ClusterIP, `port` cổng backend và `ready` số địa chỉ Ready vào `q1.txt`. HTTP còn lỗi, giữ hiện trạng cho Q2.

```bash
k exec client -- nslookup checkout.checkout.svc.cluster.local
k get svc checkout -o yaml
k get po --show-labels
k patch svc checkout --type=merge -p '{"spec":{"selector":{"app":"web"}}}'
k get endpointslice -o yaml
echo "ip=$(k get svc checkout -o jsonpath='{.spec.clusterIP}')" > q1.txt
printf 'port=80\nready=2\n' >> q1.txt
```

**DNS → ClusterIP → selector → 2 endpoints**

DNS chứng minh tên phân giải được. TCP probe chỉ xác nhận cổng mở. Hai địa chỉ Ready chưa chứng minh worker đọc được file.

**Nếu request chuyển từ lỗi kết nối sang HTTP 403 sau sửa selector, đã có tiến bộ gì?**

Có phản hồi HTTP nghĩa là đã đến một HTTP server. Đối chiếu log nginx với client và thời điểm gọi để biết có đúng backend. Phân biệt từ chối của ứng dụng với timeout tầng mạng.

## Q2. Từ HTTP status xuống Linux

Trước rollback, từ client dùng wget -S gọi `http://checkout/index.html`. Lưu log lỗi nginx chứa tên file và lỗi hệ điều hành vào `error.txt`. Dùng stat theo symlink và ps kiểm tra UID của worker. Ghi `status` HTTP, `errno` dạng số, `mode` bát phân ba chữ số, `owner` UID file, `worker` tên user tiến trình con vào `q2.txt`.

```bash
k exec client -- wget -S -O- http://checkout/index.html
k logs -l app=web --tail=100 > error.txt
grep 'Permission denied' error.txt
k exec deploy/web -- stat -Lc '%a %u' /usr/share/nginx/html/index.html
k exec deploy/web -- ps
printf 'status=403\nerrno=13\nmode=600\nowner=0\nworker=nginx\n' > q2.txt
```

**TCP Ready → GET → open(2) → EACCES → 403**

Master có thể chạy root nhưng worker đọc file bằng user nginx. 384 thập phân là 0600, chỉ owner đọc được. Không chmod trực tiếp volume ConfigMap. Cần sửa Pod template hoặc quay lại revision tốt.

**Vì sao kubectl exec rồi cat được nội dung nhưng request người dùng lại bị từ chối?**

Shell exec có thể chạy bằng UID 0 trong khi nginx worker đã hạ quyền. Cùng đường dẫn và mount, hai UID khác nhau dẫn tới hai kết quả kiểm tra quyền khác nhau.

## Q3. Phục hồi và chứng minh đúng nội dung

Xem lịch sử và so sánh template các ReplicaSet. Ghi `good` là số revision tốt ban đầu vào `q3.txt`. Dùng rollout undo về revision đó, giữ hai replica và ConfigMap page. Từ client tải /index.html qua Service rồi lưu body nguyên byte vào `response.txt`. Nêu điểm mù của probe hiện tại.

```bash
k rollout history deploy/web
k get rs -o json | jq '.items[]|[.metadata.annotations["deployment.kubernetes.io/revision"],.spec.template.spec.volumes]'
echo good=1 > q3.txt
k rollout undo deploy/web --to-revision=1
k rollout status deploy/web
k exec client -- wget -T 5 -qO- http://checkout/index.html > response.txt
k get cm page -o jsonpath='{.data.index\.html}' | cmp - response.txt
```

**rollout undo → Pod template 0644 → GET → so sánh byte**

Rollback Deployment không hoàn tác Service hay nội dung ConfigMap. HTTP readiness cho đúng URL sẽ phát hiện 403. Smoke test so sánh body còn phát hiện được bản sai nội dung nhưng trả 200.

**Nếu sau rollback trả 200 nhưng nội dung cũ thì kiểm tra tiếp lớp nào?**

Đối chiếu ConfigMap, file thực tế trên từng Pod, cách mount, cache và endpoint. Deployment rollback khôi phục Pod template, không tua ngược nội dung của object khác có cùng tên.
