# Istio Security and Gateway API

## 1. Validate JWTs and deny requests without the admin role

Apply a `RequestAuthentication` to the ingress gateway in `istio-system`, with selector `istio: ingressgateway` and issuer `https://auth.example.test`. Then attach a `DENY` `AuthorizationPolicy` to that gateway. Add one rule denying requests to `admin.example.test` when `notRequestPrincipals: ["*"]`, and another denying the same host when `request.auth.claims[role]` has `notValues: ["admin"]`.

`RequestAuthentication` validates a token but does not require one by itself. The policy enforces the requirement. A production setup also needs the issuer's JWKS URI and a real signing key.

## 2. Enable access logging with Telemetry

```yaml
apiVersion: telemetry.istio.io/v1
kind: Telemetry
metadata:
  name: default
  namespace: telemetry-lab
spec:
  accessLogging:
  - providers:
    - name: envoy
```

The Telemetry API scopes observability settings to workloads or namespaces without reinstalling Istio.

## 3. Route with the Kubernetes Gateway API

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: edge
  namespace: gateway-api-lab
spec:
  gatewayClassName: istio
  listeners:
  - name: http
    port: 80
    protocol: HTTP
    allowedRoutes:
      namespaces:
        from: Same
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop
  namespace: gateway-api-lab
spec:
  parentRefs:
  - name: edge
  hostnames: [shop.example.test]
  rules:
  - backendRefs:
    - name: shop
      namespace: backend-lab
      port: 5678
---
apiVersion: gateway.networking.k8s.io/v1
kind: ReferenceGrant
metadata:
  name: allow-shop-route
  namespace: backend-lab
spec:
  from:
  - group: gateway.networking.k8s.io
    kind: HTTPRoute
    namespace: gateway-api-lab
  to:
  - group: ""
    kind: Service
    name: shop
```

The ReferenceGrant lives with the backend and explicitly allows the cross-namespace backend reference. Istio must have the Gateway API CRDs installed before it can reconcile these resources.
