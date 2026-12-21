#ifndef DATAPATH_H
#define DATAPATH_H

// Finds the game's artwork and sound files.
//
// Every file is named relative to the data directory, for example
// dataPath("images/player.png"). The data directory is searched in this order:
//   1. $SPACEANARCHY_DATA, if it is set
//   2. a "data" folder in the folder SDL_GetBasePath() reports: next to the
//      program on Windows (wherever the installer put it), and
//      Space Anarchy.app/Contents/Resources inside the macOS app, so the app
//      works wherever the user drags it
//   3. the directory chosen by ./configure (SPACEANARCHY_DATADIR), where
//      "make install" puts the files
//   4. ./data, so the game also runs straight from the source tree after "make"

#include <string>
#include <stdlib.h>
#include <sys/stat.h>
#include <SDL2/SDL.h>

#ifndef SPACEANARCHY_DATADIR
#define SPACEANARCHY_DATADIR "data"
#endif

static inline bool dataFileExists(const std::string &path)
{
	struct stat st;
	return stat(path.c_str(), &st) == 0;
}

// The folder holding the game program, with a trailing separator,
// or "" if SDL cannot tell
static inline const std::string &programDir(void)
{
	static bool looked = false;
	static std::string dir;
	if(!looked)
	{
		looked = true;
		char *base = SDL_GetBasePath();
		if(base != NULL)
		{
			dir = base;
			SDL_free(base);
		}
	}
	return dir;
}

static inline std::string dataPath(const std::string &relative)
{
	const char *env = getenv("SPACEANARCHY_DATA");
	if(env != NULL && env[0] != '\0')
	{
		std::string p = std::string(env) + "/" + relative;
		if(dataFileExists(p))
			return p;
	}

	if(!programDir().empty())
	{
		std::string beside = programDir() + "data/" + relative;
		if(dataFileExists(beside))
			return beside;
	}

	std::string installed = std::string(SPACEANARCHY_DATADIR) + "/" + relative;
	if(dataFileExists(installed))
		return installed;

	std::string local = std::string("data/") + relative;
	if(dataFileExists(local))
		return local;

	// Not found anywhere: return the installed path so the loader's error
	// message shows where the file was expected
	return installed;
}

#endif
