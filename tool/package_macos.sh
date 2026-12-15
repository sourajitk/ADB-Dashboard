#!/usr/bin/env bash
# Splits the universal release build into one zipped app per CPU type.
# Usage, from the repository root, after `flutter build macos --release`:
#   tool/package_macos.sh <version> <output folder>
# Set CODESIGN_IDENTITY to a certificate's name or SHA-1 hash to sign with it;
# without it the apps are signed ad hoc.
set -euo pipefail

version=${1:?version}
identity=${CODESIGN_IDENTITY:--}
out=${2:?output folder}
name='ADB Dashboard.app'
universal="build/macos/Build/Products/Release/$name"
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for arch in arm64 x86_64; do
  app="$work/$arch/$name"
  ditto --arch "$arch" "$universal" "$app"
  # Removing a CPU type invalidates the seal, so sign again.
  codesign --force --deep --sign "$identity" \
    --preserve-metadata=entitlements "$app"
  codesign --verify --deep --strict "$app"
  # Every program and library inside must be for this CPU type only.
  while IFS= read -r -d '' file; do
    found=$(lipo -archs "$file" 2>/dev/null) || continue
    if [[ $found != "$arch" ]]; then
      echo "$file contains: $found" >&2
      exit 1
    fi
  done < <(find "$app" -type f -print0)
  ditto -c -k --keepParent "$app" "$out/adb-dashboard-$version-macos-$arch.zip"
done
