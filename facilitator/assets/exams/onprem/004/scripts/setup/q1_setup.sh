#!/bin/bash
ns=runtime
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
k create deploy worker --image=busybox:ckx-missing-91 -- sleep 86400
