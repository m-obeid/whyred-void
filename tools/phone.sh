#!/bin/sh
# Run a command on the phone as root, over USB networking or Wi-Fi
KH=${XDG_STATE_HOME:-$HOME/.local/state}/whyred/known_hosts
mkdir -p "$(dirname "$KH")"
HOST=$("$(dirname "$0")/phone-host.sh") || exit 1
exec ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile="$KH" -o HostKeyAlias=whyred "root@$HOST" "$@"
