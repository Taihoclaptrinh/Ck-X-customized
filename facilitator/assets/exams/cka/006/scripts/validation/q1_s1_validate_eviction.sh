#!/bin/bash
set -e
if kubectl get pod maintenance-canary -n maintenance-lab >/dev/null 2>&1; then exit 1; fi
