#!/bin/bash
set -euo pipefail
mkdir -p conf shared
echo checkout >conf/app.ini
chmod 700 conf shared
chmod 600 conf/app.ini
