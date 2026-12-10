#!/bin/sh
# Builds the xTux AppImage from the release archive the CI builds.
#
# Usage: packaging/appimage/build-appimage.sh <xtux-VERSION-linux-x86_64.tar.gz> <output dir>
#
# Needs linuxdeploy, appimagetool and patchelf in PATH and the AppImage runtime file in $APPIMAGE_RUNTIME (the CI
# pins all of them). The version and commit come from the archive's BUILD-INFO.json.
#
# What is bundled: the launcher and the service get the libraries they link (linuxdeploy, which leaves out what
# every system must provide itself, such as glibc, fontconfig and the graphics drivers). xtux-cli only gets
# OpenSSL 3: it links WebKitGTK for the Microsoft sign-in, which uses the system's WebKitGTK 4.1, GTK and GStreamer.
# WebKitGTK starts helper programs from fixed system paths and must match the system's graphics stack, so bundling
# it is fragile; the Flatpak brings it instead.
set -eu

archive=$(realpath "$1")
out=$(realpath -m "$2")
repo=$(cd "$(dirname "$0")/../.." && pwd)
: "${APPIMAGE_RUNTIME:?path of the AppImage type 2 runtime file}"

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

mkdir "$stage/dist"
tar -C "$stage/dist" -xzf "$archive"
version=$(sed -n 's/.*"version":"\([^"]*\)".*/\1/p' "$stage/dist/BUILD-INFO.json")
test -n "$version" || { echo "no version in BUILD-INFO.json of $archive" >&2; exit 1; }

app="$stage/AppDir"
mkdir -p "$app/usr/bin" "$app/usr/lib/xtux-cli" "$app/usr/share/metainfo" "$app/usr/share/doc/xtux"
install -m 0755 "$stage/dist/xtux-launcher" "$stage/dist/xtux-service" "$app/usr/bin/"
install -m 0644 "$stage/dist/BUILD-INFO.json" "$app/"
install -m 0644 "$stage/dist/LICENSE" "$stage/dist/THIRD-PARTY-LICENSES.md" "$app/usr/share/doc/xtux/"
install -m 0644 "$repo/packaging/flatpak/io.github.tux_force.xTux.metainfo.xml" "$app/usr/share/metainfo/"
cp "$repo/crates/xtux-launcher/assets/icon-mascot.png" "$stage/io.github.tux_force.xTux.png"

linuxdeploy --appdir "$app" \
  --executable "$app/usr/bin/xtux-launcher" \
  --executable "$app/usr/bin/xtux-service" \
  --desktop-file "$repo/packaging/flatpak/io.github.tux_force.xTux.desktop" \
  --icon-file "$stage/io.github.tux_force.xTux.png" \
  --custom-apprun "$repo/packaging/appimage/AppRun"

# xtux-cli is added only now: linuxdeploy bundles the libraries of every program it finds in the AppDir. It gets
# OpenSSL 3 in a folder of its own, so it does not pick up the other bundled libraries.
install -m 0755 "$stage/dist/xtux-cli" "$app/usr/bin/"
for lib in libssl.so.3 libcrypto.so.3; do
  path=$(ldd "$app/usr/bin/xtux-cli" | awk -v lib="$lib" '$1 == lib { print $3 }')
  test -n "$path" || { echo "xtux-cli does not link $lib" >&2; exit 1; }
  install -m 0644 "$path" "$app/usr/lib/xtux-cli/"
done
patchelf --set-rpath '$ORIGIN/../lib/xtux-cli' "$app/usr/bin/xtux-cli"

mkdir -p "$out"
ARCH=x86_64 appimagetool --no-appstream --runtime-file "$APPIMAGE_RUNTIME" \
  "$app" "$out/xtux-$version-x86_64.AppImage"
ls -l "$out"
