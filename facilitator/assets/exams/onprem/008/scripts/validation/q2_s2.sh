#!/bin/bash
ns=vault
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
for f in ledger-0:/data/orders.csv reader:/restore/orders.csv; do
    pod=$(cut -d: -f1 <<<"$f")
    file=$(cut -d: -f2 <<<"$f")
    [[ $(k exec "$pod" -- cat "$file" | sha256sum | cut -d' ' -f1) == "$(cat /tmp/exam-assets/source.sha)" ]]
done
