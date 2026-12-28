#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
python3 - <<'CHECK'
import configparser
c=configparser.ConfigParser(interpolation=None)
c.optionxform=str
c.read("api.service")
assert c["Unit"]["Requires"] == c["Unit"]["After"] == "prepare.service"
assert c["Service"]["ExecStart"] == "/usr/local/bin/api" and c["Service"]["User"] == "shop"
CHECK
