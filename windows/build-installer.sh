#!/bin/sh
#
# Builds the Windows version of Space Anarchy and its installer.
#
# Run this from an MSYS2 "UCRT64" shell (https://www.msys2.org) after
# installing the tools and libraries once:
#
#   pacman -S --needed make zip mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-pkgconf \
#       mingw-w64-ucrt-x86_64-SDL2 mingw-w64-ucrt-x86_64-SDL2_image \
#       mingw-w64-ucrt-x86_64-SDL2_mixer
#
# and NSIS from https://nsis.sourceforge.io (the normal Windows installer).
#
# Then, from the top of the source tree:
#
#   windows/build-installer.sh
#
# It produces, in dist/:
#   SpaceAnarchy-Setup-VERSION.exe   the installer
#   SpaceAnarchy-VERSION-portable.zip  the same game as a zip that runs anywhere
#   SpaceAnarchy/                    the unpacked game folder
#
# Set VERSION in the environment to stamp a version number (default 1.0.0).

set -e

cd "$(dirname "$0")/.."
VERSION=${VERSION:-1.0.0}
DIST=dist/SpaceAnarchy

echo "==> Building spaceanarchy.exe"
[ -f config.mk ] || ./configure
make

echo "==> Collecting the game into $DIST"
rm -rf dist
mkdir -p "$DIST"
cp spaceanarchy.exe "$DIST/"
cp -r data "$DIST/data"

# Copy every DLL the game needs from the MSYS2 environment. ldd lists the
# libraries the program links to; SDL_mixer and SDL_image can also load codec
# libraries at run time, so those are copied too if present, and then the
# DLLs those need, until nothing new turns up.
prefix=${MINGW_PREFIX:-/ucrt64}
bindir="$prefix/bin"

copy_deps()
{
	ldd "$1" 2>/dev/null | awk '{print $3}' | grep -i "^$prefix/" | while read -r dll; do
		name=$(basename "$dll")
		if [ ! -f "$DIST/$name" ]; then
			cp "$dll" "$DIST/"
			echo "    $name"
			copy_deps "$DIST/$name"
		fi
	done
}

copy_deps "$DIST/spaceanarchy.exe"
for extra in libogg-0.dll libvorbis-0.dll libvorbisfile-3.dll \
             libmpg123-0.dll libopus-0.dll libopusfile-0.dll \
             libpng16-16.dll zlib1.dll; do
	if [ -f "$bindir/$extra" ] && [ ! -f "$DIST/$extra" ]; then
		cp "$bindir/$extra" "$DIST/"
		echo "    $extra"
		copy_deps "$DIST/$extra"
	fi
done

echo "==> Making the portable zip"
if command -v zip >/dev/null 2>&1; then
	(cd dist && zip -qr "SpaceAnarchy-$VERSION-portable.zip" SpaceAnarchy)
else
	echo "    zip not found, skipping (pacman -S zip)"
fi

echo "==> Making the installer"
MAKENSIS=
if command -v makensis >/dev/null 2>&1; then
	MAKENSIS=makensis
else
	for d in "/c/Program Files (x86)/NSIS" "/c/Program Files/NSIS"; do
		if [ -x "$d/makensis.exe" ]; then MAKENSIS="$d/makensis.exe"; break; fi
	done
fi
if [ -z "$MAKENSIS" ]; then
	echo "makensis not found: install NSIS from https://nsis.sourceforge.io" >&2
	exit 1
fi
"$MAKENSIS" -V2 -DVERSION="$VERSION" windows/installer.nsi

echo ""
echo "Done:"
ls -l dist
