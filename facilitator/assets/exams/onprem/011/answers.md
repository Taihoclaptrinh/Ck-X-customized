# On-prem 11 • Control plane • Quorum và phục hồi etcd

Tính quorum, kiểm tra hạn certificate rồi tạo snapshot thật và phục hồi sang một instance độc lập.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Hồ sơ HA là mẫu. Hai Pod etcd chỉ listen loopback của từng Pod, không phải datastore của k3s.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n drill "$@"; }
```

## Q1. Có hai API server khỏe, được dừng một máy?

Đọc `ha.txt`. Ghi `voters`, `quorum`, `budget` số voter khỏe có thể dừng thêm, `cert` đường dẫn tương đối certificate gây lỗi và `decision` (go/hold) cho đề xuất nâng cấp. Dùng `q1.txt`.

```bash
cat ha.txt
printf '%s\n' voters=3 quorum=2 budget=0 cert=etcd/peer.crt decision=hold > q1.txt
```

**peer TLS → số voter khỏe → quorum → khả năng ghi**

Learner chưa có phiếu. Dừng cp2 chỉ còn một voter khỏe. Khôi phục peer certificate của cp3 theo quy trình PKI, kiểm tra endpoint health, member list và sao lưu trước khi nâng cấp lần lượt control plane rồi worker. API server truy cập etcd, controller manager và scheduler dùng API server.

**Nếu LB vẫn thấy API server đang chạy nhưng etcd mất đa số thì một lần scale Deployment sẽ kẹt ở đâu?**

API không thể cam kết thay đổi mới vào etcd khi mất quorum. Controller không có desired state mới bền vững để tạo ReplicaSet hay Pod. Pod cũ có thể vẫn chạy trên worker.

## Q2. Chốt mốc trước triển khai

Dùng etcdctl trong Pod source đọc key /orders/release. Tạo snapshot `/work/before.db` bằng etcdctl snapshot save, xem etcdutl snapshot status với JSON. Ghi `revision` và `value` gốc vào `q2.txt`. Chỉ sau khi có snapshot, đặt key trên source thành `broken`.

```bash
k exec source -- etcdctl endpoint health
echo "value=$(k exec source -- etcdctl get /orders/release --print-value-only)" > q2.txt
k exec source -- etcdctl snapshot save /work/before.db
k exec source -- etcdutl snapshot status /work/before.db -w json | jq -r '"revision=\(.revision)"' >> q2.txt
cat q2.txt
k exec source -- etcdctl put /orders/release broken
```

**etcdctl → snapshot có hash → revision → ghi thay đổi**

Revision là mốc của keyspace, khác với số key hay phiên bản Kubernetes. Snapshot ở cùng PVC chỉ phục vụ diễn tập. Backup vận hành cần bản sao độc lập và kiểm tra khả năng restore.

**Có hash và revision rồi, bạn đã biết chắc dịch vụ khởi động được từ backup chưa?**

Chưa. Metadata giúp nhận diện mốc, kiểm tra hash khi restore giúp phát hiện hỏng file. Phải mở một instance từ dữ liệu đã khôi phục rồi đọc lại key mong đợi.

## Q3. Khởi động bản phục hồi riêng

Đọc `recovery.yaml` trước. Từ source, dùng etcdutl restore snapshot vào đúng data-dir trống `/work/new` rồi mới apply recovery.yaml. Hai Pod dùng chung PVC nhưng data-dir khác nhau. Không thay /work/live. So sánh endpoint status và cùng key giữa hai Pod.

```bash
cat recovery.yaml
k exec source -- etcdutl snapshot restore /work/before.db --data-dir=/work/new
k apply -f recovery.yaml
k wait --for=condition=Ready pod/recovery --timeout=120s
for p in source recovery; do
  k exec "$p" -- etcdctl endpoint status -w table
  k exec "$p" -- etcdctl get /orders/release
done
```

**snapshot → kiểm tra hash → data-dir mới → đọc độc lập**

Không chạy recovery trước khi restore vì etcd sẽ tự tạo data-dir. Hai tiến trình có loopback riêng và có thể cùng dùng cổng 2379. Với control plane thật còn phải xử lý membership, TLS và cache của watcher theo phiên bản etcd. Đây là khôi phục một keyspace độc lập.

**Điều gì quan trọng hơn khi phục hồi etcd của Kubernetes có nhiều client watch?**

Controller có thể giữ cache từ revision mới hơn bản khôi phục. Cần kế hoạch xử lý watch, revision và membership theo phiên bản. Lab chỉ phục hồi instance riêng và không thao tác với datastore của k3s.
