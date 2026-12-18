#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
d=$(mktemp -d)
trap 'rm -f "$d/ue" "$d/ue2"; rmdir "$d"' EXIT
ip netns exec ue ping -c 5 -W 2 192.0.2.1 > "$d/ue" &
a=$!
ip netns exec ue2 ping -c 5 -W 2 192.0.2.1 > "$d/ue2" &
b=$!
rc=0
wait "$a" || rc=1
wait "$b" || rc=1
for ns in ue ue2; do
  echo "Terminal $ns"
  cat "$d/$ns"
  grep -Eq '(^|[ ,])0% packet loss' "$d/$ns" || rc=1
done
iptables -nvL FORWARD
exit "$rc"
