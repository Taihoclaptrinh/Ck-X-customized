#!/bin/bash
set -euo pipefail
# Setup for Question 2: TLS-Enabled Ingress

# Create namespace if it doesn't exist
kubectl create namespace secure-ingress 2>/dev/null || true

# Create a web service
kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: web-service
  namespace: secure-ingress
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
EOF

# Create a deployment for the web service
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-deployment
  namespace: secure-ingress
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: nginx
        image: nginx
        ports:
        - containerPort: 80
EOF

# Use a fresh self-signed certificate for this lab only.
umask 077
tls_dir=$(mktemp -d)
trap 'rm -rf "$tls_dir"' EXIT
openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
  -subj '/CN=secure-app.example.com' -addext 'subjectAltName=DNS:secure-app.example.com' \
  -keyout "$tls_dir/tls.key" -out "$tls_dir/tls.crt"
kubectl -n secure-ingress create secret tls secure-app-tls \
  --cert="$tls_dir/tls.crt" --key="$tls_dir/tls.key" --dry-run=client -o yaml |
  kubectl apply -f -
echo "Setup completed for Question 2"
