#!/bin/sh
# Assemble the Void aarch64 rootfs.img for the Halium boot (runs in a Void container)
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SIZE=${SIZE:-16G}
# SSH_KEY: public key for root (default ~/.ssh/id_ed25519.pub). SSH_KEY=none builds an image without one.
SSH_KEY=${SSH_KEY:-$HOME/.ssh/id_ed25519.pub}
if [ "$SSH_KEY" = none ]; then KEYMOUNT=""; else KEYMOUNT="-v $SSH_KEY:/sshkey.pub:ro"; fi
PKGS="base-voidstrap glibc-locales eudev dbus elogind polkit NetworkManager
 openssh chrony busybox dnsmasq socklog-void lxc greetd
 libhybris halium-wrappers droidian-apex-manager halium-config android-system-gsi-34
 phosh-hybris phoc-hybris stevia feedbackd callaudiod phosh-mobile-settings phrog bluebinder whyred-camera hadess-sensorfw-proxy
 pulseaudio pulseaudio-modules-droid
 gnome-session gnome-settings-daemon gsettings-desktop-schemas
 adwaita-icon-theme cantarell-fonts dejavu-fonts-ttf
 xdg-desktop-portal-gtk upower iio-sensor-proxy gnome-console
 gnome-control-center nautilus gnome-software flatpak gnome-disk-utility
 file-roller gnome-keyring xdg-user-dirs gnome-calculator gnome-clocks
 gnome-contacts gnome-calendar gnome-weather gnome-maps gnome-text-editor
 loupe showtime decibels evince epiphany gnome-backgrounds sound-theme-freedesktop"

mkdir -p "$ROOT/build/rootfs"
docker run --rm --privileged \
  -v "$ROOT/src/void-packages/hostdir/binpkgs:/repo:ro" \
  -v "$ROOT/build:/build" \
  -v "$ROOT/build/xbps-cache:/var/cache/xbps" \
  -v "$ROOT/rootfs-overlay:/overlay:ro" \
  $KEYMOUNT \
  -e PKGS="$PKGS" -e SIZE="$SIZE" -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
  whyred-void-build sh -ec '
R=/build/rootfs/tree
rm -rf "$R" && mkdir -p "$R/var/db/xbps/keys"
cp -a /var/db/xbps/keys/. "$R/var/db/xbps/keys/"

# Foreign arch: xbps unpacks only, configuration runs on first boot
XBPS_ARCH=aarch64 xbps-install -S -y -U -r "$R" \
  -R /repo -R /repo/nonfree \
  -R https://repo-default.voidlinux.org/current/aarch64 \
  $PKGS

# Device overlay, mount points and kernel modules
# The overlay is owned by the host user; uid 1000 on the phone is the Android system user
tar -C /overlay --owner=0 --group=0 -cf - . | tar -C "$R" -xpf -
mkdir -p "$R/android" "$R/userdata" "$R/vendor" "$R/apex" "$R/mnt/vendor/persist" \
  "$R/var/lib/lxc/android/rootfs"
cp -a /build/modules/lib/modules "$R/usr/lib/"
# Built as the host user; uid 1000 on the phone is the Android system user
chown -R root:root "$R/usr/lib/modules"

# Halium layout: Android libraries are looked up under /system
ln -sfn /android/system "$R/system"

echo whyred > "$R/etc/hostname"
sed -i "s/^#en_US.UTF-8/en_US.UTF-8/" "$R/etc/default/libc-locales"
install -d -m 700 "$R/root/.ssh"
if [ -e /sshkey.pub ]; then install -m 600 /sshkey.pub "$R/root/.ssh/authorized_keys"; fi

# Services
SV="$R/etc/runit/runsvdir/default"
mkdir -p "$SV"
for s in socklog-unix nanoklogd dbus elogind polkitd NetworkManager sshd chronyd udevd \
  usb-tethering lxc-android android-hwcomposer wlan bluebinder bluetoothd sensorfwd hadess-sensorfw-proxy phosh; do
  if [ -d "$R/etc/sv/$s" ]; then ln -sf "/etc/sv/$s" "$SV/$s"; else echo "W: no service $s"; fi
done

# Pack as ext4 image, keeping ownership
rm -f /build/rootfs/rootfs.img
# orphan_file needs kernel 5.15+, the phone runs 4.19
mke2fs -q -t ext4 -O ^orphan_file -L whyred-void -d "$R" /build/rootfs/rootfs.img "$SIZE"
chown "$HOST_UID:$HOST_GID" /build/rootfs/rootfs.img
du -sh "$R" /build/rootfs/rootfs.img
'
