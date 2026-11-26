FROM debian:trixie
RUN apt-get update && apt-get install -y --no-install-recommends \
      bc bison flex make cpio kmod xz-utils lz4 zstd python3 git ca-certificates \
      libssl-dev libelf-dev device-tree-compiler \
      clang lld llvm gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu \
      gcc libc6-dev libc6-dev-arm64-cross \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
