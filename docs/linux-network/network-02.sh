#!/usr/bin/env bash
# Chạy từ thư mục gốc CK-X. Toàn bộ topology sống trong namespace riêng.
set -euo pipefail
opts=()
if [[ ! -t 0 || ! -t 1 ]]; then opts=(-T); fi
docker compose exec "${opts[@]}" -u candidate jumphost unshare --mount --propagation private --net --pid --fork --kill-child --mount-proc bash -ec "$(cat <<'INNER'
mount -t tmpfs tmpfs /run
mount -t tmpfs tmpfs /tmp
cd /tmp
export HOME=/tmp HISTFILE=/dev/null
unset BASH_ENV
ip link add br0 type bridge
ip link set br0 up
for n in a b gw; do
  ip netns add "$n"
  ip link add "v-$n" type veth peer name eth0 netns "$n"
  ip link set "v-$n" master br0
  ip link set "v-$n" up
  ip -n "$n" link set lo up
  ip -n "$n" link set eth0 up
done
ip -n a addr add 192.168.1.10/28 dev eth0
ip -n b addr add 192.168.1.20/24 dev eth0
ip -n gw addr add 192.168.1.1/24 dev eth0
ip netns exec gw sh -c "echo 0 > /proc/sys/net/ipv4/ip_forward"
ip -n a route add default via 192.168.1.1
echo checkout-ok >index.html
ip netns exec b python3 -m http.server 8080 --bind 192.168.1.20 >http.log 2>&1 &
cat >rc <<'RC'
PS1="Network02 > "
a() { ip netns exec a "$@"; }
b() { ip netns exec b "$@"; }
probe() { a curl --noproxy "*" -fsS --max-time 2 http://192.168.1.20:8080/; }
verify() {
  local mac
  mac=$(ip -n b -j link show eth0 | jq -r '.[0].address')
  if ip -n a -o addr show dev eth0 | grep -qF " 192.168.1.10/24 " &&
     ip -n a route show default | grep -q "^default via 192.168.1.1 dev eth0" &&
     ip -n a route get 192.168.1.20 | grep -q "^192.168.1.20 dev eth0 src 192.168.1.10" &&
     [[ $(probe) == checkout-ok ]] &&
     ip -n a neigh show 192.168.1.20 | grep -Fq "lladdr $mac "; then
    echo "PASS · /24, gateway, route trực tiếp, HTTP và MAC của B"
  else
    echo "Chưa đạt · xem a ip addr, a ip route, probe và a ip neigh"
    return 1
  fi
}
RC
for i in {1..40}; do
  if ip netns exec b curl --noproxy "*" -fsS --max-time 1 http://192.168.1.20:8080/ >/dev/null 2>&1; then
    echo "A .10 → B .20:8080 | LAN 192.168.1.0/24 | gateway .1"
    echo "Dùng a ip route, b ip addr, probe, verify. Gõ exit để dọn."
    exec bash --noprofile --rcfile /tmp/rc -i
  fi
  sleep .1
done
cat http.log
exit 1
INNER
)"
