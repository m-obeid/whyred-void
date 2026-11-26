FROM ghcr.io/void-linux/void-glibc-full:latest
RUN xbps-install -Syu xbps && xbps-install -Syu && \
    xbps-install -y bash git curl ca-certificates qemu-user-aarch64 e2fsprogs && \
    xbps-remove -Oo -y
WORKDIR /void-packages
