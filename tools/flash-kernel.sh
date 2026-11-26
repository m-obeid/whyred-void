#!/bin/sh
# Install the freshly built kernel modules on the phone, then flash build/boot.img via fastboot
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
REL=$(ls "$ROOT/build/modules/lib/modules")
tar -C "$ROOT/build/modules/lib/modules" -czf "$ROOT/build/modules.tgz" "$REL"
"$ROOT/tools/phone-cp.sh" "$ROOT/build/modules.tgz" /root/modules.tgz
# The phone vanishes into fastboot mid-session, so do not wait for ssh to notice
timeout 30 "$ROOT/tools/phone.sh" -o ServerAliveInterval=2 -o ServerAliveCountMax=2 "rm -rf /usr/lib/modules/$REL && tar -C /usr/lib/modules -xzf /root/modules.tgz --no-same-owner -m && chown -R root:root /usr/lib/modules/$REL && sync && (sleep 1; reboot-bootloader) >/dev/null 2>&1 &" || true
for i in $(seq 1 40); do fastboot devices 2>/dev/null | grep -q fastboot && break; sleep 3; done
sleep 3
timeout 90 fastboot flash boot "$ROOT/build/boot.img"
timeout 20 fastboot reboot
