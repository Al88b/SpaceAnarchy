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

## Installing on Windows

If you downloaded this folder as a zip (**Code > Download ZIP** on GitHub),
unzip it and double-click `SpaceAnarchy-Setup.exe` in the top folder. It is
rebuilt automatically whenever the game changes, so it always matches the
code next to it.

You can also download `SpaceAnarchy-Setup-<version>.exe` from the
[Releases page](https://github.com/Al88b/sidescrollingspaceshooter/releases)
(or, for any commit, from the **Windows installer** run on the Actions tab,
under Artifacts) and run it.

The installer puts the game under Program Files, adds
it to the Start Menu, can add a desktop shortcut, and registers an
uninstaller in Settings > Apps.

If you would rather not install anything, the `SpaceAnarchy-<version>-portable.zip`
from the same place holds the same game: unzip it anywhere and run
`spaceanarchy.exe`.

Windows may show a SmartScreen warning the first time, because the installer
isn't code-signed. Choose **More info**, then **Run anyway**.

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

### Publishing a release

Push a tag such as `v1.2.0`. The **Windows installer** workflow builds
`SpaceAnarchy-Setup-1.2.0.exe` and attaches it, with the portable zip, to a
GitHub Release for that tag.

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
SpaceAnarchy-Setup.exe    Windows installer (rebuilt by GitHub Actions)
windows/                  Windows icon, installer script and build script
.github/workflows/        builds the Windows installer on GitHub Actions
```

At run time the game looks for its data in `$SPACEANARCHY_DATA` if that is
set, then in a `data` folder next to the program (how the Windows version is
laid out), then in the directory chosen by `./configure`, then in `./data`.
