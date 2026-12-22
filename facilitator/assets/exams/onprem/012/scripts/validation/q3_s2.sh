#!/bin/bash
ns=checkout
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get cm page -o jsonpath='{.data.index\.html}' | cmp - response.txt
k exec client -- wget -T 5 -qO- http://checkout/index.html | cmp - response.txt
