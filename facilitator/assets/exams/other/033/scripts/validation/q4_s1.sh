#!/bin/bash
set -euo pipefail
source /tmp/exam-assets/scripts/validation/common.sh
git show "refs/heads/main:$target/policy.csv" | jq -Rse '
  def trim: gsub("^\\s+|\\s+$"; "");
  split("\n") | map(trim | select(length>0) | split(",") | map(trim)) | sort ==
  [["g","/shop-viewers","role:shop-reader"],
   ["p","role:shop-reader","applications","get","shop/*","allow"]]'
