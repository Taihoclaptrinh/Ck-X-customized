#!/bin/bash
set -e
kubectl delete namespace config-lab --ignore-not-found=true --wait=true
kubectl create namespace config-lab
