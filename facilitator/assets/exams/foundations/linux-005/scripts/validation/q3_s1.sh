#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
report exit0=stop exit1=restart
python3 - <<'CHECK'
import configparser
c=configparser.ConfigParser(interpolation=None)
c.optionxform=str
c.read("api.service")
assert c["Service"]["Restart"]=="on-failure" and c["Service"]["RestartSec"]=="5s"
CHECK
