#!/usr/bin/env bash
set -euo pipefail
# Sur une VM de laboratoire dédiée, une fois par démarrage.
cd "$(dirname "$0")/.."
ip netns add dn
ip link add veth-core type veth peer name veth-dn
ip link set veth-dn netns dn
ip addr add 192.0.2.254/24 dev veth-core
ip link set veth-core up
ip -n dn link set lo up
ip -n dn addr add 192.0.2.1/24 dev veth-dn
ip -n dn link set veth-dn up
ip -n dn route add 10.45.0.0/16 via 192.0.2.254
# Appliquer les règles du labo sans changer la politique par défaut.
while read -r action chain args; do
  [[ "$action" == -A && "$chain" == FORWARD ]] || continue
  read -ra rule <<< "$args"
  iptables -A FORWARD "${rule[@]}"
done < configs/forwarding-rules.txt
sysctl -w net.ipv4.conf.ogstun.forwarding=1
sysctl -w net.ipv4.conf.veth-core.forwarding=1
