#!/usr/bin/env python3
# Run commands in the initramfs rescue telnet shell (no telnet client needed)
import re
import socket
import sys
import time

host, iface, cmd = sys.argv[1], sys.argv[2], sys.argv[3]
addr = socket.getaddrinfo(f"{host}%{iface}", 23, socket.AF_INET6, socket.SOCK_STREAM)[0][4]
s = socket.socket(socket.AF_INET6, socket.SOCK_STREAM)
s.settimeout(5)
s.connect(addr)
time.sleep(1)
s.recv(4096)
marker = "__RESCUE_DONE__"
# Split the marker so the shell's echo of the command line does not contain it
s.sendall((cmd + '; echo __RESCUE_""DONE__\n').encode())
out = b""
deadline = time.time() + float(sys.argv[4] if len(sys.argv) > 4 else 30)
while time.time() < deadline and marker.encode() + b"\r\n" not in out and marker.encode() + b"\n" not in out:
    try:
        chunk = s.recv(65536)
    except socket.timeout:
        continue
    if not chunk:
        break
    out += chunk
text = re.sub(rb"\xff[\xfb-\xfe].|\xff\xfa.*?\xff\xf0", b"", out, flags=re.S).decode(errors="replace")
lines = text.replace("\r", "").split("\n")
print("\n".join(l for l in lines[1:] if marker not in l and not l.startswith("/ # ")))
