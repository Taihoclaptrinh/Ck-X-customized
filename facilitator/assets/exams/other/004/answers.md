# Istio Traffic Management and Egress

## 1. Route by request header

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: reviews
  namespace: traffic-lab
spec:
  hosts: [reviews]
  http:
  - name: qa
    match:
    - headers:
        end-user:
          exact: qa
    route:
    - destination:
        host: reviews
        subset: v2
  - name: default
    route:
    - destination:
        host: reviews
        subset: v1
```

The default rule must follow the header match. A request header is visible only at the hop that receives it.

## 2. Set an overall timeout and bounded retries

Add to the `reviews` HTTP route:

```yaml
timeout: 2s
retries:
  attempts: 2
  perTryTimeout: 500ms
  retryOn: 5xx,connect-failure
```

The overall timeout limits the full request. The per-try timeout bounds each attempt; retries should stay low because they add load.

## 3. Limit pending requests and eject unhealthy endpoints

Add to the `reviews` `DestinationRule`:

```yaml
trafficPolicy:
  connectionPool:
    http:
      http1MaxPendingRequests: 10
  outlierDetection:
    consecutive5xxErrors: 3
```

Connection limits shed excess load. Outlier detection temporarily removes endpoints that repeatedly fail.

## 4. Register and route an external service

```yaml
apiVersion: networking.istio.io/v1
kind: Sidecar
metadata:
  name: default
  namespace: egress-lab
spec:
  outboundTrafficPolicy:
    mode: REGISTRY_ONLY
---
apiVersion: networking.istio.io/v1
kind: ServiceEntry
metadata:
  name: partner-catalog
  namespace: egress-lab
spec:
  hosts: [catalog.partner.example]
  ports:
  - number: 8080
    name: http
    protocol: HTTP
  resolution: DNS
  location: MESH_EXTERNAL
---
apiVersion: networking.istio.io/v1
kind: Gateway
metadata:
  name: partner-egress
  namespace: egress-lab
spec:
  selector:
    istio: egressgateway
  servers:
  - port:
      number: 80
      name: http
      protocol: HTTP
    hosts: [catalog.partner.example]
---
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: partner-catalog
  namespace: egress-lab
spec:
  hosts: [catalog.partner.example]
  gateways: [mesh, partner-egress]
  http:
  - match:
    - gateways: [mesh]
      port: 8080
    route:
    - destination:
        host: istio-egressgateway.istio-system.svc.cluster.local
        port:
          number: 80
  - match:
    - gateways: [partner-egress]
      port: 80
    route:
    - destination:
        host: catalog.partner.example
        port:
          number: 8080
```

The two `gateways` matches keep the sidecar-to-gateway hop separate from the gateway-to-partner hop.
