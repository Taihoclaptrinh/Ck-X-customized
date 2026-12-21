#!/bin/bash
set -e
[[ "$(kubectl get pvc cache-data -n storage-lab -o jsonpath='{.status.phase}')" == "Bound" ]]
[[ "$(kubectl get pvc cache-data -n storage-lab -o jsonpath='{.spec.storageClassName}')" == "local-path" ]]
[[ "$(kubectl get pvc cache-data -n storage-lab -o jsonpath='{.spec.accessModes[0]}')" == "ReadWriteOnce" ]]
[[ "$(kubectl get pvc cache-data -n storage-lab -o jsonpath='{.spec.resources.requests.storage}')" == "100Mi" ]]
