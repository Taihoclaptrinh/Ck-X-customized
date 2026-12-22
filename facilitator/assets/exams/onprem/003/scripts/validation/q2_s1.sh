#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
awk 'NF && !/^#/ {n++; if ($0=="UUID=aa00-1111 / ext4 defaults 0 1") ok=1} END {exit !(ok&&n==2)}' fstab
