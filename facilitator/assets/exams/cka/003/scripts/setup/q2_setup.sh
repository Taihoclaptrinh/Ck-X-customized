#!/bin/bash
set -e
kubectl delete namespace workload-debug --ignore-not-found=true --wait=true
kubectl create namespace workload-debug
kubectl create deployment catalog -n workload-debug --image=nginx:ckx-image-missing --replicas=2
