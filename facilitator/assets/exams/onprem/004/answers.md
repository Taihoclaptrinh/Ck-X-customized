# On-prem 04 • Runtime • Từ kubelet đến containerd

Sửa lỗi kéo image rồi nối Pod UID với sandbox và container thật. Phân biệt lỗi CNI, OOM và eviction.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Dùng ./cri để đọc containerd trên node của Pod. Các sự cố cũ là mẫu.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n runtime "$@"; }
```

## Q1. Tách lỗi registry khỏi scheduling

Xem Events của worker và image trong ReplicaSet lỗi. Ghi `registry` theo tên miền chuẩn của Docker Hub và `tag` hỏng vào `q1.txt`. Sửa Deployment worker dùng `busybox:1.36`, giữ lệnh và đợi 1 replica Ready.

```bash
k describe pods -l app=worker
k get rs -o wide
printf 'registry=docker.io\ntag=ckx-missing-91\n' > q1.txt
k set image deployment/worker '*=busybox:1.36'
k rollout status deploy/worker
```

**scheduler → kubelet → CRI ImageService → registry**

Pod đã có node. ImagePullBackOff là thời gian chờ thử lại. Dùng message của lần Failed để phân biệt manifest không tồn tại với lỗi DNS, xác thực hay giới hạn lượt tải.

**Nếu chỉ xóa Pod đang BackOff, tại sao Pod mới lặp lại lỗi?**

ReplicaSet tạo bản thay thế từ cùng template lỗi. Thay đổi Deployment tạo template mới. Nếu lỗi thực tế là registry không truy cập được, đổi tag hợp lệ cũng chưa giải quyết được mạng.

## Q2. Ghép ba định danh

Sau rollout, dùng `./cri pods`, `./cri ps`, `./cri images`. Đây là crictl trên node của worker. Ghi `uid` Pod, `sandbox` và `container` (ID đầy đủ, bỏ prefix runtime) vào `q2.txt`. So sánh imageRef với tag.

```bash
uid=$(k get pods -l app=worker -o jsonpath='{.items[0].metadata.uid}')
sb=$(./cri pods | jq -r --arg u "$uid" '.items[]|select(.metadata.uid==$u and .state=="SANDBOX_READY")|.id')
cid=$(./cri ps | jq -r --arg s "$sb" '.containers[]|select(.podSandboxId==$s)|.id')
./cri images | jq '.images[].repoTags'
printf 'uid=%s\nsandbox=%s\ncontainer=%s\n' "$uid" "$sb" "$cid" > q2.txt
```

**Pod UID → RunPodSandbox → CreateContainer → StartContainer**

Sandbox giữ ngữ cảnh chung như mạng. Một container restart có thể có ID mới trong cùng sandbox. Đối chiếu lại sau khi Pod bị thay thế. Tag có thể đổi đích, còn digest nhận diện nội dung.

**Một Pod có ba container thì cần bao nhiêu sandbox ở trạng thái ổn định?**

Thông thường có một sandbox hoạt động cho Pod đó và ba ID container. Nếu chỉ một container bị restart, restartCount tăng và ID của nó thay đổi trong khi UID Pod có thể giữ nguyên.

## Q3. Cùng 137, hai cơ chế khác nhau

Đọc `history.txt`. Ghi `a` là tầng thiếu IP (IPAM/DNS/registry), `plugin`, `b_limit_mib`, `b_delta` số lần oom_kill tăng, `c_resource` theo event và `c_reason` theo Pod. Dùng `q3.txt`.

```bash
cat history.txt
printf '%s\n' a=IPAM plugin=flannel b_limit_mib=128 b_delta=1 c_resource=ephemeral-storage c_reason=Evicted > q3.txt
```

**sandbox → CNI ADD | cgroup OOM | kubelet eviction**

A chưa đến lúc chạy ứng dụng. B có bằng chứng OOM trong cgroup, kiểm tra working set và limit. C phải xử lý disk pressure và kiểm tra Pod thay thế. Riêng exit 137 không xác định ai đã gửi SIGKILL.

**Có thể dùng restartCount để đếm số lần Pod bị eviction không?**

Không. Eviction kết thúc Pod cũ. Controller có thể tạo Pod UID mới với restartCount bắt đầu lại. Muốn đếm eviction phải giữ events và trạng thái của các UID cũ.
