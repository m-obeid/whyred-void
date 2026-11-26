# whyred-void

**Void Linux (glibc, aarch64) with Phosh on the Redmi Note 5 Pro (`whyred`, SDM636), on Halium.**

The phone boots a LineageOS-based 4.19 kernel with the Droidian Halium initramfs. The root filesystem is a Void Linux image. Android 14 (a Droidian GSI) runs in an LXC container and provides the vendor HALs, which Linux programs reach through libhybris: GPU (EGL/GLES and hwcomposer), audio, camera, sensors, Wi-Fi and Bluetooth.

This phone also serves as the base for [ios-whyred](https://github.com/m-obeid/ios-whyred): iOS boots from RAM next to this Linux and keeps its root as a file on the same `userdata`.

> Hobby project. Flashing `userdata` erases the phone's data. Keep backups of your partitions.

## Layout

| Path | What |
| --- | --- |
| `kernel-patches/` | Backports for the 4.19 kernel that systemd-less Void userland and Flatpak need (pidfd `waitid`, `statx` mount ID, `faccessat2`, procfs fixes, sealed memfd mappings, zero `RTA_GATEWAY`) |
| `kernel-fragments/` | Halium and Droidian config fragments plus whyred options |
| `void-templates/` | xbps-src templates: libhybris, halium-wrappers, wlroots/phoc/phosh with hwcomposer, LXC Android setup (`halium-config`), the Android 14 GSI, gst-droid and cameras, sensorfw, bluebinder, pulseaudio-modules-droid, feedbackd, callaudiod, flashlightd and UI packages |
| `void-templates.shlibs` | shlibs entries for the packages above |
| `rootfs-overlay/` | Files copied into the root image: audio policy, udev rules, first-boot script |
| `rescue/` | initramfs hook for a telnet rescue shell over USB |
| `docker/` | Build containers: `kernel-build` (Debian, clang) and `void-build` (Void) |
| `tools/` | Build, flash and phone helper scripts, plus small test programs |

## Sources (not in git)

`src/`, `downloads/` and `build/` stay local. Set them up as follows:

| Path | What |
| --- | --- |
| `src/kernel-lineage-21` | [kveld9/android_kernel_xiaomi_sdm660](https://github.com/kveld9/android_kernel_xiaomi_sdm660) at `3bb580895` |
| `src/void-packages` | [void-linux/void-packages](https://github.com/void-linux/void-packages) at `d2b2a6d4` |
| `downloads/lineage-21/` | A LineageOS 21 whyred build zip. `vendor.img` is rebuilt from its `vendor.transfer.list` and `vendor.new.dat` with `tools/sdat2img.py` into `downloads/lineage-21/extract/` |
| `downloads/droidian-apt/` | Debs from the Droidian repository. `linux-initramfs-halium-generic` unpacked under `downloads/droidian-apt/x/linux-initramfs-halium-generic/` |

The kernel build takes `tas2557_uCDSP.bin` (speaker amp firmware) from the vendor image. The Android GSI and other binaries come from Droidian at build time. None of them are in this repository.

## Build

```sh
docker build -t whyred-kernel-build docker/kernel-build
docker build -t whyred-void-build docker/void-build

tools/build-kernel.sh                    # applies kernel-patches/, builds Image.gz-dtb and modules
tools/build-bootimg.sh                   # -> build/boot.img (boot image v0, Halium initramfs)

tools/sync-templates.sh                  # copies void-templates/ into src/void-packages
tools/xbps-src.sh -a aarch64 pkg NAME    # once per package in void-templates/

tools/build-rootfs.sh                    # -> build/rootfs/rootfs.img (16 GiB ext4)
tools/build-userdata.sh                  # -> build/userdata.simg (rootfs.img inside an ext4 userdata)
```

`build-rootfs.sh` puts your `~/.ssh/id_ed25519.pub` into root's `authorized_keys`.

## Install

From fastboot. This erases `userdata`:

```sh
fastboot flash userdata build/userdata.simg
fastboot flash boot build/boot.img
fastboot reboot
```

The first boot creates the user `phone` with the PIN `1234`. Change it. USB networking comes up at `10.15.19.82`: `ssh root@10.15.19.82`, or `tools/phone.sh CMD` (set `PHONE_WIFI_IP` to also try Wi-Fi).

Kernel updates: `tools/build-kernel.sh && tools/build-bootimg.sh && tools/flash-kernel.sh` installs the modules over SSH, then flashes `boot` from fastboot.

## Rescue

`tools/build-rescue.sh` builds `build/boot-rescue.img`: the same kernel with a telnet shell in the initramfs and the root image mounted. Start it with `fastboot boot build/boot-rescue.img`. Nothing gets flashed. `tools/rescue-sh.py` runs commands in that shell.

## Credits

[Droidian](https://github.com/droidian) (Halium initramfs, GSI, lxc-android, gst-droid, quirks and much of the hybris stack), [libhybris](https://github.com/libhybris/libhybris), [Halium](https://halium.org), [Void Linux](https://voidlinux.org) and void-packages, [Phosh](https://gitlab.gnome.org/World/Phosh/phosh), [phrog](https://github.com/samcday/phrog), the LineageOS whyred maintainers and the kernel tree by kveld9. Each template lists its upstream licence. Kernel patches are GPL-2.0 like the kernel.
