# First boot: configure packages unpacked on the build host, create users
if [ ! -e /var/lib/whyred-firstboot-done ]; then
	msg "First boot: configuring packages, this takes a few minutes..."
	xbps-reconfigure -fa >/var/log/whyred-firstboot.log 2>&1
	# Flatpak and GNOME Software need a machine id
	dbus-uuidgen --ensure=/etc/machine-id

	# Android IDs, as android-base-passwd defines them (uid 1000 is Android's system)
	while read -r name gid; do
		getent group "$name" >/dev/null || groupadd -g "$gid" "$name"
	done <<EOG
system 1000
radio 1001
android_bluetooth 1002
android_graphics 1003
android_input 1004
android_audio 1005
android_camera 1006
android_log 1007
android_compass 1008
android_wifi 1010
android_media 1013
android_sdcard_rw 1015
android_vpn 1016
android_usb 1018
android_gps 1021
android_media_rw 1023
android_mtp 1024
android_drmrpc 1026
android_nfc 1027
android_sdcard_r 1028
android_mediadrm 1031
android_audioserver 1041
android_debuggerd 1045
android_mediacodec 1046
android_cameraserver 1047
android_cache 2001
android_net_bt_admin 3001
android_net_bt 3002
android_inet 3003
android_inet_raw 3004
android_inet_admin 3005
android_readproc 3009
android_wakelock 3010
android_uhid 3011
android_misc 9998
EOG
	getent passwd system >/dev/null || useradd -r -u 1000 -g system -d /usr/sbin -s /usr/bin/nologin system
	getent passwd radio >/dev/null || useradd -r -u 1001 -g radio -d /usr/sbin -s /usr/bin/nologin radio

	if ! getent passwd phone >/dev/null; then
		groups=""
		for g in wheel audio video input plugdev network users system radio \
			android_graphics android_input android_audio android_net_bt_admin \
			android_net_bt android_inet android_inet_raw android_inet_admin; do
			getent group "$g" >/dev/null && groups="${groups:+$groups,}$g"
		done
		groupadd -g 32011 phone
		useradd -m -u 32011 -g phone -s /bin/bash -G "$groups" phone
		# Void points chpasswd at pam_permit, which writes nothing, so use passwd
		printf "1234\n1234\n" | passwd phone >/dev/null
		if [ -e /root/.ssh/authorized_keys ]; then
			install -d -m 700 -o phone -g phone /home/phone/.ssh
			install -m 600 -o phone -g phone /root/.ssh/authorized_keys /home/phone/.ssh/authorized_keys
		fi
	fi

	# The phrog greeter runs its own phoc on the hwcomposer
	if getent passwd _greeter >/dev/null; then
		for g in system input android_graphics android_input; do
			getent group "$g" >/dev/null && usermod -aG "$g" _greeter
		done
	fi

	touch /var/lib/whyred-firstboot-done
	msg "First boot configuration done"
fi
