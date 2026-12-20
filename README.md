# whyred-void

**Void Linux (glibc, aarch64) with Phosh on the Redmi Note 5 Pro (`whyred`, SDM636), on Halium.**

The phone boots a LineageOS-based 4.19 kernel with the Droidian Halium initramfs. The root filesystem is a Void Linux image. Android 14 (a Droidian GSI) runs in an LXC container and provides the vendor HALs, which Linux programs reach through libhybris: GPU (EGL/GLES and hwcomposer), audio, camera, sensors, Wi-Fi and Bluetooth.

This phone also serves as the base for [ios-whyred](https://github.com/m-obeid/ios-whyred): iOS boots from RAM next to this Linux and keeps its root as a file on the same `userdata`. ios-whyred can also replace this `boot.img` with a [boot menu](https://github.com/m-obeid/ios-whyred#6-boot-menu-optional) that starts this Linux or iOS.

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

## Install a release

The [releases](https://github.com/m-obeid/whyred-void/releases) hold ready images, so you need no build:

| File | What |
| --- | --- |
| `boot.img` | Kernel and Halium initramfs |
| `userdata.simg.xz` | The Void root image inside an ext4 `userdata`, as an Android sparse image, xz compressed |
| `vendor.img.xz` | The vendor partition from the LineageOS 21 build below. Halium mounts it for the Android drivers |
| `lineage-21.0-20260913-UNOFFICIAL-whyred.zip` | The LineageOS 21 build by kveld9 the vendor image comes from (mirrored, the original is gone) |

Status of the first release (2026-12-20): built from Void's packages of that day (PulseAudio 17.0, PipeWire 1.6.12, with pulseaudio-modules-droid and the patched PipeWire rebuilt against them) and not yet flashed to a phone. The phone it comes from still runs the October 2026 packages. Report what works.

You need a whyred with an unlocked bootloader and `fastboot` on a PC. Then, from fastboot (Power + Volume Down). This erases `userdata`:

```sh
xz -d userdata.simg.xz vendor.img.xz
fastboot flash vendor vendor.img
fastboot flash userdata userdata.simg
fastboot flash boot boot.img
fastboot reboot
```

The release images carry no SSH key. The first boot creates the user `phone` with the PIN `1234`, which also works as the SSH password over USB: `ssh phone@10.15.19.82`. Add your key to `/root/.ssh/authorized_keys` with `sudo`, then change the PIN.

## Sources (not in git)

`src/`, `downloads/` and `build/` stay local. Set them up as follows:

| Path | What |
| --- | --- |
| `src/kernel-lineage-21` | [m-obeid/android_kernel_xiaomi_sdm660](https://github.com/m-obeid/android_kernel_xiaomi_sdm660), branch `lineage-21`: a snapshot of kveld9's tree at `3bb5808`, whose original repository is gone |
| `src/void-packages` | [void-linux/void-packages](https://github.com/void-linux/void-packages) at `f34aac70` |
| `downloads/lineage-21/` | `lineage-21.0-20260913-UNOFFICIAL-whyred.zip` from the release. `vendor.img` comes out of it with the commands below |
| `downloads/droidian-apt/` | Debs from the [Droidian staging repository](https://staging.repo.droidian.org) (trixie, arm64). `linux-initramfs-halium-generic` unpacked under `downloads/droidian-apt/x/linux-initramfs-halium-generic/` |

The vendor image:

```sh
cd downloads/lineage-21
unzip lineage-21.0-20260913-UNOFFICIAL-whyred.zip vendor.new.dat.br vendor.transfer.list
brotli -d vendor.new.dat.br
mkdir -p extract
python3 ../../tools/sdat2img.py vendor.transfer.list vendor.new.dat extract/vendor.img
```

The kernel build takes `tas2557_uCDSP.bin` (speaker amp firmware) from the vendor image. The Android GSI and other binaries come from Droidian at build time. None of them are in this repository.

## Build

The builds run in Docker on an x86_64 Linux PC (aarch64 through qemu-user). Plan for about 60 GB of free disk and several hours for the packages, WebKit alone takes hours.

```sh
docker build -t whyred-kernel-build docker/kernel-build
docker build -t whyred-void-build docker/void-build

tools/build-kernel.sh                    # applies kernel-patches/, builds Image.gz-dtb and modules
tools/build-bootimg.sh                   # -> build/boot.img (boot image v0, Halium initramfs)

tools/sync-templates.sh                  # copies void-templates/ into src/void-packages
for p in void-templates/*; do              # every template; xbps-src builds dependencies first
  [ -L "$p" ] || tools/xbps-src.sh -a aarch64 pkg "$(basename "$p")"
done

tools/build-rootfs.sh                    # -> build/rootfs/rootfs.img (16 GiB ext4)
tools/build-userdata.sh                  # -> build/userdata.simg (rootfs.img inside an ext4 userdata)
```

`build-rootfs.sh` puts your `~/.ssh/id_ed25519.pub` into root's `authorized_keys` (`SSH_KEY=FILE` picks another key, `SSH_KEY=none` builds without one, as the releases do). The rootfs takes Void's current packages, so after Void updates a library, the templates built against the old one need a rebuild.

## Install

From fastboot. This erases `userdata`. The phone also needs the vendor image (see above) on its `vendor` partition:

```sh
fastboot flash vendor downloads/lineage-21/extract/vendor.img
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
