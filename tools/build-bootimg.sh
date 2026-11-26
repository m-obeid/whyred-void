#!/bin/sh
# Pack our kernel with the Droidian generic Halium initramfs (header v0, LineageOS 21 offsets)
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
INITRD="$ROOT/downloads/droidian-apt/x/linux-initramfs-halium-generic/usr/lib/aarch64-linux-gnu/halium-generic-initramfs/initrd.img-halium-generic.gz"
KERNEL="$ROOT/build/kernel-out/arch/arm64/boot/Image.gz-dtb"
OUT="${OUT:-$ROOT/build/boot.img}"

# LineageOS 21 cmdline, plus Halium: kernel log on screen, rootfs.img on userdata without LVM
CMDLINE="androidboot.configfs=true androidboot.hardware=qcom androidboot.usbcontroller=a800000.dwc3 ehci-hcd.park=3 loop.max_part=7 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x37 printk.devkmsg=on sched_enable_hmp=1 sched_enable_power_aware=1 service_locator.enable=1 usbcore.autosuspend=7 user_debug=31"
CMDLINE="$CMDLINE console=tty0 fbcon=font:SUN12x22 loglevel=7 droidian.lvm.disable datapart=/dev/disk/by-partlabel/userdata"
# Extra arguments for one-off debug images, e.g. EXTRA_CMDLINE=break=bottom OUT=build/boot-debug.img
CMDLINE="$CMDLINE ${EXTRA_CMDLINE}"

mkbootimg --header_version 0 \
	--kernel "$KERNEL" --ramdisk "$INITRD" \
	--base 0x00000000 --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 \
	--second_offset 0x00000000 --tags_offset 0x00000100 --pagesize 4096 \
	--os_version 14.0.0 --os_patch_level 2026-09 \
	--cmdline "$CMDLINE" -o "$OUT"

SIZE=$(stat -c %s "$OUT")
[ "$SIZE" -le $((0x04000000)) ] || { echo "boot.img too large: $SIZE"; exit 1; }
echo "$OUT: $SIZE bytes"
