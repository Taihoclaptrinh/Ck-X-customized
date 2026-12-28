# Keycloak và Argo CD · Từ đăng nhập đến quyền Sync

[← Nhật ký học](../README.md) · [Argo CD tự quản lý](argo-cd-tu-quan-ly.md) · [Chứng chỉ HTTPS](../kubernetes/cert-manager.md)

**28/12/2026 · Muốn học thêm** — Mình muốn ghép Keycloak với Argo CD. Đây là ví dụ để học, chưa có kết quả đăng nhập thực tế. [GitOps 01](../../../facilitator/assets/exams/other/009/assessment.json) và [Helm 05](../../../facilitator/assets/exams/helm/005/assessment.json) dùng [Argo CD Core](https://argo-cd.readthedocs.io/en/stable/operator-manual/core/). Luồng web dưới đây giả sử có `argocd-server` chạy thường trực.

## 1. Bấm đăng nhập thì ai gọi ai?

Giả sử dùng OIDC trực tiếp với Keycloak, client có xác thực, realm `shop`, tên client `argocd`. Realm là nơi Keycloak quản lý người dùng, nhóm và client cho ví dụ này.

1. Trình duyệt kết nối HTTPS với `argocd.shop.test`. Khi chọn Keycloak, trình duyệt được chuyển đến trang đăng nhập của realm `shop`.
2. Keycloak xác thực người dùng, rồi chuyển trình duyệt về `https://argocd.shop.test/auth/callback` với authorization code.
3. Argo CD đổi code lấy token tại Keycloak và kiểm tra ID token. Claim `groups` có thể mang tên nhóm người dùng nếu đã cấu hình mapper phù hợp.
4. Argo CD tra chính sách RBAC cho từng thao tác. Ví dụ nhóm `shop-viewers` chỉ được xem ứng dụng trong project `shop`. Đăng nhập thành công vẫn có thể bị từ chối Sync.

## 2. Đọc cấu hình như khi trực sự cố

Trong **[GitOps 02 · Q3 và Q4](../../../facilitator/assets/exams/other/033/assessment.json)**, chạy `jq '{discovery,client,claims}' /tmp/exam/evidence.json` để xem dữ liệu mẫu. So sánh với `kubectl kustomize /tmp/exam/repo/platform/argocd`. Chú ý dấu gạch chéo trong tên nhóm. Bài chấm cấu hình trong Git, chưa có giao dịch đăng nhập trực tiếp.

| Dấu hiệu | Kiểm tra trước |
|---|---|
| Trình duyệt báo lỗi chứng chỉ ngay khi mở Argo | Cert của endpoint kết thúc TLS, tên DNS, thời hạn, CA tin cậy. |
| Keycloak báo `invalid_redirect_uri` | So sánh `url` trong `argocd-cm` và callback đã đăng ký cho client. So khớp cả scheme, hostname, port và path. |
| Argo không lấy được thông tin nhà cung cấp OIDC | Kiểm tra khả năng kết nối từ Argo, CA và `issuer` của realm ở discovery. |
| Đăng nhập được nhưng mất quyền | Kiểm tra claim `groups`, tên nhóm có dấu `/` hay không, `scopes`, `policy.default` và `policy.csv` trong `argocd-rbac-cm`. |
| Được bấm Sync nhưng deploy lỗi | Xem điều kiện Application, giới hạn của AppProject và quyền Kubernetes của controller tại đích. |

Ví dụ quy tắc sau cấp quyền đọc Application thuộc project `shop`. Phải tính thêm các quyền mặc định và các vai trò khác của người dùng trước khi kết luận họ có thể làm gì.

~~~csv
p, role:shop-reader, applications, get, shop/*, allow
g, shop-viewers, role:shop-reader
~~~

Khi có môi trường riêng, dùng URL thật của realm để hỏi metadata công khai. Tên `sso.shop.test` ở đây là ví dụ. So `issuer` trả về với `oidc.config.issuer` và kiểm tra trình duyệt tới được `authorization_endpoint`, Argo tới được `token_endpoint`.

~~~bash
curl -fsS https://sso.shop.test/realms/shop/.well-known/openid-configuration |
  jq '{issuer,authorization_endpoint,token_endpoint}'
~~~

Đọc [cấu hình Keycloak cho Argo CD](https://argo-cd.readthedocs.io/en/stable/operator-manual/user-management/keycloak/), [OIDC discovery](https://www.keycloak.org/securing-apps/oidc-layers) và [Argo CD RBAC](https://argo-cd.readthedocs.io/en/stable/operator-manual/rbac/). Giữ client secret trong Secret, chỉ đưa tham chiếu vào cấu hình. Không lưu code, token, cookie hay mật khẩu vào nhật ký.

**Tình huống để ôn sau** — Một bạn đăng nhập được, thấy checkout nhưng không thể Sync. Đồng nghiệp cùng project lại Sync được. Muốn phân biệt sai group mapping và chính sách thiếu quyền, mình sẽ thu thập hai bằng chứng nào?
