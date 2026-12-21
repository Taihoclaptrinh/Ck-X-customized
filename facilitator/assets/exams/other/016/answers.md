# Envoy • Diagnose 503 and 404

Proxy đang chạy nhưng khách nhận 503, còn đường dẫn nội bộ lại bị mở ngoài ý muốn.

Làm tuần tự. Sửa /tmp/exam/envoy.yaml rồi cập nhật ConfigMap edge với key envoy.yaml và rollout restart deploy/edge. Dùng kubectl -n proxy exec probe -- curl -i -H "Host: catalog.test" http://edge:8080/items. Đợi rollout xong trước khi Verify.

## 1. Tìm upstream lỗi

So sánh curl trực tiếp catalog:5678 với gọi qua edge. Sửa cluster catalog để dùng STRICT_DNS và đúng cổng Service. GET /items với Host catalog.test phải trả catalog.

~~~bash
cat >/tmp/exam/envoy.yaml <<'EOF'
static_resources:
  listeners:
  - name: edge
    address:
      socket_address: {address: 0.0.0.0, port_value: 8080}
    filter_chains:
    - filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          stat_prefix: edge
          route_config:
            name: shop
            virtual_hosts:
            - name: catalog
              domains: ["*"]
              routes:
              - match: {prefix: /}
                route: {cluster: catalog, timeout: 2s}
          http_filters:
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
  clusters:
  - name: catalog
    type: STRICT_DNS
    connect_timeout: 1s
    load_assignment:
      cluster_name: catalog
      endpoints:
      - lb_endpoints:
        - endpoint:
            address:
              socket_address: {address: catalog, port_value: 5678}
EOF
kubectl -n proxy create configmap edge --from-file=/tmp/exam/envoy.yaml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n proxy rollout restart deploy/edge
kubectl -n proxy rollout status deploy/edge
~~~

Cấu hình dùng DNS và đúng cổng • HTTP đi qua proxy

## 2. Thu hẹp route

Chỉ chấp nhận Host catalog.test và path chính xác /items. Các host khác, /items/private và /admin phải nhận 404.

~~~bash
cat >/tmp/exam/envoy.yaml <<'EOF'
static_resources:
  listeners:
  - name: edge
    address:
      socket_address: {address: 0.0.0.0, port_value: 8080}
    filter_chains:
    - filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          stat_prefix: edge
          route_config:
            name: shop
            virtual_hosts:
            - name: catalog
              domains: [catalog.test]
              routes:
              - match: {path: /items}
                route: {cluster: catalog, timeout: 2s}
          http_filters:
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
  clusters:
  - name: catalog
    type: STRICT_DNS
    connect_timeout: 1s
    load_assignment:
      cluster_name: catalog
      endpoints:
      - lb_endpoints:
        - endpoint:
            address:
              socket_address: {address: catalog, port_value: 5678}
EOF
kubectl -n proxy create configmap edge --from-file=/tmp/exam/envoy.yaml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n proxy rollout restart deploy/edge
kubectl -n proxy rollout status deploy/edge
~~~

Đúng host mới được vào • Không lộ đường dẫn con

## 3. Giới hạn retry

Giữ route trên, đặt timeout 2s và retry đúng một lần khi connect-failure. Thêm response header x-edge có giá trị catalog-proxy trên route để nhận biết request đi qua proxy.

~~~bash
cat >/tmp/exam/envoy.yaml <<'EOF'
static_resources:
  listeners:
  - name: edge
    address:
      socket_address: {address: 0.0.0.0, port_value: 8080}
    filter_chains:
    - filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          stat_prefix: edge
          route_config:
            name: shop
            virtual_hosts:
            - name: catalog
              domains: [catalog.test]
              routes:
              - match: {path: /items}
                route:
                  cluster: catalog
                  timeout: 2s
                  retry_policy: {retry_on: connect-failure, num_retries: 1}
                response_headers_to_add:
                - header: {key: x-edge, value: catalog-proxy}
          http_filters:
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
  clusters:
  - name: catalog
    type: STRICT_DNS
    connect_timeout: 1s
    load_assignment:
      cluster_name: catalog
      endpoints:
      - lb_endpoints:
        - endpoint:
            address:
              socket_address: {address: catalog, port_value: 5678}
EOF
kubectl -n proxy create configmap edge --from-file=/tmp/exam/envoy.yaml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n proxy rollout restart deploy/edge
kubectl -n proxy rollout status deploy/edge
~~~

Timeout và retry giới hạn • Header có trên phản hồi thành công
