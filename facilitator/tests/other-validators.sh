#!/usr/bin/env bash
# Exercise the Other lab checks without touching the learner's cluster.
set -euo pipefail
cd "$(dirname "$0")/../assets/exams/other"
work=$(mktemp -d)
trap 'rm -f "$work"/{manifest.json,manifest.sh,compose.sh,workload.sh,.catalog-1-32}; rmdir "$work"' EXIT
reject() {
  if bash "$1"; then echo "Unexpected pass for $1" >&2; exit 1; fi
}

sed "s@/tmp/exam/q9@$work@g" 001/scripts/validation/q9_s1_validate_manifest.sh > "$work/manifest.sh"
echo '{"mediaType":"application/vnd.oci.image.index.v1+json","manifests":[{"platform":{"os":"linux","architecture":"amd64"},"digest":"sha256:abcd"}]}' > "$work/manifest.json"
bash "$work/manifest.sh"
echo '{}' > "$work/manifest.json"
reject "$work/manifest.sh"

sed "s@/tmp/exam/q11@$work@g" 001/scripts/validation/q11_s2_validate_services.sh > "$work/compose.sh"
docker-compose() {
  if [[ $1 == ps ]]; then printf 'db\nweb\n'; else echo "0.0.0.0:$port"; fi
}
export -f docker-compose
export port=8081
bash "$work/compose.sh"
port=8080
reject "$work/compose.sh"

cp 006/scripts/validation/q1_validate_workload.sh "$work/workload.sh"
kubectl() {
  case "$*" in
    'get namespace'*) jq -nc --arg rev "$rev" --arg uid "$uid" '{metadata:{uid:$uid,labels:{"istio.io/rev":$rev}}}' ;;
    *'rollout status'*) return 0 ;;
    *'get pods'*) jq -nc --arg proxy "$proxy" '{items:[{
      metadata:{annotations:{"sidecar.istio.io/status":({revision:$proxy}|tojson)}},
      spec:{containers:[{name:"istio-proxy"}]},
      status:{conditions:[{type:"Ready",status:"True"}]}}]}' ;;
    *) return 1 ;;
  esac
}
export -f kubectl
export uid=first rev=1-31 proxy=1-31
reject "$work/workload.sh"
rev=1-32
reject "$work/workload.sh"
proxy=1-32
bash "$work/workload.sh"
rev=1-31
proxy=1-31
bash "$work/workload.sh"
uid=second
reject "$work/workload.sh"
