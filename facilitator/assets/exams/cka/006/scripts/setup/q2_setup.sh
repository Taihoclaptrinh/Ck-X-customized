#!/bin/bash
set -e
kubectl delete namespace context-lab --ignore-not-found=true --wait=true
kubectl create namespace context-lab
kubectl config set-context --current --namespace=default
