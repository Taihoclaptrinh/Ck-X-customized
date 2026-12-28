#!/bin/bash
set -euo pipefail
lan a 192.168.1.10/24 b 192.168.1.20/24
ip netns exec b python3 api.py &
waitfor ip netns exec b curl -fsS http://127.0.0.1:9000/health
ip netns exec b nginx -p "$PWD/" -c proxy.conf
