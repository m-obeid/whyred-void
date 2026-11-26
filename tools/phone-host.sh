#!/bin/sh
# Print the phone's reachable address: USB networking first, then Wi-Fi
# Set PHONE_WIFI_IP to also try the phone on Wi-Fi
for h in 10.15.19.82 ${PHONE_WIFI_IP:-}; do
	timeout 3 bash -c "echo > /dev/tcp/$h/22" 2>/dev/null && { echo "$h"; exit 0; }
done
echo "phone not reachable over USB or Wi-Fi" >&2
exit 1
