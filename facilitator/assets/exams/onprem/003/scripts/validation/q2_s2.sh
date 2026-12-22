#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
awk '$1=="UUID=9a101337-2244-4175-88aa-01aa11224455" && $2=="/srv/orders" && $3=="ext4" && $5=="0" && $6=="2" && NF==6 {n=split($4,a,","); for(i in a) b[a[i]]=1; ok=n==3&&b["defaults"]&&b["nodev"]&&b["nosuid"]} END {exit !ok}' fstab
