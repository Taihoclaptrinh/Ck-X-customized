#!/bin/bash
set -e
kubectl delete namespace storage-lab --ignore-not-found=true --wait=true
kubectl create namespace storage-lab
