# GitOps 02 · Kiểm tra cấu hình Argo CD trước khi triển khai

Một lần đổi tên miền khiến bản cấu hình sắp phát hành trỏ sai đích, sai chứng chỉ và sai realm. Nhóm chỉ xem còn được cấp dư quyền. Mục tiêu là sửa bản khai trong Git trước khi cho phép đồng bộ.

| Câu | Có sẵn sau setup | Học viên thay đổi | Bằng chứng đạt | Ca sai cần loại | Sau câu tiếp theo |
|---|---|---|---|---|---|
| Q1 | App cha trong hồ sơ, app con sai path và namespace | Sửa source, đích và syncOptions | Application trên main khớp repo, đích và bản cài | Chỉ đổi metadata.namespace hoặc chưa commit | Giữ Application |
| Q2 | Issuer Ready, Certificate dùng tên cũ | Sửa issuerRef, DNS và Secret | Certificate trên main khớp cả ba | Đúng SAN nhưng Secret sai | Giữ Certificate |
| Q3 | Client và discovery mẫu, cấu hình lệch realm | Sửa issuer và clientID | Đúng realm, client và tham chiếu Secret | Dùng URL discovery làm issuer | Giữ OIDC |
| Q4 | Claim có dấu /, quyền sync quá rộng | Sửa hai dòng policy | Chỉ nhóm thực tế đọc được các app trong shop qua hai dòng này | Cấp thêm sync, mọi project hoặc sai nhóm | Chấm lại Q1–Q4 |

Chạy ở `ckad9999`. CK-X khởi tạo một server và một worker k3d theo quy trình chung. Bài không cài workload, CRD hay image bổ sung. Git và Kustomize chạy cục bộ. Sau khi có jumphost, phần bài tập không cần Internet, đăng nhập, kubeconfig hoạt động hay thông tin bí mật.

`/tmp/exam/evidence.json` là dữ liệu mô phỏng, trong đó có trích đoạn Application cha, namespace đích, Issuer và cấu hình Keycloak. Repo mẫu chỉ chứa phần cấu hình mà Argo CD tự quản lý. Cài đặt ban đầu, Project, quyền controller, Secret OIDC và bản cài các dịch vụ nằm ngoài phạm vi. Kustomize tạo hai ConfigMap tên cố định cùng một Certificate. Không apply chúng.

Verify đọc file tương ứng trong commit trên nhánh main của repo cục bộ, đối chiếu với đề và phần cố định của bài. Không có remote hoặc publish. Không chấm việc đăng nhập, cấp cert hay sync thực. Mỗi câu 25 điểm. Làm tuần tự và giữ kết quả. Lỗi cấu hình có chủ ý vẫn phải render được. Nếu thiếu repo hoặc render ban đầu lỗi, xem log setup trước khi sửa.

Đọc thêm [App of Apps](https://argo-cd.readthedocs.io/en/stable/operator-manual/cluster-bootstrapping/), [quản lý Argo CD bằng Argo CD](https://argo-cd.readthedocs.io/en/stable/operator-manual/declarative-setup/#manage-argo-cd-using-argo-cd), [Certificate](https://cert-manager.io/docs/usage/certificate/), [TLS của Argo CD](https://argo-cd.readthedocs.io/en/stable/operator-manual/tls/), [Keycloak](https://argo-cd.readthedocs.io/en/stable/operator-manual/user-management/keycloak/) và [RBAC](https://argo-cd.readthedocs.io/en/stable/operator-manual/rbac/).

## Kiểm tra ngày 28/12/2026 · gitops-002

- Nền `41c85dc` và thay đổi cục bộ thêm lab 033, danh mục, liên kết tài liệu. SHA256 scripts theo AGENTS.md là `abd1ccb9ae0a6d00be5c3d6ce8a158fa88f785842ca2d3b3a0ecf39f66458c8c`. Kiểm tra tĩnh đạt 4 câu, 4 tiêu chí, 100 điểm.
- Đã thử cả gói từ source và `assets.tar.gz` lấy lại từ facilitator trong container jumphost riêng `8c31d7c15141` với mạng tắt, không dùng cluster. Git 2.34.1, jq 1.6, kubectl 1.37.1, Kustomize 5.8.1. Riêng setup bài mất 0,15–0,17 giây. Chưa đo thời gian chuẩn bị cluster chung hoặc RAM đỉnh.
- Ban đầu cả bốn script trả 1. Chạy từng đoạn đáp án, chấm lại cả bốn script sau mỗi bước, tổng theo trọng số lần lượt 25, 50, 75 và 100. Chạy setup lần nữa vẫn giữ bài.
- Q1 từ chối sai namespace và tắt server-side apply. Q2 từ chối sai Secret và sai loại Issuer. Q3 từ chối URL discovery thay cho issuer và tham chiếu Secret sai. Q4 từ chối thiếu dấu /, cấp mọi project, thêm sync và sửa đúng nhưng chưa commit. Các ca sai trả 1, hoàn tác về đúng trả 0. Chấm lại cuối đạt 4/4. Container thử tự dọn.
- Đã kiểm tra danh mục GET và chọn Other → GitOps 02 trên Chromium bằng cách giả lập phản hồi không có phiên cho riêng trình duyệt thử. Hàm hiển thị của webapp dựng đúng bốn câu, trọng số và liên kết. Đối chiếu liên kết của 338 câu cũ không đổi.
- **Chưa kiểm tra** khởi tạo phiên mới qua UI, nút Verify, điểm lưu và F5 vì giữ phiên Network 07. Bài thực hành chỉ đánh giá Git, không đo đồng bộ, cấp chứng chỉ hay đăng nhập thật.
