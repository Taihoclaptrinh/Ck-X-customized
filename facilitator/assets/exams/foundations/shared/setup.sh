#!/bin/bash
set -euo pipefail
cd /tmp/exam-assets/scripts
mkdir -p /tmp/exam
cp -R starter/. /tmp/exam/
cp shared/lab /tmp/exam/
cd /tmp/exam
# A fresh token keeps an old sandbox from surviving a fast restart.
token=$(cat /proc/sys/kernel/random/uuid)
echo "$token" > .session
setsid unshare --mount --propagation private --net --pid --fork --kill-child --mount-proc \
    bash /tmp/exam-assets/scripts/shared/start.sh "$token" </dev/null >setup.txt 2>&1 &
parent=$!
for i in {1..150}; do
    kill -0 "$parent" || break
    if [[ $(cat .ready 2>/dev/null) == "$token" ]]; then
        pgrep -P "$parent" -x bash > .pid
        ./lab true
        exit 0
    fi
    sleep .1
done
cat setup.txt >&2
exit 1
