# CKA-006: Node Maintenance and DNS

## 1. Drain and restore a worker

```bash
NODE=$(kubectl get nodes -l maintenance-target=true -o jsonpath='{.items[0].metadata.name}')
kubectl cordon "$NODE"
kubectl drain "$NODE" --ignore-daemonsets --force
kubectl get deployment web -n maintenance-lab
kubectl uncordon "$NODE"
```

## 2. Set the current context namespace

```bash
kubectl config set-context --current --namespace=context-lab
kubectl config view --minify
kubectl get pods
```

## 3. Restore Pod DNS

The Deployment overrides cluster DNS with a nonresponsive nameserver. Edit the Pod template and remove its custom `dnsConfig`:

```bash
kubectl edit deployment dns-client -n dns-debug
```

Set `dnsPolicy: ClusterFirst` and remove `dnsConfig`. Wait for the rollout and test name resolution:

```bash
kubectl rollout status deployment/dns-client -n dns-debug
kubectl exec deployment/dns-client -n dns-debug -- nslookup api-svc.dns-debug.svc.cluster.local
```
