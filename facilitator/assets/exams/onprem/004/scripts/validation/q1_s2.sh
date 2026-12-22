#!/bin/bash
ns=runtime
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
ready worker 1
k get deploy worker -o json | jq -e '.spec.template.spec.containers[0] | .image=="busybox:1.36" and .command==["sleep","86400"]'
