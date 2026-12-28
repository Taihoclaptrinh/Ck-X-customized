# cert-manager · Từ Certificate đến chứng chỉ trình duyệt nhận được

[← Nhật ký học](../README.md) · [Ôn TLS và SNI](../network/network-007.md) · [Tiếp theo · Keycloak](../gitops/argo-cd-keycloak.md)

**28/12/2026 · Muốn học thêm** — Trong Network 07 mình thấy Nginx có thể trả nhầm cert. Bây giờ mình muốn biết ai cấp lại chứng chỉ và làm sao biết server đã nạp đúng bản mới. Chưa ghi nhận thao tác hay điểm ở bài này.

## 1. Theo dấu một tên miền

Giả sử trình duyệt kết nối HTTPS tới `argocd.shop.test` và TLS kết thúc ngay tại `argocd-server`. cert-manager hoạt động khi cấp hoặc gia hạn cert. Request đăng nhập hằng ngày đi tới server.

~~~text
Git → Argo CD đồng bộ Certificate trong namespace argocd
    → cert-manager tạo CertificateRequest → Issuer xử lý yêu cầu ký
    → cert-manager ghi Secret argocd-server-tls → argocd-server nạp cặp cert và key

Trình duyệt → ClientHello với SNI argocd.shop.test → server trả chứng chỉ
            → kiểm tra chuỗi tin cậy, thời hạn và tên → HTTP khi hợp lệ
~~~

- `Certificate.spec.dnsNames` ghi tên cần có trên cert. `secretName` đặt tên Secret đầu ra trong cùng namespace với Certificate.
- `issuerRef` chọn bên cấp. `Issuer` có phạm vi namespace, `ClusterIssuer` có phạm vi cluster. Tham chiếu sai tên có thể khiến yêu cầu cấp bị kẹt dù một Issuer khác đã Ready.
- `argocd-server` tự nạp lại Secret `argocd-server-tls` khi nó thay đổi. Nếu Ingress kết thúc TLS, cần kiểm tra Secret mà Ingress sử dụng cho host đó. Xem [cách Argo CD chọn cert](https://argo-cd.readthedocs.io/en/stable/operator-manual/tls/) và [cách cert-manager quản lý Certificate](https://cert-manager.io/docs/usage/certificate/).

## 2. Thực hành ở CK-X

**[GitOps 02 · Q2](../../../facilitator/assets/exams/other/033/assessment.json)** cho mình tập rà soát `issuerRef`, `dnsNames` và `secretName` trong Git trước khi triển khai. Để quan sát controller cấp và đổi chứng chỉ thật, dùng lab sau.

Trong **Other → [Operator & CRD • Certificate lifecycle](../../../facilitator/assets/exams/other/011/assessment.json)**, dịch vụ mẫu dùng `api.pki.svc`. Chỉ chạy các lệnh sau khi mở đúng lab.

~~~bash
kubectl -n pki get issuer,certificate,certificaterequest
kubectl -n pki describe certificate api
kubectl -n pki get certificate api -o jsonpath='{.spec.issuerRef.name}{"\n"}'
~~~

Q1 bắt đầu với `issuerRef.name=missing`. So sánh tên đó với Issuer `sandbox` sau khi tạo. Đọc Conditions và Events để biết controller đang chờ gì. Q2 sửa tham chiếu rồi chờ Ready. Q3 thêm tên DNS thứ hai, giữ tên cũ và đối chiếu trước/sau bằng hai lệnh sau.

~~~bash
kubectl -n pki get certificate api -o jsonpath='{.status.revision}{" "}{.status.renewalTime}{"\n"}'
kubectl -n pki get secret api-tls -o jsonpath='{.data.tls\.crt}' |
  base64 -d | openssl x509 -noout -serial -dates -ext subjectAltName
~~~

Tìm revision tăng và cả `api.pki.svc`, `api.pki.svc.cluster.local` trên cert. Chỉ đọc `tls.crt`. Lab này dùng SelfSigned để quan sát việc cấp lại. Máy khách vẫn phải có cơ sở tin cậy phù hợp.

**Tình huống để ôn sau** — Cert trong Secret có đúng SAN, trình duyệt vẫn thấy cert cũ. Nếu chuyển điểm kết thúc TLS lên Ingress, cần xem những gì trước khi yêu cầu cấp lại?
