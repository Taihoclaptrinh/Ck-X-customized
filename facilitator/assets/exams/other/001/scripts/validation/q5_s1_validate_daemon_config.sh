#!/bin/bash
set -euo pipefail
jq -e '."exec-opts" == ["native.cgroupdriver=systemd"]' /tmp/exam/q5/daemon.json
