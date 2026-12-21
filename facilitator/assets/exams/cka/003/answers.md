# CKA Troubleshooting Practice

This lab has no countdown. Use it to practice diagnosis, make a change, and inspect the result before moving on.

## Question 1: Restore Service routing

Compare the Service selector with the Pod labels, then check the endpoints:

```bash
kubectl get pods -n service-debug --show-labels
kubectl describe service store-svc -n service-debug
kubectl get endpoints store-svc -n service-debug
kubectl patch service store-svc -n service-debug --type merge -p '{"spec":{"selector":{"app":"store"}}}'
kubectl get endpoints store-svc -n service-debug
```

The Service selector must match the labels on the ready Pods.

## Question 2: Fix the image reference

Inspect the Pod status and events to find the invalid image, then update the Deployment:

```bash
kubectl get pods -n workload-debug
kubectl describe pod -n workload-debug -l app=catalog
kubectl set image deployment/catalog catalog=nginx:1.19 -n workload-debug
kubectl rollout status deployment/catalog -n workload-debug
```

## Question 3: Repair the liveness probe

The nginx image serves `/` on port `80`; `/healthz` returns an unsuccessful HTTP response. Update the probe and wait for the rollout:

```bash
kubectl describe pod -n probe-debug -l app=health-check
kubectl edit deployment health-check -n probe-debug
kubectl rollout status deployment/health-check -n probe-debug
```

Set `livenessProbe.httpGet.path` to `/` and its port to `80`.

## Question 4: Schedule the worker Pod

Check why the Pod has no eligible node, then label a node and observe scheduling:

```bash
kubectl describe pod queue-worker -n scheduling-debug
kubectl get nodes
kubectl label node <node-name> practice-node=ready
kubectl get pod queue-worker -n scheduling-debug -w
```

The Pod's `nodeSelector` requires `practice-node=ready`.
