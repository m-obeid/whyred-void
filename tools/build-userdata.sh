#!/bin/sh
# Wrap rootfs.img in an ext4 image of the whole userdata partition, as an Android sparse image
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PART_BYTES=$((0xCD77F7E00))
mkdir -p "$ROOT/build/userdata-src"
ln -f "$ROOT/build/rootfs/rootfs.img" "$ROOT/build/userdata-src/rootfs.img"
docker run --rm -v "$ROOT/build:/build" -e BLOCKS=$((PART_BYTES / 4096)) \
  -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" whyred-void-build sh -ec '
rm -f /build/userdata.raw
# orphan_file needs kernel 5.15+, the phone runs 4.19
mke2fs -q -t ext4 -b 4096 -O ^orphan_file -L userdata -d /build/userdata-src /build/userdata.raw "$BLOCKS"
chown "$HOST_UID:$HOST_GID" /build/userdata.raw
'
img2simg "$ROOT/build/userdata.raw" "$ROOT/build/userdata.simg"
rm -f "$ROOT/build/userdata.raw"
ls -la "$ROOT/build/userdata.simg"
