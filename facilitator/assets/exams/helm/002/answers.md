# Helm 02 • Chart contract • lint, render, promote

Một override sai kiểu đã lọt vào bản production. Chặn lỗi ở bước render rồi triển khai cùng chart cho hai môi trường.

Chạy trong `/tmp/exam` theo thứ tự.

## Q1. Đặt hợp đồng cho values

Xem chart web và values.yaml. Thêm web/values.schema.json theo JSON Schema draft-07. Bắt buộc replicas nguyên 1–4, stage chỉ dev hoặc prod. Chạy `helm lint web --strict` và thử render với giá trị ngoài miền.

```bash
echo '{"$schema":"http://json-schema.org/draft-07/schema#","type":"object","required":["replicas","stage"],"properties":{"replicas":{"type":"integer","minimum":1,"maximum":4},"stage":{"type":"string","enum":["dev","prod"]}}}' > web/values.schema.json
helm lint web --strict
```

Kiểm tra lại — Mặc định và hai biên hợp lệ, từ chối sai kiểu, thiếu giá trị và ngoài miền.

## Q2. Phát hiện giá trị bị hardcode bằng render

Sửa web/templates/web.yaml để spec.replicas và env STAGE lấy từ .Values.replicas và .Values.stage. Tạo prod.yaml bên ngoài chart đặt replicas 3 và stage prod. So sánh `helm template blue web` với `helm template green web -f prod.yaml`. Không đổi mặc định.

```bash
sed -i 's/replicas: 1/replicas: {{ .Values.replicas }}/;s/value: "dev"/value: {{ .Values.stage | quote }}/' web/templates/web.yaml
printf 'replicas: 3\nstage: prod\n' > prod.yaml
helm template green web -f prod.yaml
```

Kiểm tra lại — Render mặc định dev/1, prod/3 và override CLI prod/2.

## Q3. Promote phiên bản đã đóng gói

Đổi version chart thành 1.1.0, giữ appVersion. Lint rồi package ngay tại /tmp/exam. Dùng gói web-1.1.0.tgz để upgrade --install release blue mặc định và green với prod.yaml, trong shop. Dùng --atomic --wait, xem helm get values và rollout.

```bash
sed -i 's/^version:.*/version: 1.1.0/' web/Chart.yaml
helm lint web --strict -f prod.yaml
helm package web
helm upgrade --install blue web-1.1.0.tgz -n shop --atomic --wait
helm upgrade --install green web-1.1.0.tgz -n shop -f prod.yaml --atomic --wait
helm get values green -n shop
```

Kiểm tra lại — Gói hợp lệ, hai release deployed đúng phiên bản, Pod sẵn sàng với cấu hình riêng.
