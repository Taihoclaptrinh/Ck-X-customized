#!/bin/bash
set -euo pipefail
cd /tmp/exam
# Each question runs in a separate SSH session.
report() {
    diff -u <(printf '%s\n' "$@" | sort) <(sed 's/\r$//; /^$/d' "q$Q.txt" | sort) >/dev/null
}
probe() {
    ./lab "$1" curl -fsS --max-time 2 "http://$2/" | grep -Fxq "$3"
}
blocked() {
    local rc=0
    ./lab "$1" curl -s --max-time 1 "http://$2/" >/dev/null || rc=$?
    [[ $rc == 28 ]]
}
