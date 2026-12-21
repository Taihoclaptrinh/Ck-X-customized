#!/bin/bash
set -e
kubectl delete namespace batch-lab --ignore-not-found=true --wait=true
kubectl create namespace batch-lab
