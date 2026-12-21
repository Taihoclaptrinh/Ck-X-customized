#!/bin/sh
set -eu
: "${SSH_PASSWORD:?Set SSH_PASSWORD in .env}"
case "$SSH_PASSWORD" in
  *[[:cntrl:]]*) echo 'Invalid SSH_PASSWORD' >&2; exit 1 ;;
esac
printf 'candidate:%s\n' "$SSH_PASSWORD" | chpasswd
unset SSH_PASSWORD
ssh-keygen -A
exec /usr/sbin/sshd -D
