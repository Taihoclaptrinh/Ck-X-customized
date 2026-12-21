#!/bin/bash
set -e
for VERB in get list watch; do kubectl auth can-i "$VERB" pods -n access-lab --as=system:serviceaccount:access-lab:observer | grep -qx yes; done
