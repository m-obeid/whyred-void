#!/bin/sh
# Copy files to the phone: tools/phone-cp.sh SRC... DEST
KH=${XDG_STATE_HOME:-$HOME/.local/state}/whyred/known_hosts
mkdir -p "$(dirname "$KH")"
HOST=$("$(dirname "$0")/phone-host.sh") || exit 1
eval "DEST=\${$#}"
n=$(($# - 1)); i=0; for a; do i=$((i+1)); [ $i -le $n ] && set -- "$@" "$a"; done; shift $(($# - n))
exec scp -q -o BatchMode=yes -o UserKnownHostsFile="$KH" -o HostKeyAlias=whyred "$@" "root@$HOST:$DEST"
