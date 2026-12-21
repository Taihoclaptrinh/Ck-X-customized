#!/bin/bash
set -euo pipefail
can() { kubectl -n default auth can-i "$1" pods --as=system:serviceaccount:default:app-sa; }
can get
can list
[[ $(can delete) == no ]]
