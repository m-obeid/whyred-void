# Mount Android partitions (vendor, persist, firmware) before services start
if [ -x /usr/lib/lxc-android/mount-android ]; then
	msg "Mounting Android partitions..."
	mkdir -p /dev/net
	[ -e /dev/net/tun ] || mknod -m 0600 /dev/net/tun c 10 200
	/usr/lib/lxc-android/mount-android >/run/mount-android.log 2>&1 || \
		msg_warn "mount-android failed, see /run/mount-android.log"
fi

# APEX loop mounts sometimes fail with EAGAIN while udev still probes the loop device;
# a missing com.android.runtime leaves libhybris without bionic, so retry stragglers
for try in 1 2 3 4 5; do
	missing=""
	for apex in /android/system/apex/*.apex; do
		[ -e "$apex" ] || continue
		name=$(basename "$apex" .apex)
		[ -d "/apex/$name" ] || missing="$missing $apex"
	done
	[ -z "$missing" ] && break
	sleep 1
	droidian-apex mount $missing >>/run/mount-android.log 2>&1
done

# API 34: vndservicemanager preloads the selinux stub from the Halium system image
if [ -e /usr/lib/droid-vendor-overlay/lib64/libselinux_stubs.so ]; then
	mount -o bind /android/system/lib64/libselinux_stubs.so \
		/var/lib/lxc/android/rootfs/vendor/lib64/libselinux_stubs.so
fi
