#!/bin/bash
set -e
kubectl delete namespace release-lab --ignore-not-found=true --wait=true
kubectl create namespace release-lab
kubectl create deployment frontend -n release-lab --image=nginx:1.19 --replicas=2
kubectl rollout status deployment/frontend -n release-lab --timeout=120s
