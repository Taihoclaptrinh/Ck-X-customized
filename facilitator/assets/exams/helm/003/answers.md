# Helm 03 • Dependencies • lock, rebuild, package

Pipeline CI phải tái tạo được cùng chart mà không tải dependency từ Internet. Tách cấu hình dùng chung khỏi chart ứng dụng.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Khai báo dependency có alias và điều kiện

Đọc policy/Chart.yaml và template đi kèm. Trong web/Chart.yaml thêm dependency policy phiên bản 0.2.0, repository file://../policy, alias guard, condition guard.enabled. Chạy `helm dependency update web` để tạo lock và tải chart.

```bash
cat >> web/Chart.yaml <<'CHART'
dependencies:
  - name: policy
    version: 0.2.0
    repository: file://../policy
    alias: guard
    condition: guard.enabled
CHART
helm dependency update web
```

Kiểm tra lại — Lock ghi đúng nguồn và phiên bản, dependency đã đóng gói.

## Q2. Kiểm soát subchart qua parent values

Trong web/values.yaml đặt guard.enabled false, global.team platform. Tạo prod.yaml ngoài chart với guard.enabled true và guard.minAvailable 1. Xem helm template với và không có -f prod.yaml. Parent phải truyền được team khác qua --set global.team=sre.

```bash
printf '\nguard:\n  enabled: false\nglobal:\n  team: platform\n' >> web/values.yaml
printf 'guard:\n  enabled: true\n  minAvailable: 1\n' > prod.yaml
helm template demo web -f prod.yaml
```

Kiểm tra lại — Không tạo PDB mặc định. Prod có PDB đúng team, nhận override và có thể tắt.

## Q3. Rebuild từ lock và kiểm tra ngân sách gián đoạn

Lưu checksum bằng `sha256sum web/Chart.lock > lock.sha256`. Di chuyển gói dependency ra ngoài web/charts rồi chạy helm dependency build web. Xác nhận lock giữ nguyên, package web ở /tmp/exam. Cài gói web-1.0.0.tgz thành release orders trong shop với prod.yaml và --set replicas=2. Đợi 2 Pod Ready và xem PDB.

```bash
sha256sum web/Chart.lock > lock.sha256
mv web/charts/policy-0.2.0.tgz .
helm dependency build web
sha256sum -c lock.sha256
helm package web
helm upgrade --install orders web-1.0.0.tgz -f prod.yaml --set replicas=2 -n shop --atomic --wait
kubectl -n shop get pdb
```

Kiểm tra lại — Checksum khớp, gói có subchart và release orders cho gián đoạn 1 Pod.
