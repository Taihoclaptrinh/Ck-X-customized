# On-prem 05 • Core • Job tồn tại nhưng không có Pod

Khôi phục lịch đối soát bằng ServiceAccount, ConfigMap và Secret. Lần từ CronJob qua Job controller tới output.

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Chạy Job thủ công từ template, giữ lịch ở trạng thái suspend.

```bash
cd /tmp/exam
unalias k 2>/dev/null || true
k() { kubectl -n ledger "$@"; }
```

## Q1. FailedCreate trước khi vào scheduler

Xem `kubectl -n ledger describe job incident`, Events và `reconcile.yaml`. Khôi phục danh tính thiếu, tắt tự mount token trên ServiceAccount. Không cấp Role hay sửa Job. Giữ Job incident để tìm lỗi kế tiếp.

```bash
k describe job incident
k get events --sort-by=.lastTimestamp
k create sa auditor --dry-run=client -o json | jq '.automountServiceAccountToken=false' | k apply -f -
k get pods -w
# Ctrl+C khi thấy Pod incident
```

**Job controller → API admission → Pod → scheduler**

Controller gửi yêu cầu tạo Pod nhưng admission không tìm thấy ServiceAccount. Chưa có Pod để scheduler xếp lịch. Controller sẽ thử lại. Token API không cần cho việc kubelet nạp biến môi trường từ Secret.

**Vì sao xem log scheduler đầu tiên sẽ không tìm được lỗi này?**

Scheduler cần một Pod đã được API chấp nhận và chưa bind. Ở đây admission từ chối ngay yêu cầu tạo Pod của Job controller, nên scheduler chưa có đối tượng để xử lý.

## Q2. Sửa nguồn cấu hình đúng tầng

So sánh Pod incident với các key hiện có. Sửa `reconcile.yaml` rồi apply vào CronJob. REGION phải đọc key có sẵn của schedule, TOKEN từ bank. Cấm chạy chồng lịch, giữ suspend và backoffLimit 0. Không sửa dữ liệu để chiều theo template cũ.

```bash
k describe pods -l job-name=incident
k get cm schedule -o json | jq '.data|keys'
k get secret bank -o json | jq '.data|keys'
sed -i 's/key: zone/key: region/; s/Policy: Allow/Policy: Forbid/' reconcile.yaml
k apply -f reconcile.yaml
```

**Pod đã được xếp lịch → kubelet tra key → CreateContainerConfigError**

Đến đây scheduler đã làm xong. Sửa CronJob chỉ ảnh hưởng Job mới. Forbid kiểm soát những lần chạy do cùng CronJob lên lịch, không khóa mọi Job do người vận hành tạo thủ công.

**Nếu chỉ sửa CronJob, vì sao Pod của incident chưa tự đổi biến môi trường?**

Job đang tồn tại giữ template riêng. Kubelet vẫn tìm key mà Pod cũ yêu cầu. Tạo một lần chạy mới từ CronJob vừa sửa để kiểm tra đúng bản thay đổi.

## Q3. Chứng minh bản sửa bằng lần chạy mới

Tạo Job `replay` từ CronJob đã sửa. Đợi hoàn thành. Ghi `job_uid` lấy từ controller ownerReference của Pod replay và `node` thực thi vào `q3.txt`. Giữ log duy nhất dòng settled:sg. Vì sao incident vẫn lỗi?

```bash
k create job replay --from=cronjob/reconcile
k wait --for=condition=complete job/replay --timeout=120s
k logs job/replay
k get po -l job-name=replay -o json | jq -r '.items[]|select(.status.phase=="Succeeded")|"job_uid=\(.metadata.ownerReferences[]|select(.controller)|.uid)\nnode=\(.spec.nodeName)"' > q3.txt
```

**CronJob template → Job mới → Pod → node → log**

Job cũ giữ bản sao Pod template trước khi sửa. Job thủ công lấy bản sao mới ngay cả khi lịch bị suspend. Đối chiếu UID tránh nhầm giữa hai Job trùng tên đã bị tạo lại.

**Nếu cùng tên replay được tạo lại, bằng chứng nào giúp tránh dùng log cũ?**

So ownerReference.uid với UID của Job hiện tại và ghi nhận thời gian tạo. Tên có thể dùng lại. Completed chỉ xác nhận tiến trình kết thúc thành công theo quy tắc Job.
