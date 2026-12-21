#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
set -C
ssh_password=$(openssl rand -hex 24)
# TigerVNC uses the first eight characters.
vnc_password=$(openssl rand -base64 6)
printf "SSH_PASSWORD='%s'\nVNC_PASSWORD='%s'\n" "$ssh_password" "$vnc_password" > .env
