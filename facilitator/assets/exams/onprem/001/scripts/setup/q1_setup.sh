#!/bin/bash
ns=latency
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
k apply -f collector.yaml
