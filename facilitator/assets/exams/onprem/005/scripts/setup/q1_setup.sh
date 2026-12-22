#!/bin/bash
ns=ledger
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
k create configmap schedule --from-literal=region=sg
k create secret generic bank --from-literal=token=training-only
k apply -f reconcile.yaml
k create job --from=cronjob/reconcile incident
