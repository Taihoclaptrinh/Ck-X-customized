#!/bin/bash
set -euo pipefail
awk '
  $0=="docker pull docker.io/library/alpine:latest" {pull=NR}
  $0=="docker build -t localhost:5000/secure-app:latest /tmp/exam/q16/secure-app" {build=NR}
  $0=="docker push localhost:5000/secure-app:latest" {push=NR}
  END {exit !(pull && pull<build && build<push)}
' /tmp/exam/q16/dct-commands.sh
