#!/bin/bash
ns=vault
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
pv=$(k get pvc data-ledger-0 -o jsonpath='{.spec.volumeName}')
k get pvc restored -o json | jq -e --arg pv "$pv" '.status.phase=="Bound" and .spec.volumeName!=$pv and .spec.accessModes==["ReadWriteOnce"] and .spec.storageClassName=="local-path"'
k get pod reader -o json | jq -e '.spec as $s | any($s.volumes[]; .persistentVolumeClaim.claimName=="restored" and (.name as $v|any($s.containers[0].volumeMounts[]; .name==$v and .mountPath=="/restore")))'
