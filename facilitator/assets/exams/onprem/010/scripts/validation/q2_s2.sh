#!/bin/bash
ns=maint
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
ready pay 2
k get po -l app=pay -o json | jq -e --rawfile old before --arg node "$(tail -1 workers)" '
  [.items[]|select(.metadata.deletionTimestamp==null)] | length==2 and all(.[];
  .spec.nodeName==$node and (.metadata.uid as $id|($old|contains($id)|not)) and
  any(.metadata.ownerReferences[]; .kind=="ReplicaSet" and .controller) and any(.status.conditions[]; .type=="Ready" and .status=="True"))'
