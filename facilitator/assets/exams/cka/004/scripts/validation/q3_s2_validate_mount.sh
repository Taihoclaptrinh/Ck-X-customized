#!/bin/bash
set -e
[[ "$(kubectl get pod cache-web -n storage-lab -o jsonpath='{.spec.volumes[?(@.name=="cache")].persistentVolumeClaim.claimName}')" == "cache-data" ]]
[[ "$(kubectl get pod cache-web -n storage-lab -o jsonpath='{.spec.containers[0].volumeMounts[?(@.name=="cache")].mountPath}')" == "/usr/share/nginx/html" ]]
[[ "$(kubectl get pod cache-web -n storage-lab -o jsonpath='{.spec.containers[0].image}')" == "nginx:1.19" ]]
[[ "$(kubectl get pod cache-web -n storage-lab -o jsonpath='{.status.phase}')" == "Running" ]]
