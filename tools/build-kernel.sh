#!/bin/sh
# Build the whyred 4.19 Halium kernel inside the whyred-kernel-build container
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)

# Proprietary firmware built into the kernel, taken from the LineageOS vendor image
VENDOR_IMG="$ROOT/downloads/lineage-21/extract/vendor.img"
mkdir -p "$ROOT/build/firmware"
[ -s "$ROOT/build/firmware/tas2557_uCDSP.bin" ] || \
	debugfs -R "dump /firmware/tas2557_uCDSP.bin $ROOT/build/firmware/tas2557_uCDSP.bin" "$VENDOR_IMG"
# Our kernel fixes, applied once to the source tree
for p in "$ROOT"/kernel-patches/*.patch; do
	if git -C "$ROOT/src/kernel-lineage-21" apply --check "$p" 2>/dev/null; then
		git -C "$ROOT/src/kernel-lineage-21" apply "$p"
	elif ! git -C "$ROOT/src/kernel-lineage-21" apply --reverse --check "$p" 2>/dev/null; then
		echo "patch does not apply: $p"; exit 1
	fi
done

docker run --rm -u "$(id -u):$(id -g)" \
  -v "$ROOT/src/kernel-lineage-21:/src" \
  -v "$ROOT/build/kernel-out:/out" \
  -v "$ROOT/kernel-fragments:/frag:ro" \
  -v "$ROOT/build/firmware:/fw:ro" \
  -v "$ROOT/build/modules:/mods" \
  whyred-kernel-build sh -c '
set -e
M="make O=/out ARCH=arm64 CC=clang LLVM_IAS=0 CROSS_COMPILE=aarch64-linux-gnu- CLANG_TRIPLE=aarch64-linux-gnu- LOCALVERSION="
$M -s vendor/sdm660-perf_defconfig
ARCH=arm64 scripts/kconfig/merge_config.sh -m -O /out /out/.config \
  arch/arm64/configs/vendor/xiaomi/sdm660.config \
  arch/arm64/configs/vendor/xiaomi/whyred.config \
  /frag/halium.config /frag/droidian.config /frag/whyred-void.config >/dev/null
$M -s olddefconfig
$M -j"$(nproc)" Image.gz-dtb dtbs modules
rm -rf /mods/lib
$M INSTALL_MOD_PATH=/mods INSTALL_MOD_STRIP=1 modules_install >/dev/null
$M -s kernelrelease
'
