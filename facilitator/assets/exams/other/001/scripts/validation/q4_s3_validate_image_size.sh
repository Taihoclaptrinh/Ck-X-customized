#!/bin/bash
set -euo pipefail
bytes=$(docker image inspect multi-stage:latest --format='{{.Size}}')
echo "Image size in bytes: $bytes"
[[ "$bytes" =~ ^[0-9]+$ ]] && (( bytes > 0 && bytes < 20 * 1024 * 1024 ))
