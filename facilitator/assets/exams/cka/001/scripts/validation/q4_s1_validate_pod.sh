#!/bin/bash
set -euo pipefail
kubectl -n monitoring get pod logger -o json | jq -e '
  .spec as $s |
  .status.phase=="Running" and
  (.status.containerStatuses|length)==2 and all(.status.containerStatuses[]; .ready) and
  ($s.containers|length)==2 and
  any($s.volumes[]; .name=="log-volume" and .emptyDir!=null) and
  all($s.containers[]; any(.volumeMounts[]; .name=="log-volume" and .mountPath=="/var/log" and .subPath==null)) and
  any($s.containers[]; .name=="busybox" and .image=="busybox:1.36") and
  any($s.containers[]; .name=="fluentd" and .image=="fluent/fluentd:v1.16-debian-1" and
    any(.volumeMounts[]; .mountPath=="/fluentd/etc" and
      (.name as $v | any($s.volumes[]; .name==$v and .configMap.name=="logger-config"))))
'
