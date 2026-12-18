#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
n=${1:?Indiquer 1, 2 ou 99}
case "$n" in 1|2|99) ;; *) exit 2 ;; esac
d="$HOME/.5g-secrets"
install -d -m 700 "$d"
f="$d/ue$n"
if [[ -e "$f.env" || -e "$f.yaml" ]]; then
  echo "Profil existant. Aucun changement." >&2
  exit 1
fi
export IMSI="99970$(printf '%010d' "$n")"
test "$(mongosh --quiet open5gs --eval "db.subscribers.countDocuments({imsi:'$IMSI'})")" = 0
K=$(openssl rand -hex 16)
OPC=$(openssl rand -hex 16)
IMEI=$(printf '356938035643%03d' "$((802+n))")
IMEISV=$(printf '4370816125816%03d' "$((150+n))")
export K OPC IMEI IMEISV
set -C
printf 'IMSI=%s\nK=%s\nOPC=%s\n' "$IMSI" "$K" "$OPC" > "$f.env"
envsubst < configs/ueransim/ue.modele.yaml > "$f.yaml"
# Le profil 99 reste volontairement absent de la base.
if [[ "$n" != 99 ]]; then
  "$HOME/5g-lab/tools/open5gs-dbctl" add "$IMSI" "$K" "$OPC"
fi
