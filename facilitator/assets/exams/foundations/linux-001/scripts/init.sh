#!/bin/bash
set -euo pipefail
python3 supervisor.py &
waitfor test -s tree
