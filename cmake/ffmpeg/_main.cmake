# Refresh version tags before preparing the copies that run the builds.
if(BUILD_FFMPEG_SVT_AV1)
    GIT_FETCH_TAGS("third-party/FFmpeg/SVT-AV1")
endif()
if(BUILD_FFMPEG_X265)
    GIT_FETCH_TAGS("third-party/FFmpeg/x265_git")
endif()

set(FFMPEG_SOURCE_TREE "${CMAKE_CURRENT_SOURCE_DIR}/third-party/FFmpeg")
set(FFMPEG_BUILD_TREE "${CMAKE_CURRENT_BINARY_DIR}/FFmpeg")
file(COPY "${FFMPEG_SOURCE_TREE}/" DESTINATION "${FFMPEG_BUILD_TREE}"
        PATTERN ".git" EXCLUDE
        PATTERN "Vulkan-Loader/tests" EXCLUDE)  # Loader tests have filenames that can fail to copy.

# A submodule uses a .git file pointing to metadata relative to its source
# checkout. Each build copy needs its own work tree for patching and version
# discovery. Share immutable objects with the source checkout.
file(GLOB FFMPEG_SUBMODULE_GIT_MARKERS "${FFMPEG_SOURCE_TREE}/*/.git")
foreach(git_marker IN LISTS FFMPEG_SUBMODULE_GIT_MARKERS)
    get_filename_component(source_repo "${git_marker}" DIRECTORY)
    get_filename_component(name "${source_repo}" NAME)
    set(build_repo "${FFMPEG_BUILD_TREE}/${name}")
    file(REMOVE_RECURSE "${build_repo}/.git")
    execute_process(COMMAND git clone --quiet --bare --shared "${source_repo}" "${build_repo}/.git"
            COMMAND_ERROR_IS_FATAL ANY)
    execute_process(COMMAND git --git-dir "${build_repo}/.git" config core.bare false
            COMMAND_ERROR_IS_FATAL ANY)
endforeach()

set(FFMPEG_GENERATED_SRC_PATH ${CMAKE_CURRENT_BINARY_DIR}/FFmpeg/FFmpeg)
set(AVCODEC_GENERATED_SRC_PATH ${CMAKE_CURRENT_BINARY_DIR}/FFmpeg/libavcodec)

if(WIN32)
    set(BUILD_FFMPEG_LIBVA OFF)
    set(BUILD_FFMPEG_VULKAN OFF)

    # We must disable CUDA and NVENC on ARM64 until following issues is resolved
    # https://github.com/FFmpeg/FFmpeg/blob/4e5523c98597a417eb43555933b1075d18ec5f8b/configure#L7443
    if (${arch} STREQUAL "arm64")
        set(BUILD_FFMPEG_NV_CODEC_HEADERS OFF)
    endif()
elseif(APPLE)
    set(BUILD_FFMPEG_AMF OFF)
    set(BUILD_FFMPEG_MF OFF)
    set(BUILD_FFMPEG_NV_CODEC_HEADERS OFF)
    set(BUILD_FFMPEG_LIBVA OFF)
    set(BUILD_FFMPEG_VULKAN OFF)
elseif(FREEBSD)
    set(BUILD_FFMPEG_AMF OFF)
    set(BUILD_FFMPEG_MF OFF)
    if(${arch} STREQUAL "aarch64")
        set(BUILD_FFMPEG_NV_CODEC_HEADERS OFF)
    endif()
elseif(UNIX)
    set(BUILD_FFMPEG_MF OFF)
endif()

set(_original_cmake_install_prefix ${CMAKE_INSTALL_PREFIX})
set(CMAKE_INSTALL_PREFIX ${FFMPEG_INSTALL_PREFIX})

if(BUILD_FFMPEG_AMF)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/amf.cmake)
endif()

if(BUILD_FFMPEG_MF)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/mf.cmake)
endif()

if(BUILD_FFMPEG_NV_CODEC_HEADERS)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/nv_codec_headers.cmake)
endif()

if(BUILD_FFMPEG_SVT_AV1)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/svt_av1.cmake)
endif()

if(BUILD_FFMPEG_LIBVA)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/libva.cmake)
endif()

if(BUILD_FFMPEG_VULKAN)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/vulkan.cmake)
endif()

if(BUILD_FFMPEG_X264)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/x264.cmake)
endif()

if(BUILD_FFMPEG_X265)
    include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/x265.cmake)
endif()

include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/ffmpeg/ffmpeg.cmake)

set(CMAKE_INSTALL_PREFIX ${_original_cmake_install_prefix})
