#!/bin/bash
set -e
[[ -n "$(kubectl get nodes -l practice-node=ready -o name)" ]]
