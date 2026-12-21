# Space Anarchy

A side-scrolling space shooter written in C++ with SDL2.

## Installing

If you downloaded this folder as a zip (**Code > Download ZIP** on GitHub),
unzip it first. The installers are in the top folder:

| System | File to open |
|---|---|
| Windows 10 / 11 (64-bit) | `SpaceAnarchy-Setup.exe` |
| macOS on Apple Silicon (M1 and later) | `SpaceAnarchy-macos-arm64.dmg` |
| Linux | none: build it from this folder (see below; it takes a minute) |

Both installers are rebuilt automatically whenever the game changes, so they
always match the code beside them. They are also on the
[Releases page](https://github.com/Al88b/sidescrollingspaceshooter/releases)
for each tagged version.

### Windows

1. Double-click `SpaceAnarchy-Setup.exe`.
2. Windows may show a blue **Windows protected your PC** box, because the
   installer isn't code-signed. Choose **More info**, then **Run anyway**.
3. Follow the installer. It puts the game in Program Files, adds it to the
   Start Menu, and can add a desktop shortcut.

To uninstall, go to **Settings > Apps > Installed apps**, find Space Anarchy,
and choose **Uninstall**.

If you'd rather not install anything, the `SpaceAnarchy-<version>-portable.zip`
on the Releases page holds the same game: unzip it anywhere and run
`spaceanarchy.exe`.

### macOS

1. Double-click `SpaceAnarchy-macos-arm64.dmg`. A window opens showing
   **Space Anarchy** and an **Applications** folder.
2. Drag **Space Anarchy** onto **Applications**. That installs it.
3. Eject the disk image (the eject button next to it in Finder's sidebar).
4. Open Space Anarchy from Launchpad or the Applications folder.

The app isn't signed with an Apple developer certificate, so the first time
you open it macOS says it can't verify it. Choose **Done**, then go to
**System Settings > Privacy & Security**, scroll down, and choose
**Open Anyway** next to the Space Anarchy message. You only need to do this
once. (Or, in Terminal:
`xattr -dr com.apple.quarantine "/Applications/Space Anarchy.app"`.)

To uninstall, drag Space Anarchy from Applications to the Bin.

The disk image is for Apple Silicon Macs. Intel Macs aren't built
automatically, because Homebrew no longer has ready-built libraries for them;
follow [Building the macOS version yourself](#building-the-macos-version-yourself)
on an Intel Mac to make one.

### Linux

First install a C++ compiler and the SDL2 development libraries:

| Distribution | Command |
|---|---|
| Debian / Ubuntu / Mint | `sudo apt install g++ make pkg-config libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev` |
| Fedora | `sudo dnf install gcc-c++ make pkgconf-pkg-config SDL2-devel SDL2_image-devel SDL2_mixer-devel` |
| Arch | `sudo pacman -S gcc make pkgconf sdl2 sdl2_image sdl2_mixer` |

Then open a terminal in this folder and run:

```
./configure
make
sudo make install
```

Type `spaceanarchy` to play. The game also appears in your desktop's
application menu under Games. To uninstall, run `sudo make uninstall` from
this folder.

`./configure --help` lists the options. The useful ones:

- `--prefix=DIR` installs somewhere other than `/usr/local`. For example
  `./configure --prefix=$HOME/.local` installs just for you, with no `sudo`.
- `--enable-debug` builds with debug symbols and AddressSanitizer.

Other make targets:

- `make run` plays the game straight from this folder without installing it
- `make clean` deletes the built program; `make distclean` also removes the
  settings written by `./configure`

## Controls

Arrow keys to move, Left Ctrl to fire. A joypad also works: left stick or
D-pad to move, A / Cross or the right trigger to fire.

## Building the installers yourself

You only need this to change the game or the installers. GitHub Actions
builds both installers on every push and commits them to the branch.

### Building the Windows version yourself

1. Install [MSYS2](https://www.msys2.org) and open the **MSYS2 UCRT64** shell.
2. Install the compiler and SDL2:

   ```
   pacman -S --needed make zip mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-pkgconf \
       mingw-w64-ucrt-x86_64-SDL2 mingw-w64-ucrt-x86_64-SDL2_image \
       mingw-w64-ucrt-x86_64-SDL2_mixer
   ```

3. Install [NSIS](https://nsis.sourceforge.io), which makes the installer.
4. From this folder, run:

   ```
   windows/build-installer.sh
   ```

The installer, a portable zip and the unpacked game folder appear in `dist/`.
`./configure && make` on its own builds just `spaceanarchy.exe`, which
`make run` will start from this folder.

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

Push a tag such as `v1.2.0`. The **Windows installer** and **macOS installer**
workflows build `SpaceAnarchy-Setup-1.2.0.exe`, the Windows portable zip and
`SpaceAnarchy-1.2.0-macOS-arm64.dmg`, and attach them to a GitHub Release for
that tag.

## Project layout

```
SpaceAnarchy-Setup.exe        Windows installer (rebuilt by GitHub Actions)
SpaceAnarchy-macos-arm64.dmg  macOS installer (rebuilt by GitHub Actions)
configure                     checks for the compiler and SDL2, writes config.mk
Makefile                      build, install and uninstall rules
spaceanarchy.desktop.in       Linux application-menu entry (installed by make install)
src/                          C++ source files (main.cpp includes the others)
include/                      header files
data/images/                  sprites, font and background
data/sounds/                  sound effects
data/music/                   background music
windows/                      Windows icon, installer script and build script
macos/                        macOS icon, Info.plist and app/installer build script
.github/workflows/            builds the installers on GitHub Actions
```

At run time the game looks for its data in `$SPACEANARCHY_DATA` if that is
set, then in a `data` folder where SDL says the program lives (next to the
program on Windows, `Contents/Resources` inside the macOS app), then in the
directory chosen by `./configure`, then in `./data`.
