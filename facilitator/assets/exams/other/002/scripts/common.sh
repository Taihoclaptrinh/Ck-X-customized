set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
cd /tmp/exam/checkout
k() { kubectl -n shop "$@"; }
release() { helm status "$1" -n shop -o json; }
deploy() { k get deployment "$1" -o json; }
history() { helm history checkout -n shop -o json; }
ready() {
  deploy "$1" | jq -e --argjson n "$2" '.status.observedGeneration == .metadata.generation and .spec.replicas==$n and .status.readyReplicas==$n and .status.updatedReplicas==$n and .status.replicas==$n'
}
route() {
  k get svc "$1" -o json | jq -e --arg track "$2" '.spec.type=="ClusterIP" and .spec.selector.track==$track and .spec.ports[0].port==80'
  k get endpointslice -l kubernetes.io/service-name="$1" -o json | jq -e --argjson n "$3" --arg prefix "$1-" '[.items[].endpoints[]? | select(.conditions.ready)] | length==$n and all(.[]; .targetRef.name|startswith($prefix))'
}
has_revision() {
  local rev revisions
  revisions=$(history | jq -er '.[] | select(.status=="deployed" or .status=="superseded") | .revision')
  for rev in $revisions; do
    if helm get values checkout -n shop --revision "$rev" -o json | jq -e "$1"; then
      return 0
    fi
  done
  return 1
}
