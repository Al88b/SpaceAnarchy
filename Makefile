# Makefile for Space Anarchy
#
#   ./configure        check for the compiler and SDL2 libraries
#   make               build the game
#   make install       install the game (may need sudo)
#
# Other targets: make run, make uninstall, make clean, make distclean
# On macOS: make app (builds Space Anarchy.app), make dmg (builds the installer)
# DESTDIR is supported for packaging: make install DESTDIR=/tmp/pkg

ifeq ($(wildcard config.mk),)
ifeq ($(filter clean distclean,$(MAKECMDGOALS)),)
$(error Please run ./configure first)
endif
else
include config.mk
endif

PROGRAM = spaceanarchy$(EXEEXT)

# On Windows the icon is compiled into the program with windres
ifneq ($(WINDRES),)
RESOBJ = windows/spaceanarchy.res.o
endif

# The game is built as a single translation unit: src/main.cpp #includes the
# other .cpp files, so only main.cpp is compiled, but all of them are
# dependencies.
SOURCES = $(wildcard src/*.cpp)
HEADERS = $(wildcard include/*.h)

DATA_SUBDIRS = images sounds music

INSTALL      = install
APPDIR       = $(PREFIX)/share/applications
ICONDIR      = $(PREFIX)/share/pixmaps

.PHONY: all run install uninstall clean distclean app dmg

all: $(PROGRAM)

$(PROGRAM): $(SOURCES) $(HEADERS) config.mk $(RESOBJ)
	$(CXX) $(CXXFLAGS) $(SDL_CFLAGS) -Iinclude \
		-DSPACEANARCHY_DATADIR='"$(DATADIR)"' \
		src/main.cpp $(RESOBJ) -o $@ $(LDFLAGS) $(SDL_LIBS)

windows/spaceanarchy.res.o: windows/spaceanarchy.rc windows/spaceanarchy.ico
	$(WINDRES) $< -O coff -o $@

# Play without installing: uses the files in ./data
run: $(PROGRAM)
	SPACEANARCHY_DATA="$(CURDIR)/data" ./$(PROGRAM)

install: $(PROGRAM)
	$(INSTALL) -d "$(DESTDIR)$(BINDIR)"
	$(INSTALL) -m 755 $(PROGRAM) "$(DESTDIR)$(BINDIR)/$(PROGRAM)"
	for d in $(DATA_SUBDIRS); do \
		$(INSTALL) -d "$(DESTDIR)$(DATADIR)/$$d" || exit 1; \
		for f in data/$$d/*; do \
			$(INSTALL) -m 644 "$$f" "$(DESTDIR)$(DATADIR)/$$d/" || exit 1; \
		done; \
	done
	$(INSTALL) -d "$(DESTDIR)$(APPDIR)" "$(DESTDIR)$(ICONDIR)"
	sed 's|@BINDIR@|$(BINDIR)|' spaceanarchy.desktop.in > "$(DESTDIR)$(APPDIR)/spaceanarchy.desktop"
	chmod 644 "$(DESTDIR)$(APPDIR)/spaceanarchy.desktop"
	$(INSTALL) -m 644 data/images/player.png "$(DESTDIR)$(ICONDIR)/spaceanarchy.png"
	@echo ""
	@echo "Space Anarchy is installed. Type '$(PROGRAM)' to play."

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/$(PROGRAM)"
	for d in $(DATA_SUBDIRS); do rm -rf "$(DESTDIR)$(DATADIR)/$$d"; done
	-rmdir "$(DESTDIR)$(DATADIR)" 2>/dev/null
	rm -f "$(DESTDIR)$(APPDIR)/spaceanarchy.desktop"
	rm -f "$(DESTDIR)$(ICONDIR)/spaceanarchy.png"

# macOS: a self-contained app bundle, and a disk image to install it from
app: $(PROGRAM)
	sh macos/build-app.sh app

dmg: $(PROGRAM)
	sh macos/build-app.sh dmg

clean:
	rm -f spaceanarchy spaceanarchy.exe *.o windows/*.o
	rm -rf dist

distclean: clean
	rm -f config.mk
