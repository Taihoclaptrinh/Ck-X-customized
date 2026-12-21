#!/bin/bash
set -e
kubectl delete namespace affinity-lab --ignore-not-found=true --wait=true
kubectl create namespace affinity-lab
for NODE in $(kubectl get nodes -o name | cut -d/ -f2); do kubectl label node "$NODE" practice-zone=blue --overwrite; done
