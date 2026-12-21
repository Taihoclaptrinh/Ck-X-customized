#!/bin/bash
set -euo pipefail
test "$(kubectl -n security-lab get peerauthentication default -o jsonpath='{.spec.mtls.mode}')" = STRICT
