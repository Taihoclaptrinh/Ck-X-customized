#!/bin/bash
set -e
[[ -n "$(kubectl get endpoints store-svc -n service-debug -o jsonpath='{.subsets[0].addresses[0].ip}')" ]]
