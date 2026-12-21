#!/bin/bash
set -e
kubectl delete namespace taint-lab --ignore-not-found=true --wait=true
kubectl create namespace taint-lab
NODE=$(kubectl get nodes -o name | grep -m1 'agent' | cut -d/ -f2)
kubectl label node "$NODE" practice-taint=target --overwrite
kubectl taint node "$NODE" practice=reserved:NoSchedule --overwrite
