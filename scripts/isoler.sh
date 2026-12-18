#!/usr/bin/env bash
set -euo pipefail
case "${1:-}" in
  1) ns=ue; addr=10.45.0.2 ;;
  2) ns=ue2; addr=10.45.0.3 ;;
  *) exit 2 ;;
esac
ip -o -4 addr show dev uesimtun0 | grep -Fq " $addr/" || {
  echo "Vérifier le bail IPv4 avant de déplacer le terminal." >&2
  exit 1
}
ip netns add "$ns"
ip link set uesimtun0 netns "$ns"
ip -n "$ns" link set lo up
ip -n "$ns" link set uesimtun0 up
ip -n "$ns" addr replace "$addr/24" dev uesimtun0
ip -n "$ns" route replace default dev uesimtun0
ip route get "$addr" | grep 'dev ogstun'
