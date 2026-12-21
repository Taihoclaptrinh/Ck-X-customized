#!/bin/bash
set -euo pipefail
f=/tmp/exam/q16/dct-commands.sh
bash -n "$f"
grep -Fx 'export DOCKER_CONTENT_TRUST=1' "$f"
grep -F '${DOCKER_CONTENT_TRUST_REPOSITORY_PASSPHRASE:?' "$f" >/dev/null
! grep -Eq 'DOCKER_CONTENT_TRUST_REPOSITORY_PASSPHRASE=' "$f"
