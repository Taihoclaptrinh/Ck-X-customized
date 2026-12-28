#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
timeout 5 ./lab python3 - <<'CHECK'
import os,resource,worker
resource.setrlimit(resource.RLIMIT_NOFILE,(32,32))
before=len(os.listdir("/proc/self/fd"))
for n in range(100):
    path="data" if n%2 else "README.md"
    with open(path) as f:
        expected=f.read().strip()
    assert worker.read_one(path)==expected
    if n==40:
        try:
            worker.read_one("missing-file")
        except FileNotFoundError:
            pass
        else:
            raise AssertionError()
assert len(os.listdir("/proc/self/fd")) <= before+1
CHECK
