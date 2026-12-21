#!/bin/bash
set -euo pipefail
test "$(kubectl get namespace sidecar-lab -o jsonpath='{.metadata.labels.istio-injection}')" = enabled
