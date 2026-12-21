#!/bin/bash
set -e

# Create namespace
kubectl create namespace security --dry-run=client -o yaml | kubectl apply -f -
