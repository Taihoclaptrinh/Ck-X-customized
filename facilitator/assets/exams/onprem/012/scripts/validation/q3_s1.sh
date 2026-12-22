#!/bin/bash
ns=checkout
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q3.txt good "$(cat /tmp/exam-assets/good)"
ready web 2
k get deploy web -o json | jq -e --slurpfile old incident.json '
  .metadata.uid==$old[0].metadata.uid and
  (.metadata.annotations["deployment.kubernetes.io/revision"]|tonumber)>($old[0].metadata.annotations["deployment.kubernetes.io/revision"]|tonumber) and
  any(.spec.template.spec.volumes[]; .configMap.name=="page" and .configMap.defaultMode==420)'
