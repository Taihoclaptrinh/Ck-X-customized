#!/bin/bash
set -euo pipefail
VS=$(kubectl -n traffic-lab get virtualservice reviews -o jsonpath='{.spec.http[0].timeout} {.spec.http[0].retries.attempts} {.spec.http[0].retries.perTryTimeout}')
test "$VS" = '2s 2 500ms'
kubectl -n traffic-lab get virtualservice reviews -o jsonpath='{.spec.http[0].retries.retryOn}' | grep -Eq '5xx.*connect-failure|connect-failure.*5xx'
