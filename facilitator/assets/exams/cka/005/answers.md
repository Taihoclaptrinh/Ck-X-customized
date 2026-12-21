# CKA-005: Scheduling, RBAC and Networking

## 1. Required node affinity

Use a Deployment Pod template with required node affinity:

```yaml
affinity:
  nodeAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      nodeSelectorTerms:
      - matchExpressions:
        - key: practice-zone
          operator: In
          values: [blue]
```

## 2. Tolerate the node taint

The Pod needs both a node selector and a toleration:

```yaml
nodeSelector:
  practice-taint: target
tolerations:
- key: practice
  operator: Equal
  value: reserved
  effect: NoSchedule
```

Set the container image to `busybox:1.36` and command to `sleep 3600`.

## 3. Grant read-only Pod access

```bash
kubectl edit role pod-reader -n access-lab
```

The rule should use the core API group, resource `pods`, and verbs `get`, `list`, and `watch`. Check both allowed and denied actions:

```bash
kubectl auth can-i list pods -n access-lab --as=system:serviceaccount:access-lab:observer
kubectl auth can-i delete pods -n access-lab --as=system:serviceaccount:access-lab:observer
```

## 4. Restrict backend ingress

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-ingress
  namespace: network-lab
spec:
  podSelector:
    matchLabels:
      role: backend
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: frontend
    ports:
    - protocol: TCP
      port: 80
```
