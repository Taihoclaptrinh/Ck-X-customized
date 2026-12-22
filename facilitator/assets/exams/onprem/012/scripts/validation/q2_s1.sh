#!/bin/bash
ns=checkout
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q2.txt status 403
field q2.txt errno 13
grep -E 'index.html.*13: Permission denied' error.txt
