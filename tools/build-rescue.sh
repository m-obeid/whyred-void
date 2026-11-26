#!/bin/sh
# Build build/boot-rescue.img: our kernel plus Droidian's initramfs with the rescue/ scripts
# appended. Boot it once with "fastboot boot build/boot-rescue.img", nothing gets flashed.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
INITRD="$ROOT/downloads/droidian-apt/x/linux-initramfs-halium-generic/usr/lib/aarch64-linux-gnu/halium-generic-initramfs/initrd.img-halium-generic.gz"
(cd "$ROOT/rescue" && find scripts | cpio -o -H newc -R 0:0 --quiet | gzip -9) > "$ROOT/build/rescue-extra.cpio.gz"
cat "$INITRD" "$ROOT/build/rescue-extra.cpio.gz" > "$ROOT/build/rescue-initrd.gz"
CMDLINE=$(unpack_bootimg --boot_img "$ROOT/build/boot.img" --out "$ROOT/build/bootimg-unpacked" 2>&1 |
	sed -n 's/^command line args: //p')
mkbootimg --header_version 0 \
	--kernel "$ROOT/build/kernel-out/arch/arm64/boot/Image.gz-dtb" --ramdisk "$ROOT/build/rescue-initrd.gz" \
	--base 0x00000000 --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 \
	--second_offset 0x00000000 --tags_offset 0x00000100 --pagesize 4096 \
	--os_version 14.0.0 --os_patch_level 2026-09 \
	--cmdline "$CMDLINE" -o "$ROOT/build/boot-rescue.img"
echo "$ROOT/build/boot-rescue.img"
