#!/bin/sh
# Run void-packages' xbps-src in a Void container, as the host user
# Usage: tools/xbps-src.sh -a aarch64 pkg <name>
# XBPS_DOCKER_ARGS adds container options, such as a memory cap for large builds
ROOT=$(cd "$(dirname "$0")/.." && pwd)
# shellcheck disable=SC2086
exec docker run --rm --privileged -u "$(id -u):$(id -g)" -e HOME=/tmp $XBPS_DOCKER_ARGS \
  -v "$ROOT/src/void-packages:/void-packages" \
  whyred-void-build sh -c 'git config --global --add safe.directory /void-packages; ./xbps-src "$@"' xbps-src "$@"
