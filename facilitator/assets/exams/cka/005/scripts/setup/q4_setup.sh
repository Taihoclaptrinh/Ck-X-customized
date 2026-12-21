#!/bin/bash
set -e
kubectl delete namespace network-lab --ignore-not-found=true --wait=true
kubectl create namespace network-lab
kubectl create deployment frontend -n network-lab --image=nginx:1.19 --replicas=1
kubectl patch deployment frontend -n network-lab --type=merge -p '{"spec":{"template":{"metadata":{"labels":{"role":"frontend"}}}}}'
kubectl create deployment backend -n network-lab --image=nginx:1.19 --replicas=1
kubectl patch deployment backend -n network-lab --type=merge -p '{"spec":{"template":{"metadata":{"labels":{"role":"backend"}}}}}'
kubectl rollout status deployment/frontend -n network-lab --timeout=120s
kubectl rollout status deployment/backend -n network-lab --timeout=120s
