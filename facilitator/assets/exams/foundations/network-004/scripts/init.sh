#!/bin/bash
set -euo pipefail
lan a 192.168.1.10/24 b 192.168.1.20/24
ip netns exec b python3 udp.py &
ip netns exec b bash restart
waitfor ip netns exec b curl -fsS http://127.0.0.1:8080/
waitfor ip netns exec a python3 udp-client.py
