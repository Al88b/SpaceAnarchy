#ifndef DATAPATH_H
#define DATAPATH_H

// Finds the game's artwork and sound files.
//
// Every file is named relative to the data directory, for example
// dataPath("images/player.png"). The data directory is searched in this order:
//   1. $SPACEANARCHY_DATA, if it is set
//   2. the directory chosen by ./configure (SPACEANARCHY_DATADIR), where
//      "make install" puts the files
//   3. ./data, so the game also runs straight from the source tree after "make"

#include <string>
#include <stdlib.h>
#include <sys/stat.h>

#ifndef SPACEANARCHY_DATADIR
#define SPACEANARCHY_DATADIR "data"
#endif

static inline bool dataFileExists(const std::string &path)
{
	struct stat st;
	return stat(path.c_str(), &st) == 0;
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
