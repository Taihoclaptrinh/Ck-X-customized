#!/bin/bash
set -euo pipefail
cd /tmp/exam
S=/tmp/exam-assets/scripts
mount -t tmpfs tmpfs /run
ip link set lo up
machine() {
    ip netns add "$1"
    ip -n "$1" link set lo up
}
# machine, device, CIDR on each end
pair() {
    ip link add left type veth peer name right
    ip link set left netns "$1"
    ip link set right netns "$4"
    ip -n "$1" link set left name "$2"
    ip -n "$4" link set right name "$5"
    ip -n "$1" addr add "$3" dev "$2"
    ip -n "$4" addr add "$6" dev "$5"
    ip -n "$1" link set "$2" up
    ip -n "$4" link set "$5" up
}
lan() {
    ip link add br0 type bridge
    ip link set br0 up
    while (( $# )); do
        machine "$1"
        ip link add "v-$1" type veth peer name eth0 netns "$1"
        ip link set "v-$1" master br0
        ip link set "v-$1" up
        ip -n "$1" link set eth0 up
        ip -n "$1" addr add "$2" dev eth0
        shift 2
    done
}
forward() { ip netns exec "$1" sysctl -qw net.ipv4.ip_forward="$2"; }
web() {
    mkdir -p "www-$1"
    echo "$4" >"www-$1/index.html"
    ip netns exec "$1" python3 -m http.server "$3" --bind "$2" --directory "www-$1" &
    waitfor ip netns exec "$1" curl -fsS --max-time 1 "http://$2:$3/"
}
waitfor() {
    for i in {1..40}; do
        if "$@" >/dev/null 2>&1; then return 0; fi
        sleep .1
    done
    echo "Setup failed: $*" >&2
    return 1
}
source "$S/init.sh"
echo "$1" >.ready
# PID 1 exiting also removes the namespace's workers. CK-X cleanup removes .session.
while [[ -f .session && $(cat .session) == "$1" ]]; do sleep 2; done
