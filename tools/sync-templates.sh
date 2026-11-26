#!/bin/sh
# Copy our templates (and subpackage symlinks) and shlibs entries into void-packages
ROOT=$(cd "$(dirname "$0")/.." && pwd)
VP="$ROOT/src/void-packages"
for d in "$ROOT"/void-templates/*; do
	n=$(basename "$d")
	rm -rf "$VP/srcpkgs/$n"
	cp -a "$d" "$VP/srcpkgs/$n"
done
git -C "$VP" checkout -q common/shlibs
cat "$ROOT/void-templates.shlibs" >> "$VP/common/shlibs"
