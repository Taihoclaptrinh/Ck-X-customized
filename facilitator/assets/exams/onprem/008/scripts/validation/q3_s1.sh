#!/bin/bash
ns=vault
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q3.txt driver rbd.csi.ceph.com
field q3.txt rpc NodePublishVolume
field q3.txt node w2
