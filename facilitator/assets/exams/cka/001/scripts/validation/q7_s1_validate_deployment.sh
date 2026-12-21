#!/bin/bash
set -euo pipefail
kubectl -n default get deploy web-app -o json | jq -e '
  .status.availableReplicas==3 and .status.updatedReplicas==3 and
  (.spec | .replicas==3 and .selector.matchLabels.app=="web-app" and
    .template.metadata.labels.app=="web-app" and
    any(.template.spec.containers[];.image=="nginx:1.19") and
    any(.template.spec.affinity.podAntiAffinity.preferredDuringSchedulingIgnoredDuringExecution[];
       .weight==100 and .podAffinityTerm.topologyKey=="kubernetes.io/hostname" and
       .podAffinityTerm.labelSelector.matchLabels.app=="web-app"))'
