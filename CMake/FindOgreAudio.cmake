find_path(OgreAudio_INCLUDE_DIR
	NAMES OgreOggSound.h PATH_SUFFIXES "OGRE/OggSound"
)

string(TOLOWER ${CMAKE_BUILD_TYPE} CMAKE_BUILD_TYPE_LOWER)
if (CMAKE_BUILD_TYPE_LOWER STREQUAL "debug")
    set(OGRE_POSTFIX "_d")
endif ()


find_library(OgreAudio_OgreOggSound_LIBRARY
	NAMES OgreOggSound${OGRE_POSTFIX}
)

find_library(OgreAudio_stb_vorbis_LIBRARY
	NAMES stb_vorbis${OGRE_POSTFIX}
)

find_library(OgreAudio_mojoal_LIBRARY
	NAMES mojoal${OGRE_POSTFIX}
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(OgreAudio
	REQUIRED_VARS
		OgreAudio_INCLUDE_DIR
		OgreAudio_OgreOggSound_LIBRARY
		OgreAudio_stb_vorbis_LIBRARY
)

if(OgreAudio_FOUND)
	set(OgreAudio_INCLUDE_DIRS "${OgreAudio_INCLUDE_DIR}")
	set(OgreAudio_LIBRARIES
		"${OgreAudio_OgreOggSound_LIBRARY}"
		"${OgreAudio_stb_vorbis_LIBRARY}"
	)
	if(OgreAudio_mojoal_LIBRARY)
		list(APPEND OgreAudio_LIBRARIES "${OgreAudio_mojoal_LIBRARY}")
	endif()
endif()

mark_as_advanced(
	OgreAudio_INCLUDE_DIR
	OgreAudio_OgreOggSound_LIBRARY
	OgreAudio_stb_vorbis_LIBRARY
	OgreAudio_mojoal_LIBRARY
)
