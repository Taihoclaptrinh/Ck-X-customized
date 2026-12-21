#!/bin/bash
set -eu
mkdir -p /tmp/exam/q16/secure-app
cat > /tmp/exam/q16/secure-app/Dockerfile << EOF
FROM alpine:latest
CMD ["echo", "This is a signed secure image"]
EOF
