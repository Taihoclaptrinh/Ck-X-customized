#!/bin/bash
set -euo pipefail
test "$(kubectl -n telemetry-lab get telemetry default -o jsonpath='{.spec.accessLogging[0].providers[0].name}')" = envoy
