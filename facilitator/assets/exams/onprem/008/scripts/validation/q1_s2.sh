#!/bin/bash
ns=vault
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
[[ $(sha256sum backup.csv | cut -d' ' -f1) == "$(cat /tmp/exam-assets/source.sha)" ]]
