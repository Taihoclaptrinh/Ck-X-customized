#!/bin/bash
set -euo pipefail
cd /tmp/exam/q15
awk '
  /^FROM node:22-alpine[[:space:]]*$/ {base=NR}
  /^COPY package.json / {pkg=NR}
  /^RUN npm install --omit=dev/ {install=NR}
  /^COPY (\.\/)?src/ {src=NR}
  END {exit !(base && base<pkg && pkg<install && install<src)}
' Dockerfile
