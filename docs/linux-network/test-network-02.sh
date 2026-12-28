#!/usr/bin/env bash
set -euo pipefail
# Chỉ chạy trên topology tạm do network-02.sh tạo.
result=$(bash "$(dirname "$0")/network-02.sh" 2>&1 <<'TEST'
a ip route get 192.168.1.20 | grep -q 'via 192.168.1.1' || exit 1
probe
[[ $? == 28 ]] || exit 2
verify && exit 3
a ip addr del 192.168.1.10/28 dev eth0
a ip addr add 192.168.1.10/24 dev eth0
a ip route del default 2>/dev/null || true
verify && exit 4
a ip route replace default via 192.168.1.1
verify || exit 5
exit 0
TEST
) || { echo "$result" >&2; exit 1; }
grep '^PASS' <<< "$result"
