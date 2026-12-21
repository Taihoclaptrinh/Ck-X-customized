#!/bin/bash
set -euo pipefail
for item in node_modules tests logs .git; do
  grep -Fx "$item" /tmp/exam/q15/.dockerignore
done
