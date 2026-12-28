# CK-X · Hướng dẫn agent viết và kiểm tra lab

## Nhật ký khi hướng dẫn người dùng học

- Khi người dùng học trong CK-X, xem [nhật ký](docs/nhat-ky-hoc/README.md) và mở đúng file của lab hoặc chủ đề. Sau mỗi lượt hỏi bài, trả lời tình huống hoặc phân tích output, nối thêm tóm tắt tiếng Việt theo ngày vào file đó. Nếu là chủ đề mới, tạo file Markdown và thêm liên kết vào mục lục. Cập nhật điểm đang học khi có thay đổi.
- Phân biệt câu hỏi, suy luận ban đầu của người học, phản hồi giải thích, bằng chứng và phần còn mở. Giữ các lượt cũ khi người học đổi cách hiểu. Chỉ ghi điểm Verify có bằng chứng. Không chép thông tin bí mật, không tự làm bài để bổ sung nhật ký. Bỏ qua trao đổi thuần sửa code hoặc thao tác Git.
- Khi phỏng vấn Kubernetes, đọc [tiến trình phỏng vấn](docs/nhat-ky-hoc/kubernetes/phong-van-kien-truc.md) và tiếp tục từ câu đang mở. Mỗi lượt hỏi một câu trong chat, đợi người học trả lời rồi nhận xét từng ý và ghi mức hiểu theo tiêu chí trong file. Khi học viên làm lab K8s liên quan, nối bằng chứng từ nhật ký lab vào chủ đề tương ứng và dùng tình huống đó để hỏi lại. Giữ riêng điểm Verify và mức hiểu.

## Phạm vi hướng dẫn viết lab

Áp dụng khi tạo, sửa hoặc rà soát lab CK-X. Ưu tiên hướng dẫn này cho **Practice → Other**. Chỉ sửa nhóm người dùng yêu cầu. Mục tiêu là học viên có thể đọc đề, tự làm, tự chẩn đoán rồi giải thích được hệ thống vận hành thế nào.

## 1. Trước khi viết

1. Đọc `git status -sb`, [danh mục lab](facilitator/assets/exams/labs.json) và [sổ tay CK-X](docs/ck-x-hien-tai.md). Tìm theo `id`, lần theo `assetPath`. Other có cả thư mục `other/`, `helm/` và `elk/`. Ví dụ Helm 01 nằm ở `other/002`.
2. Đọc cùng lúc đề, setup, dữ liệu mẫu, đáp án và **từng script chấm** của lab gần nhất. Dùng [Network 01](facilitator/assets/exams/other/020) cho bài chẩn đoán, [Helm 01](facilitator/assets/exams/other/002) cho bài tuần tự, [ELK 03](facilitator/assets/exams/elk/003) cho cấu hình agent và [Helm 05](facilitator/assets/exams/helm/005) cho GitOps.
3. Với lab cũ, đọc biên bản kiểm tra ở cuối `prerequisites.md` nếu có. Xác định phần cần chạy lại theo mục 7. Không dùng dấu tick của học viên làm bằng chứng kiểm thử phiên bản mới.
4. Kiểm tra `docker compose ps -a`. Nếu CK-X đang chạy, đọc `docker compose exec -T redis redis-cli get current-exam-id`. Giữ phiên và bài đang làm. Không tự reset Redis, kết thúc phiên, tạo cluster thay thế phiên đang học hay chạy đáp án trên tài nguyên của học viên. Kiểm tra kubeconfig trước khi chạy lệnh, context mặc định trên host có thể thuộc dự án khác.

## 2. Thiết kế từ sự cố đến bằng chứng

Chọn một sự cố cụ thể, nêu ai chịu ảnh hưởng, biểu hiện và điều kiện khôi phục. Với lab mới, có thể chia ba câu theo trình tự **quan sát → sửa → kiểm chứng khi có thay đổi**. Dùng số câu phù hợp với tình huống. Ghi rõ câu độc lập hay cần giữ kết quả câu trước.

Lập bảng này trước khi viết. Mỗi tiêu chí phải có cách kiểm chứng và ít nhất một cách làm sai mà validator cần loại.

| Câu | Có sẵn sau setup | Học viên thay đổi | Bằng chứng đạt | Ca sai cần loại | Sau câu tiếp theo |
|---|---|---|---|---|---|
| Q1 | Service có DNS, selector sai, Pod Ready | Sửa selector của Service | EndpointSlice có backend đúng và front nhận body api | Chỉ đổi nhãn một Pod tạm | Front vẫn gọi được |
| Q2 | Có front, guest và impostor | Giới hạn ingress theo namespace và label | Front thành công, hai client sai bị chặn | Hai selector đặt ở hai phần tử from | Giữ ingress khi khóa egress |
| Q3 | DNS và API đang dùng được | Giới hạn egress của front | DNS và API còn hoạt động, front không gọi được other, guest vẫn gọi được | Chặn mọi traffic hoặc làm hỏng backend | Chấm lại Q1–Q3 |

Nếu bài là mô phỏng, chỉ rõ file nào chứa dữ liệu giả, trường nào lấy từ cluster, cần nộp kết quả ở đâu. Không yêu cầu học viên gây OOM, làm đầy đĩa hoặc ngắt dịch vụ thật để tạo bằng chứng.

## 3. Tạo đúng các file CK-X sử dụng

Từ gốc repo, tra ID và đường dẫn chưa dùng. Tạo thư mục dưới `facilitator/assets/exams/`. Ví dụ dưới dùng ID và thư mục minh họa, không đăng ký lại lab có sẵn.

~~~text
assets/exams/other/NNN/
├── config.json
├── assessment.json
├── answers.md
├── prerequisites.md
└── scripts/
    ├── setup/q1_setup.sh
    ├── starter/                  # Chỉ khi cần file mẫu
    └── validation/
        ├── q1_s1.sh
        └── q1_s2.sh
~~~

Thêm một phần tử vào mảng `labs` của `labs.json`. `assetPath` tính từ `facilitator/`. Đo thời gian khởi tạo, số node và nhu cầu RAM theo workload. Không lấy thời gian chờ làm cách che setup lỗi.

~~~json
{
  "id": "service-debug-001",
  "assetPath": "assets/exams/other/NNN",
  "name": "Service • DNS đúng nhưng không có backend",
  "category": "Other",
  "description": "Khôi phục kết nối từ frontend tới API và kiểm tra bằng HTTP.",
  "warmUpTimeInSeconds": 180,
  "difficulty": "Medium",
  "examDurationInMinutes": 120
}
~~~

Trong `config.json`, `lab` trùng ID đăng ký. `questions` tính từ thư mục lab, `answers` tính từ `facilitator/`. `workerNodes` là số agent k3d. Chọn đủ node cho ràng buộc scheduling. Thời lượng danh mục và cách hiển thị timer Practice là hai việc riêng.

~~~json
{
  "lab": "service-debug-001",
  "workerNodes": 1,
  "answers": "assets/exams/other/NNN/answers.md",
  "questions": "assessment.json",
  "totalMarks": 100,
  "lowScore": 40,
  "mediumScore": 60,
  "highScore": 90,
  "learningFlow": {
    "title": "Từ tên Service tới backend",
    "problem": "Frontend phân giải được tên API nhưng request thất bại.",
    "flow": ["Đối chiếu selector với nhãn Pod.", "Kiểm tra EndpointSlice.", "Gọi HTTP từ frontend."],
    "takeaway": "DNS, lựa chọn backend và phản hồi ứng dụng cần ba bằng chứng riêng."
  }
}
~~~

Trong `assessment.json`, dùng ID câu kiểu chuỗi liên tiếp từ "1" cho lab mới. Giữ ID cũ khi sửa câu vì Redis lưu Verify theo exam ID và question ID. Mỗi tiêu chí có ID riêng trong câu, tên script là tên file đơn, điểm nguyên dương. Cộng điểm toàn lab bằng totalMarks. Ví dụ một câu hoàn chỉnh cho lab nhỏ, dùng lại cách dựng môi trường của [Network Q1](facilitator/assets/exams/other/020/scripts/setup/q1_setup.sh).

~~~json
{
  "questions": [{
    "id": "1",
    "machineHostname": "ckad9999",
    "namespace": "services",
    "concepts": ["services", "DNS", "troubleshooting"],
    "question": "**Khôi phục kết nối checkout**\n\nPod front ở clients phân giải được tên api nhưng không nhận phản hồi. Deployment api trong services đã Ready.\n\n**1. Quan sát** — Chạy `kubectl -n services get pods --show-labels` và `kubectl -n services describe svc api`. So sánh nhãn với selector.\n\n**2. Sửa** — Chỉ sửa spec.selector của Service api trong services để chọn app=api. Giữ cổng 5678 và Deployment hiện tại.\n\n**Tự kiểm tra** — Dùng `kubectl -n services get endpointslice -l kubernetes.io/service-name=api`. Đợi có địa chỉ Ready. Chạy `kubectl -n clients exec front -- curl -fsS --max-time 4 http://api.services.svc.cluster.local:5678`. Cần nhận đúng api.\n\n**Phỏng vấn** — Vì sao DNS đúng mà ứng dụng vẫn mất kết nối?",
    "verification": [
      {"id":"1","description":"Service chọn app=api và có endpoint Pod Ready","verificationScriptFile":"q1_s1.sh","expectedOutput":"0","weightage":40},
      {"id":"2","description":"Pod front nhận đúng body api qua DNS Service","verificationScriptFile":"q1_s2.sh","expectedOutput":"0","weightage":60}
    ],
    "afterVerify": {
      "path": "Service selector → EndpointSlice được cập nhật → proxy chọn backend cho request từ front",
      "explanation": "DNS trả về ClusterIP của Service. Controller theo dõi nhãn và trạng thái Pod để cập nhật EndpointSlice. Proxy dùng thông tin đó để chuyển tiếp tới backend. EndpointSlice trống vẫn có thể đi cùng một bản ghi DNS hợp lệ."
    }
  }]
}
~~~

### Quy tắc viết đề

- Viết tiếng Việt, giữ tên kỹ thuật chính xác. Nêu lý do phải làm, trạng thái ban đầu, đối tượng được sửa, thứ cần giữ, lệnh tự kiểm tra và kết quả mong đợi. Ghi cả namespace nguồn lẫn đích khi khác nhau.
- Khi tạo workload, nêu tên resource, container, image kèm tag, command, port, selector, đường mount và key cần thiết. Khi sửa YAML, nêu file, đường dẫn trường và trường ngang cấp. Phân biệt cấp Pod, container và Deployment. Dùng tên file tuyệt đối hoặc cho lệnh `cd` trước.
- Chỉ rõ cách đưa file vào hệ thống. Chẳng hạn thay Helm template cần upgrade đúng release, namespace và thứ tự các file values. Sửa bản nháp Fluentd cần cập nhật đúng key ConfigMap rồi nạp lại. GitOps cần commit, publish và đối chiếu SHA. Nêu lúc phải chờ, kiểm tra Event nào và cách thử lại mà không mất dữ liệu.
- Đề phải đủ dữ kiện để làm mà không mở đáp án. Đặt lời giải đầy đủ và cách hoàn tác trong `answers.md`. Câu phỏng vấn để tự trả lời, không chấm ngầm. `afterVerify` giải thích ai gọi ai, ai đồng bộ gì, lý do lỗi và bằng chứng đã sửa. Phân biệt đường điều khiển với đường request.
- [Question Service](app/public/js/components/question-service.js) ánh xạ concepts sang tài liệu và hiển thị tối đa ba link. Kiểm tra đúng chủ đề, ưu tiên tài liệu chính thức. Dùng chữ đậm, xuống dòng và code nội dòng trong question. Thử hiển thị các ký tự đặc biệt, glob và lệnh copy. [exam.js](app/public/js/exam.js) chỉ hiển thị afterVerify khi đủ tiêu chí, mở ngay sau Verify và thu gọn khi quay lại.
- Trong `prerequisites.md`, ghi công cụ, phiên bản, node, RAM, mạng, phụ thuộc CRD và cách phân biệt setup lỗi với lỗi cố ý. Cập nhật danh mục và số liệu trong sổ tay nếu thay đổi phạm vi.

## 4. Setup và chấm đúng cơ chế chạy

[Entrypoint](facilitator/entrypoint.sh) đóng gói `scripts/` thành `assets.tar.gz` lúc container facilitator khởi động. Nếu thư mục cha của lab có `shared/`, nó được chép vào `scripts/shared/`. Sau đó entrypoint xóa scripts trong container. Không chạy trực tiếp entrypoint trên thư mục nguồn. Kiểm tra [.dockerignore](facilitator/.dockerignore) và gitignore vì file .log, archive hoặc Dockerfile mẫu có thể bị bỏ qua.

[Jumphost](jumphost/scripts/prepare-exam-env.sh) giải nén vào `/tmp/exam-assets`, cấp quyền chạy rồi gọi **mọi** file khớp `scripts/setup/q*_setup.sh` trước khi học viên làm bài. Không có hook tự chạy khi chuyển câu. Đừng dựa vào thứ tự số của glob. Nếu bước sau phụ thuộc bước trước, dùng một `q1_setup.sh` điều phối.

- Dùng Bash với `set -euo pipefail`, kubeconfig `/home/candidate/.kube/kubeconfig` và đường dẫn tuyệt đối. Tạo `/tmp/exam` rồi chép file starter từ `/tmp/exam-assets/scripts/starter/` sang đó để học viên sửa. Dữ liệu đối chiếu giữ riêng. Không dùng mật khẩu thật, không commit private key.
- Ghim phiên bản. Kiểm tra K3s đã có CRD, controller, port hoặc lớp lưu trữ nào trước khi cài thêm. Dùng wait hoặc rollout status có timeout. Chờ cả Pod probe nếu dùng exec. Kiểm tra tài nguyên thật sau setup vì vòng lặp prepare có thể báo hoàn tất dù một script con lỗi.
- [Bộ chấm](facilitator/src/services/jumphostService.js) chạy mỗi file từ `/tmp/exam-assets/scripts/validation/` bằng SSH riêng. Mã thoát 0 là đạt, khác 0 là trượt. Giữ expectedOutput theo mẫu. In dòng "fail" mà thoát 0 vẫn được điểm. Không phụ thuộc lệnh cd hoặc biến của script trước.
- Mỗi tiêu chí đo một kết quả rõ ràng. Ưu tiên JSON và `jq -e` thay vì grep YAML theo khoảng trắng. Kiểm tra đúng namespace, tên, owner, nhãn và trạng thái. Với bài kết nối, thử từ đúng client, kiểm tra cả mã trả về và body. Khi yêu cầu chặn truy cập, dùng client hợp lệ làm đối chứng để loại trừ backend đã chết.
- Validator không sửa hộ bài, không tự deploy, không ghi log Secret. Khi trạng thái cần chấm sẽ bị câu sau thay thế, dùng history, event hoặc bằng chứng gắn đúng UID và phiên. Nêu rõ lúc cần Verify, thứ cần giữ và thời hạn của evidence. Xem [Istio rollback](facilitator/assets/exams/other/006/scripts/validation/q1_validate_workload.sh) và [Helm history](facilitator/assets/exams/other/002/scripts/common.sh).

Hai validator của ví dụ một câu ở trên đặt trong hai file riêng.

~~~bash
#!/bin/bash
# scripts/validation/q1_s1.sh
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
kubectl -n services get svc api -o json |
  jq -e '.spec.selector == {"app":"api"} and any(.spec.ports[]; .port==5678)'
kubectl -n services get endpointslice -l kubernetes.io/service-name=api -o json |
  jq -e 'any(.items[].endpoints[]?; .conditions.ready==true and .targetRef.kind=="Pod")'
~~~

~~~bash
#!/bin/bash
# scripts/validation/q1_s2.sh
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
body=$(kubectl -n clients exec front -- curl -fsS --max-time 4 http://api.services.svc.cluster.local:5678)
test "$body" = api
~~~

## 5. Kiểm tra nhanh một lab, không đụng cluster

Từ gốc repo, thay `network-001` bằng ID thật. Đoạn này dùng Python 3 và Bash, chỉ đọc file. Nó kiểm tra quy ước lab mới, không tự sửa lab cũ. Nếu có cảnh báo ở lab cũ, xác định khác biệt trước khi đổi ID hoặc điểm.

~~~bash
python3 - network-001 <<'PY'
import hashlib, json, re, subprocess, sys
from pathlib import Path

def read(path):
    return json.loads(path.read_text(encoding="utf-8"))

base = Path("facilitator")
labs = read(base / "assets/exams/labs.json")["labs"]
lab, = [x for x in labs if x["id"] == sys.argv[1]]
assert sum(x["assetPath"] == lab["assetPath"] for x in labs) == 1
folder = base / lab["assetPath"]
cfg = read(folder / "config.json")
assert cfg["lab"] == lab["id"] and cfg["workerNodes"] >= 1
assert all(cfg["learningFlow"][k] for k in ("title", "problem", "flow", "takeaway"))
assert base / cfg["answers"] == folder / "answers.md"
assert (folder / "answers.md").is_file(), "Thiếu answers.md"
warnings = []
if not (folder / "prerequisites.md").is_file():
    warnings.append("Thiếu prerequisites.md")
scripts = folder / "scripts"
setup = list((scripts / "setup").glob("q*_setup.sh"))
assert setup, "Không có setup khớp glob"
qs = read(folder / cfg["questions"])["questions"]
assert qs and [q["id"] for q in qs] == list(map(str, range(1, len(qs)+1)))
total = checks = 0
for q in qs:
    assert all(q[k] for k in ("question", "namespace", "machineHostname", "concepts")), q["id"]
    assert all(q["afterVerify"][k] for k in ("path", "explanation")), q["id"]
    items = q["verification"]
    assert items and len({v["id"] for v in items}) == len(items)
    for v in items:
        name = v["verificationScriptFile"]
        assert re.fullmatch(r"[A-Za-z0-9_-]+[.]sh", name), name
        f = scripts / "validation" / name
        assert f.is_file() and f.read_bytes().startswith(b"#!"), f
        assert v["description"] and v["expectedOutput"] == "0", name
        assert type(v["weightage"]) is int and v["weightage"] > 0, name
        total += v["weightage"]
        checks += 1
if total != cfg["totalMarks"]:
    warnings.append(f"Tổng weightage {total} khác totalMarks {cfg['totalMarks']}")
shared = folder.parent / "shared"
files = sorted(f for d in (scripts, shared) for f in d.rglob("*") if f.is_file())
digest = hashlib.sha256()
for f in files:
    if f.suffix == ".sh":
        subprocess.run(["bash", "-n", str(f)], check=True)
    digest.update(str(f).encode() + b"\0" + hashlib.sha256(f.read_bytes()).digest())
print(lab["id"], len(qs), "câu", checks, "tiêu chí", total, "điểm")
print("SHA256 scripts + shared", digest.hexdigest())
for warning in warnings:
    print("CẦN ĐỐI CHIẾU", lab["id"], warning)
if warnings:
    sys.exit(2)
PY
~~~

Mã thoát 0 là đạt kiểm tra tĩnh. Mã 2 báo thiếu tài liệu hoặc chênh lệch điểm cần đối chiếu. Lỗi khác xem traceback. Khi rà soát ban đầu, Docker 01 và Helm 01 chưa có prerequisites.md, Docker 01 có tổng trọng số 122 và Istio 01–04 dùng tổng trọng số nhỏ hơn 100. Bộ chấm cuối tính phần trăm từ tổng weightage thực tế. Không tự đổi thang điểm các lab cũ chỉ để xóa cảnh báo.

Chạy thêm `git diff --check` và `git status --short -uall`. Với file mới, dùng `git check-ignore -v ĐƯỜNG_DẪN` khi file không xuất hiện. Kiểm tra nội dung gói trong container triển khai, vì bash -n không phát hiện thiếu file, sai jq, sai API hoặc image không kéo được. Với Docker Q9/Q11 và Istio 04, có thêm `bash facilitator/tests/other-validators.sh` dùng dữ liệu mô phỏng.

## 6. Kiểm thử thực tế và đưa lên CK-X

Chỉ làm các bước thay đổi trạng thái trong môi trường thử riêng hoặc phiên được phép dùng để thử. Dùng đúng phiên bản Helm/kubectl của jumphost. Kiểm tra lần lượt:

1. **Trước sửa** — Chạy setup sạch. Ghi lại tài nguyên Ready, lỗi chủ ý, thời gian và logs. Đọc đề như học viên, thử các lệnh tự kiểm tra. Xác nhận các tiêu chí sửa lỗi chưa đạt vì đúng lý do dự kiến.
2. **Ca sai** — Thay một điều kiện, ví dụ selector sai, client sai namespace hoặc body HTTP sai. Chạy validator tương ứng và xác nhận mã thoát khác 0. Đảm bảo lỗi không đến từ kubeconfig, DNS chung hoặc image pull.
3. **Ca đúng** — Làm đúng từng bước trong answers.md. Chạy từng script rồi Verify từng câu. Kiểm tra điểm một phần, trạng thái đạt, afterVerify, tick danh sách và kết quả sau F5. Không gọi API Verify trên phiên học viên chỉ để thử vì nó ghi Redis.
4. **Cuối lab** — Giữ trạng thái sau câu cuối và chạy lại toàn bộ validator của **lab đó**. Kiểm tra các câu dùng chung port, release, dữ liệu, ConfigMap, selector hoặc bằng chứng rollback. Thử lại các bước được phép lặp. Dọn đúng tài nguyên thử nghiệm.
5. **Đóng gói** — Với cài đặt mới hoặc môi trường thử, chạy `docker compose up -d --build facilitator` khi các phụ thuộc đã sẵn sàng. Build lại webapp nếu thay mã UI. Xem `docker compose logs --tail 100 facilitator jumphost`. Không recreate stack đang giữ phiên học. Copy vào container chỉ có hiệu lực tạm thời. Cập nhật tar trong facilitator cũng không thay script đã giải nén trong jumphost của phiên cũ.
6. **Xác nhận bản đang phục vụ** — Dùng lệnh GET dưới đây, thay ID và đường dẫn theo lab. Endpoint `assements` viết đúng như mã hiện tại. Với phiên sẵn có, chỉ dùng exam ID đúng lab, lấy từ URL. Phân biệt ID danh mục với UUID phiên.

~~~bash
base=http://localhost:30080/facilitator/api/v1
curl -fsS "$base/assements/" | jq -e '.[] | select(.id=="network-001")'
docker compose exec -T facilitator tar -tzf assets/exams/other/020/assets.tar.gz
# Khi đã có phiên thử của lab, đặt EXAM_ID trước khi chạy dòng sau
curl -fsS "$base/exams/${EXAM_ID:?Cần UUID phiên}/questions" |
  jq -e '.questions[] | {id, namespace, concepts, afterVerify, verificationResult}'
~~~

## 7. Dùng lại kết quả kiểm tra

Lưu biên bản ngắn ở cuối `prerequisites.md` của lab đã thử hoặc trong báo cáo bàn giao nếu người dùng chỉ yêu cầu kiểm tra. Ghi mã commit đã thử, kèm thay đổi chưa commit nếu có. Dùng SHA256 ở mục 5 để nhận ra thay đổi của script và tài nguyên dùng chung. Mã này **không bao gồm** đề, config, đáp án, image, UI hay phiên bản cluster.

| Thay đổi kể từ lần có bằng chứng | Phạm vi cần kiểm tra lại |
|---|---|
| Chỉ sửa chính tả, câu hỏi phỏng vấn, afterVerify | So diff, chạy mục 5, kiểm tra hiển thị câu đã sửa. Có thể dùng lại kết quả cluster nếu yêu cầu và môi trường giữ nguyên. |
| Đổi ý nghĩa yêu cầu, tên file, lệnh hoặc đáp án | Chạy lại câu liên quan và các câu phụ thuộc. Đối chiếu cả setup, lời giải và validator. |
| Sửa validator hoặc điểm | Thử ca đúng, ca sai, điểm một phần và chấm cuối lab. Tick cũ có thể phản ánh logic cũ. |
| Sửa setup, starter, image, CRD, workerNodes | Khởi tạo mới trong môi trường thử và chạy trọn lab bị ảnh hưởng. |
| Sửa shared, đóng gói, UI hoặc backend dùng chung | Tìm các lab dùng thành phần đó. Kiểm tra từng nhánh hành vi bị tác động, gồm cả lab cũ nếu đổi cấu trúc dữ liệu. |
| Chưa có bằng chứng hoặc không xác định được môi trường | Đánh dấu CHƯA KIỂM TRA ở phần thiếu. Chỉ công bố kết quả có thể chứng minh. |

Mẫu biên bản, không điền sẵn PASS:

~~~text
Ngày / lab ID / commit hoặc diff / SHA256 scripts + shared
Môi trường và phiên bản / số node / image hoặc chart / thời gian setup
Tĩnh và đóng gói — lệnh, kết quả, file trong tar
Qn — trạng thái ban đầu / ca sai và mã thoát / ca đúng và điểm / bằng chứng
Cuối lab — kết quả chấm lại sau câu cuối / UI sau F5 / tài nguyên đã dọn
Dùng lại từ lần trước — mốc và lý do còn hiệu lực
CHƯA KIỂM TRA — phần thiếu, nguyên nhân, cách kiểm chứng tiếp
~~~

Không ghi token, nội dung Secret, kubeconfig hoặc log nhạy cảm vào biên bản. Khi bàn giao, nói rõ đã sửa source, đã cập nhật container nào, có cần tạo phiên mới để nhận setup hay không và những phần còn chưa chạy.
