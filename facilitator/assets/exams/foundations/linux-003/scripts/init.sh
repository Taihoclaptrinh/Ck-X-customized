#!/bin/bash
set -euo pipefail
mkdir -p disk
mount -t tmpfs -o size=32m tmpfs disk
python3 writer.py &
waitfor test -s writer.pid
