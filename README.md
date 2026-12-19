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
```

At run time the game looks for its data in `$SPACEANARCHY_DATA` if that is
set, then in the directory chosen by `./configure`, then in `./data`.
