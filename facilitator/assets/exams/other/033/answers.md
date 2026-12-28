# GitOps 02 · Đối chiếu bài làm

Bốn câu dùng chung repo cục bộ. Làm lần lượt ở `ckad9999`. Mỗi đoạn bên dưới bắt đầu từ file mẫu của câu tương ứng. Không chạy trên cấu hình thật. Nếu đã tự sửa, so sánh diff trước khi quyết định giữ hoặc đổi.

## Q1 · Lần từ root tới cấu hình của chính Argo CD

So sánh root.spec.source.path với nơi đặt file con. App con được khai báo trong argocd nhưng ban đầu lại định triển khai sang shop. Chọn đúng thư mục overlay và namespace cài đặt, bật server-side apply. Bản cài đã bootstrap trước đó. Một app cha và một app con vẫn có thể do cùng controller xử lý.

~~~bash
cd /tmp/exam/repo
jq '{root,bootstrap}' ../evidence.json
cat apps/argocd-self.json
sed -i 's|platform/old|platform/argocd|;s/"namespace": "shop"/"namespace": "argocd"/;s/ServerSideApply=false/ServerSideApply=true/' apps/argocd-self.json
kubectl kustomize platform/argocd
git diff -- apps/argocd-self.json
git commit -m 'Point to Argo CD' -- apps/argocd-self.json
git show main:apps/argocd-self.json
~~~

Đích là `https://kubernetes.default.svc` trong namespace `argocd`. Kustomize dựng được cấu hình ngay cả khi dữ liệu nghiệp vụ vẫn sai. Trên cluster thật cần kiểm tra diff và quyền trước khi chuyển quyền quản lý cấu hình.

## Q2 · Tên trên chứng chỉ và Secret đích

Hồ sơ chỉ có Issuer trong argocd. Tên Secret phải khớp nơi argocd-server đọc. DNS SAN là phần hostname của URL.

~~~bash
cd /tmp/exam/repo
jq '{bootstrap,issuer}' ../evidence.json
sed -i 's/ClusterIssuer/Issuer/;s/old-tls/argocd-server-tls/;s/old.shop.test/argocd.shop.test/' platform/argocd/certificate.json
kubectl kustomize platform/argocd
git commit -m 'Fix serving certificate' -- platform/argocd/certificate.json
git show main:platform/argocd/certificate.json
~~~

Khi chạy thật, kiểm tra Certificate Ready, SAN trong chứng chỉ và chứng chỉ máy khách thực sự nhận. Nếu TLS kết thúc tại Ingress, đối chiếu `spec.tls` cho hostname đó và Secret tương ứng.

## Q3 · Kiểm tra realm và callback

Đối chiếu issuer của metadata discovery với realm shop. URL công khai ghép với `/auth/callback` phải khớp một redirect URI của đúng client trong Keycloak.

~~~bash
cd /tmp/exam/repo
jq '{discovery,client}' ../evidence.json
sed -i 's|realms/master|realms/shop|;s/old-ui/argocd/' platform/argocd/oidc.json
kubectl kustomize platform/argocd
git commit -m 'Use shop realm' -- platform/argocd/oidc.json
git show main:platform/argocd/oidc.json
~~~

Kiểm tra `issuer` kết thúc ở `/realms/shop`, `clientID` bằng `argocd`. Giữ tham chiếu `$oidc.keycloak.clientSecret`. URL đăng ký là `https://argocd.shop.test/auth/callback`.

## Q4 · Thu hẹp quyền của nhóm

Claim chứa tên đầy đủ có dấu gạch chéo. Chỉ cấp hành động get trong project shop.

~~~bash
cd /tmp/exam/repo
jq .claims ../evidence.json
cat > platform/argocd/policy.csv <<'CSV'
p, role:shop-reader, applications, get, shop/*, allow
g, /shop-viewers, role:shop-reader
CSV
kubectl kustomize platform/argocd
git commit -m 'Limit shop viewers' -- platform/argocd/policy.csv
git show main:platform/argocd/policy.csv
git status --short
~~~

Trong giả định của đề, nhóm này được xem app thuộc shop, không có quyền Sync. Khi vận hành thật, đối chiếu claim, mọi vai trò và quyền mặc định. Nếu người dùng thực hiện được Sync nhưng controller báo Forbidden, kiểm tra quyền Kubernetes và ràng buộc AppProject tại đích.

## Hoàn tác

Chạy `git status --short` và `git log --oneline` trong repo lab. Khi đã lưu các thay đổi khác, dùng `git revert --no-edit SHA` với SHA cụ thể của commit cần hoàn tác. Xem `git show main:đường-dẫn-file` trước khi làm lại. Hoàn tác câu đã đạt sẽ ảnh hưởng kết quả chấm cuối. Không có remote cần đồng bộ.
