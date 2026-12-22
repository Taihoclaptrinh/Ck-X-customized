#!/bin/bash
ns=drill
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
rev=$(k exec source -- etcdutl snapshot status /work/before.db -w json | jq -er '.revision | select(.>1)')
field q2.txt revision "$rev"
