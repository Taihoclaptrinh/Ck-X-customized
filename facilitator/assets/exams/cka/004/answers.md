# CKA-004: Workloads and Storage

## 1. Roll out and scale the Deployment

```bash
kubectl set image deployment/frontend frontend=nginx:1.20 -n release-lab
kubectl scale deployment/frontend --replicas=3 -n release-lab
kubectl patch deployment frontend -n release-lab --type=merge -p '{"spec":{"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxUnavailable":0,"maxSurge":1}}}}'
kubectl rollout status deployment/frontend -n release-lab
```

## 2. Supply configuration from a ConfigMap

```bash
kubectl create configmap app-settings --from-literal=APP_MODE=production -n config-lab
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: config-reader
  namespace: config-lab
spec:
  containers:
  - name: reader
    image: busybox:1.36
    command: ["sh", "-c", "sleep 3600"]
    env:
    - name: APP_MODE
      valueFrom:
        configMapKeyRef:
          name: app-settings
          key: APP_MODE
EOF
```

Or create the Pod with `envFrom.configMapRef` in its manifest.

## 3. Provision and mount storage

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: cache-data
  namespace: storage-lab
spec:
  storageClassName: local-path
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 100Mi
EOF
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: cache-web
  namespace: storage-lab
spec:
  containers:
  - name: nginx
    image: nginx:1.19
    volumeMounts:
    - name: cache
      mountPath: /usr/share/nginx/html
  volumes:
  - name: cache
    persistentVolumeClaim:
      claimName: cache-data
EOF
```

## 4. Run a Job and inspect output

```bash
kubectl create job hello-job -n batch-lab --image=busybox:1.36 -- sh -c 'echo CKA-004'
kubectl wait --for=condition=complete job/hello-job -n batch-lab --timeout=120s
kubectl logs -n batch-lab job/hello-job
```
