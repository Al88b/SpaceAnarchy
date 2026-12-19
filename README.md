# Space Anarchy

A side-scrolling space shooter written in C++ with SDL2.

## Installing on Linux

First install a C++ compiler and the SDL2 development libraries:

| Distribution | Command |
|---|---|
| Debian / Ubuntu / Mint | `sudo apt install g++ make pkg-config libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev` |
| Fedora | `sudo dnf install gcc-c++ make pkgconf-pkg-config SDL2-devel SDL2_image-devel SDL2_mixer-devel` |
| Arch | `sudo pacman -S gcc make pkgconf sdl2 sdl2_image sdl2_mixer` |

Then, from this folder:

```
./configure
make
sudo make install
```

Type `spaceanarchy` to play. The game also appears in your desktop's
application menu under Games.

### Options

`./configure --help` lists them. The useful ones:

- `--prefix=DIR` installs somewhere other than `/usr/local`. For example
  `./configure --prefix=$HOME/.local` installs just for you, with no `sudo`.
- `--enable-debug` builds with debug symbols and AddressSanitizer.

### Other make targets

- `make run` plays the game straight from this folder without installing it
- `sudo make uninstall` removes an installed copy
- `make clean` deletes the built program; `make distclean` also removes the
  settings written by `./configure`

## Installing on macOS

Download `SpaceAnarchy-<version>-macOS-arm64.dmg` (for Apple Silicon Macs:
M1 and later) from the
[Releases page](https://github.com/Al88b/sidescrollingspaceshooter/releases)
(or, for any commit, from the **macOS installer** run on the Actions tab,
under Artifacts). Open it and drag **Space Anarchy** into **Applications**.

The app isn't signed with an Apple developer certificate, so the first time
you open it macOS will refuse. Go to **System Settings > Privacy & Security**,
scroll down, and choose **Open Anyway** next to the Space Anarchy message.
(Or, in Terminal: `xattr -dr com.apple.quarantine "/Applications/Space Anarchy.app"`.)

Intel Macs aren't built automatically, because Homebrew no longer has
ready-built libraries for them; follow the steps below on an Intel Mac to
build one (Homebrew will compile the libraries first, which takes a while).

### Building the macOS version yourself

1. Install the Xcode command line tools and [Homebrew](https://brew.sh), then
   the libraries:

   ```
   xcode-select --install
   brew install pkg-config sdl2 sdl2_image sdl2_mixer dylibbundler
   ```

2. From this folder:

   ```
   ./configure
   make dmg
   ```

`dist/` then holds `Space Anarchy.app` and the `.dmg` installer. `make app`
builds just the app. `make` and `sudo make install` also work as on Linux,
for a command-line `spaceanarchy` that uses Homebrew's libraries.

### Publishing a release

Push a tag such as `v1.2.0`. The **macOS installer** workflow builds the
disk image and attaches it to a GitHub Release for that tag.

## Controls

Arrow keys to move, Left Ctrl to fire. A joypad also works: left stick or
D-pad to move, A / Cross or the right trigger to fire.

## Project layout

```
configure                 checks for the compiler and SDL2, writes config.mk
Makefile                  build, install and uninstall rules
spaceanarchy.desktop.in   application-menu entry (installed by make install)
src/                      C++ source files (main.cpp includes the others)
include/                  header files
data/images/              sprites, font and background
data/sounds/              sound effects
data/music/               background music
macos/                    macOS icon, Info.plist and app/installer build script
.github/workflows/        builds the macOS installers on GitHub Actions
```

At run time the game looks for its data in `$SPACEANARCHY_DATA` if that is
set, then in a `data` folder where SDL says the program lives (inside the
macOS app, `Contents/Resources`), then in the directory chosen by
`./configure`, then in `./data`.
