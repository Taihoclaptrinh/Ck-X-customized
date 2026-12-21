#!/bin/bash
set -euo pipefail
docker image inspect optimized-app:latest | jq -e '.[0] | .Size<314572800 and .Config.Cmd==["node","src/index.js"] and any(.Config.Env[];.=="NODE_ENV=production")'
