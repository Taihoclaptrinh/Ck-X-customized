#!/bin/bash
set -euo pipefail
cd /tmp/exam/q11
running=$(docker-compose ps --services --filter status=running)
grep -Fxq web <<<"$running"
grep -Fxq db <<<"$running"
docker-compose port web 80 | grep -E ':8081$'
