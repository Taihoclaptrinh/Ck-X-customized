# Istio Service Mesh: Sidecars and Traffic Policies

## 1. Enable sidecar injection

```bash
kubectl label namespace sidecar-lab istio-injection=enabled
kubectl rollout restart deployment/catalog -n sidecar-lab
kubectl rollout status deployment/catalog -n sidecar-lab
kubectl get pods -n sidecar-lab
```

The injection webhook adds `istio-proxy` when a Pod is created. Labeling a namespace does not change existing Pods, so restart the Deployment to replace its Pod.

## 2. Define weighted routing

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: reviews
  namespace: routing-lab
spec:
  host: reviews
  subsets:
  - name: v1
    labels:
      version: v1
  - name: v2
    labels:
      version: v2
---
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: reviews
  namespace: routing-lab
spec:
  hosts: [reviews]
  http:
  - route:
    - destination:
        host: reviews
        subset: v1
      weight: 80
    - destination:
        host: reviews
        subset: v2
      weight: 20
```

Apply the `DestinationRule` before the `VirtualService` so the subsets exist when the route is programmed.

## 3. Require mTLS and restrict callers

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: security-lab
spec:
  mtls:
    mode: STRICT
---
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: api-access
  namespace: security-lab
spec:
  selector:
    matchLabels:
      app: api
  action: ALLOW
  rules:
  - from:
    - source:
        principals:
        - cluster.local/ns/security-lab/sa/client
    to:
    - operation:
        methods: [GET]
```

```bash
kubectl apply -f security.yaml
```

The principal comes from the caller's workload identity. Since an `ALLOW` policy exists, requests that do not match it are denied.

## 4. Fix the ingress route

```bash
kubectl -n gateway-lab patch virtualservice shop --type=merge \
  -p '{"spec":{"http":[{"route":[{"destination":{"host":"shop","port":{"number":80}}}]}]}}'
istioctl analyze -n gateway-lab
istioctl proxy-config route deploy/istio-ingressgateway -n istio-system
```

The Gateway selects the ingress gateway Pods. The VirtualService attaches to that Gateway and names a real Kubernetes Service as its destination.

## 5. Add HTTPS termination

```bash
kubectl -n gateway-lab patch gateway edge --type=merge -p '{"spec":{"servers":[{"port":{"number":80,"name":"http","protocol":"HTTP"},"hosts":["shop.example.test"]},{"port":{"number":443,"name":"https","protocol":"HTTPS"},"hosts":["shop.example.test"],"tls":{"mode":"SIMPLE","credentialName":"shop-cert"}}]}}'
```

Istio reads the TLS Secret from the ingress gateway's namespace (`istio-system`); `SIMPLE` terminates TLS at the gateway.
