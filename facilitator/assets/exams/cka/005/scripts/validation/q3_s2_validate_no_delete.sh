#!/bin/bash
set -e
kubectl auth can-i delete pods -n access-lab --as=system:serviceaccount:access-lab:observer | grep -qx no
