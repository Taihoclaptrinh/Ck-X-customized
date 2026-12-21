#!/bin/bash
set -e
[[ "$(kubectl get nodes -l maintenance-target=true -o jsonpath='{.items[0].spec.unschedulable}')" != "true" ]]
