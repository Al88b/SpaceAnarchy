#!/bin/sh
#
# Builds Space Anarchy.app and, optionally, the macOS installer disk image.
#
# Needs the Xcode command line tools and Homebrew, plus, once:
#
#   xcode-select --install
#   brew install pkg-config sdl2 sdl2_image sdl2_mixer dylibbundler
#
# Then, from the top of the source tree:
#
#   ./configure
#   make dmg          (or: make app, for just the .app)
#
# Output, in dist/:
#   Space Anarchy.app                      the game, with its libraries inside
#   SpaceAnarchy-VERSION-macOS-ARCH.dmg    the installer: open it and drag the
#                                          game into Applications
#
# Set VERSION in the environment to stamp a version number (default 1.0.0).

set -e

cd "$(dirname "$0")/.."
what=${1:-dmg}
VERSION=${VERSION:-1.0.0}
ARCH=$(uname -m)
APP="dist/Space Anarchy.app"
CONTENTS="$APP/Contents"
FRAMEWORKS="$CONTENTS/Frameworks"

if [ "$(uname -s)" != Darwin ]; then
	echo "build-app.sh must be run on macOS" >&2
	exit 1
fi
if ! command -v dylibbundler >/dev/null 2>&1; then
	echo "dylibbundler not found: brew install dylibbundler" >&2
	exit 1
fi

[ -f spaceanarchy ] || { [ -f config.mk ] || ./configure; make; }

echo "==> Making $APP"
rm -rf "$APP"
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources" "$FRAMEWORKS"
cp spaceanarchy "$CONTENTS/MacOS/spaceanarchy"
cp -R data "$CONTENTS/Resources/data"
cp macos/spaceanarchy.icns "$CONTENTS/Resources/spaceanarchy.icns"
sed "s/@VERSION@/$VERSION/g" macos/Info.plist.in > "$CONTENTS/Info.plist"
printf 'APPL????' > "$CONTENTS/PkgInfo"

echo "==> Copying the libraries the game needs into the app"
dylibbundler -of -cd -b \
	-x "$CONTENTS/MacOS/spaceanarchy" \
	-d "$FRAMEWORKS/" \
	-p @executable_path/../Frameworks/

# Homebrew's SDL2 is "sdl2-compat", which loads SDL3 while the game runs
# rather than linking to it, so the step above can't see it. Copy SDL3 in
# beside it, and the libraries SDL3 needs.
if ls "$FRAMEWORKS"/libSDL2* >/dev/null 2>&1 && ! ls "$FRAMEWORKS"/libSDL3* >/dev/null 2>&1; then
	sdl3=""
	for d in "$(brew --prefix sdl3 2>/dev/null)/lib" /opt/homebrew/lib /usr/local/lib; do
		if [ -f "$d/libSDL3.0.dylib" ]; then sdl3="$d/libSDL3.0.dylib"; break; fi
	done
	if [ -n "$sdl3" ]; then
		echo "    adding libSDL3.0.dylib"
		cp -L "$sdl3" "$FRAMEWORKS/libSDL3.0.dylib"
		chmod u+w "$FRAMEWORKS/libSDL3.0.dylib"
		install_name_tool -id @executable_path/../Frameworks/libSDL3.0.dylib "$FRAMEWORKS/libSDL3.0.dylib"
		dylibbundler -of -cd -b \
			-x "$FRAMEWORKS/libSDL3.0.dylib" \
			-d "$FRAMEWORKS/" \
			-p @executable_path/../Frameworks/
		# sdl2-compat asks for SDL3 as "libSDL3.dylib"
		ln -sf libSDL3.0.dylib "$FRAMEWORKS/libSDL3.dylib"
		echo "    sdl2-compat looks for: $(strings "$FRAMEWORKS"/libSDL2-2.0.0.dylib | grep -i 'sdl3\.' | grep -v ' ' | sort -u | tr '\n' ' ')"
		echo "    sdl2-compat search paths: $(otool -l "$FRAMEWORKS"/libSDL2-2.0.0.dylib | awk '/LC_RPATH/{getline;getline;print $2}' | tr '\n' ' ')"
	fi
fi

echo "==> Checking nothing still points outside the app"
bad=0
for f in "$CONTENTS/MacOS/spaceanarchy" "$FRAMEWORKS"/*.dylib; do
	[ -L "$f" ] && continue
	if otool -L "$f" | tail -n +2 | grep -E "/(opt/homebrew|usr/local)/"; then
		echo "    ^ in $(basename "$f")" >&2
		bad=1
	fi
done
[ "$bad" = 0 ] || { echo "Some libraries were not bundled" >&2; exit 1; }

# Changing the libraries breaks their signatures, and Apple Silicon Macs
# refuse to run unsigned code, so sign everything again ("ad hoc", with no
# developer certificate)
echo "==> Signing (ad hoc)"
for f in "$FRAMEWORKS"/*.dylib; do
	[ -L "$f" ] && continue
	codesign --force --sign - "$f"
done
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

if [ "$what" = app ]; then
	echo ""
	echo "Done: $APP"
	exit 0
fi

DMG="dist/SpaceAnarchy-$VERSION-macOS-$ARCH.dmg"
echo "==> Making $DMG"
stage=dist/dmg-stage
rm -rf "$stage" "$DMG"
mkdir -p "$stage"
cp -R "$APP" "$stage/"
ln -s /Applications "$stage/Applications"
hdiutil create -volname "Space Anarchy" -srcfolder "$stage" -ov -format UDZO "$DMG" >/dev/null
rm -rf "$stage"

echo ""
echo "Done:"
ls -l dist
