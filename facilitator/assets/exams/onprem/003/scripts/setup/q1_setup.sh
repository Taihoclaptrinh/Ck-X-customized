#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
mkdir -p spool
printf 'order=%s\n' "$RANDOM" > spool/queue
cp spool/queue original
chmod 700 spool
chmod 600 spool/queue
