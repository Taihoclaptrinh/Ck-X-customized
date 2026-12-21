# Istio-002: Traffic Management and Egress

Review Istio `VirtualService`, `DestinationRule`, `Sidecar`, `ServiceEntry`, and `Gateway` resources. Know how Pod labels select subsets and how to inspect a request with Envoy access logs.

Environment preparation installs Istio 1.32.0 with an egress gateway and downloads the required images. It needs network access. To use `istioctl`:

```bash
export PATH="/tmp/istio-1.32.0/bin:$PATH"
```
