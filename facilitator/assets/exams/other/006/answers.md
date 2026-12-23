# Istio Helm Revisions and Rollback

## 1. Install the canary revision and migrate the workload

```bash
helm install istiod-1-32 /tmp/istio-1.32.0/manifests/charts/istio-control/istio-discovery \
  -n istio-system --set revision=1-32 --wait
kubectl label namespace upgrade-lab istio.io/rev=1-32 --overwrite
kubectl rollout restart deployment/catalog -n upgrade-lab
kubectl rollout status deployment/catalog -n upgrade-lab
kubectl get pods -n upgrade-lab
```

Run Verify for Q1 while the new catalog Pod is Ready on 1-32. This records the namespace UID so Q1 can be graded after the rollback.

Keep the old control plane while workloads are moving. New Pods use the revision selected by the namespace label.

## 2. Roll back the workload

```bash
kubectl label namespace upgrade-lab istio.io/rev=1-31 --overwrite
kubectl rollout restart deployment/catalog -n upgrade-lab
kubectl rollout status deployment/catalog -n upgrade-lab
kubectl get pods -n upgrade-lab
```

The old Helm release stays installed, so rollback only changes the injection revision for newly created Pods. Remove the old control plane only after every workload has migrated and the rollback window has closed.
