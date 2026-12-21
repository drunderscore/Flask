# Builds the Source SDK's tier1 and mathlib static libraries from source.
#
# Valve's Source SDK 2013 does not ship prebuilt tier1 or mathlib libraries. Its own build generates projects for them
# with VPC, from src/tier1/tier1.vpc and src/mathlib/mathlib.vpc. These targets mirror those project files (as built
# with /define:SOURCESDK), so keep the file lists and definitions in step with them when updating the source-sdk-2013
# submodule.

set(SOURCE_SDK_SOURCE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/source-sdk-2013/src)

# Applies the compiler settings that Valve's VPC scripts (src/vpc_scripts) give to every 64-bit static library.
function(flask_configure_source_sdk_library target library_name)
    set_target_properties(${target} PROPERTIES
            OUTPUT_NAME ${library_name}
            # Valve builds with -std=c++11 on Linux and MSVC's default (C++14) on Windows.
            # For C++11, CMake passes no standard flag to MSVC, so this matches both.
            CXX_STANDARD 11
            CXX_EXTENSIONS OFF
    )

    target_include_directories(${target} PRIVATE
            ${SOURCE_SDK_SOURCE_DIR}/common
            ${SOURCE_SDK_SOURCE_DIR}/public
            ${SOURCE_SDK_SOURCE_DIR}/public/tier0
            ${SOURCE_SDK_SOURCE_DIR}/public/tier1
    )

    target_compile_definitions(${target} PRIVATE
            LIBNAME=${library_name}
            PLATFORM_64BITS
    )

    if (WIN32)
        target_compile_definitions(${target} PRIVATE
                WIN32
                WIN64
                COMPILER_MSVC
                COMPILER_MSVC64
                _DLL_EXT=.dll
                _LIB
                _MBCS
                _CRT_SECURE_NO_DEPRECATE
                _CRT_NONSTDC_NO_DEPRECATE
        )

        target_compile_options(${target} PRIVATE
                /fp:fast
                /wd4091 /wd4316 /wd4355 /wd4577 /wd5033 /wd5054 /wd5055
                $<$<COMPILE_LANGUAGE:CXX>:/Zc:__cplusplus>
        )
    else ()
        target_compile_definitions(${target} PRIVATE
                GNUC
                POSIX
                _POSIX
                COMPILER_GCC
                LINUX
                _LINUX
                _DLL_EXT=.so
                NO_HOOK_MALLOC
                VPROF_LEVEL=1
                _FILE_OFFSET_BITS=64
        )

        target_compile_options(${target} PRIVATE -march=core2)

        # Keep these symbols out of Flask's exported symbol table, so they cannot clash with the game's own copies.
        set_target_properties(${target} PROPERTIES
                C_VISIBILITY_PRESET hidden
                CXX_VISIBILITY_PRESET hidden
        )
    endif ()

    # tier0 is a prebuilt shared library from the SDK, found through Flask's link directories.
    target_link_libraries(${target} PUBLIC tier0)
endfunction()

set(SOURCE_SDK_TIER1_DIR ${SOURCE_SDK_SOURCE_DIR}/tier1)

add_library(sdk_tier1 STATIC
        ${SOURCE_SDK_TIER1_DIR}/bitbuf.cpp
        ${SOURCE_SDK_TIER1_DIR}/newbitbuf.cpp
        ${SOURCE_SDK_TIER1_DIR}/byteswap.cpp
        ${SOURCE_SDK_TIER1_DIR}/characterset.cpp
        ${SOURCE_SDK_TIER1_DIR}/checksum_crc.cpp
        ${SOURCE_SDK_TIER1_DIR}/checksum_md5.cpp
        ${SOURCE_SDK_TIER1_DIR}/checksum_sha1.cpp
        ${SOURCE_SDK_TIER1_DIR}/commandbuffer.cpp
        ${SOURCE_SDK_TIER1_DIR}/convar.cpp
        ${SOURCE_SDK_TIER1_DIR}/datamanager.cpp
        ${SOURCE_SDK_TIER1_DIR}/diff.cpp
        ${SOURCE_SDK_TIER1_DIR}/exprevaluator.cpp
        ${SOURCE_SDK_TIER1_DIR}/generichash.cpp
        ${SOURCE_SDK_TIER1_DIR}/ilocalize.cpp
        ${SOURCE_SDK_TIER1_DIR}/interface.cpp
        ${SOURCE_SDK_TIER1_DIR}/KeyValues.cpp
        ${SOURCE_SDK_TIER1_DIR}/keyvaluesjson.cpp
        ${SOURCE_SDK_TIER1_DIR}/kvpacker.cpp
        ${SOURCE_SDK_TIER1_DIR}/lzmaDecoder.cpp
        ${SOURCE_SDK_TIER1_DIR}/mempool.cpp
        ${SOURCE_SDK_TIER1_DIR}/memstack.cpp
        ${SOURCE_SDK_TIER1_DIR}/NetAdr.cpp
        ${SOURCE_SDK_TIER1_DIR}/splitstring.cpp
        ${SOURCE_SDK_TIER1_DIR}/rangecheckedvar.cpp
        ${SOURCE_SDK_TIER1_DIR}/reliabletimer.cpp
        ${SOURCE_SDK_TIER1_DIR}/stringpool.cpp
        ${SOURCE_SDK_TIER1_DIR}/strtools.cpp
        ${SOURCE_SDK_TIER1_DIR}/strtools_unicode.cpp
        ${SOURCE_SDK_TIER1_DIR}/tier1.cpp
        ${SOURCE_SDK_TIER1_DIR}/tokenreader.cpp
        ${SOURCE_SDK_TIER1_DIR}/sparsematrix.cpp
        ${SOURCE_SDK_TIER1_DIR}/uniqueid.cpp
        ${SOURCE_SDK_TIER1_DIR}/utlbuffer.cpp
        ${SOURCE_SDK_TIER1_DIR}/utlbufferutil.cpp
        ${SOURCE_SDK_TIER1_DIR}/utlstring.cpp
        ${SOURCE_SDK_TIER1_DIR}/utlsymbol.cpp
        ${SOURCE_SDK_TIER1_DIR}/utlbinaryblock.cpp
        ${SOURCE_SDK_TIER1_DIR}/snappy.cpp
        ${SOURCE_SDK_TIER1_DIR}/snappy-sinksource.cpp
        ${SOURCE_SDK_TIER1_DIR}/snappy-stubs-internal.cpp

        # LZMA decompression support for lzmaDecoder.cpp
        ${SOURCE_SDK_SOURCE_DIR}/utils/lzma/C/LzmaDec.c
)

flask_configure_source_sdk_library(sdk_tier1 tier1)
target_compile_definitions(sdk_tier1 PRIVATE TIER1_STATIC_LIB)

if (WIN32)
    target_sources(sdk_tier1 PRIVATE ${SOURCE_SDK_TIER1_DIR}/processor_detect.cpp)
    # uniqueid.cpp uses the RPC UUID functions.
    target_link_libraries(sdk_tier1 PUBLIC Rpcrt4)
else ()
    target_sources(sdk_tier1 PRIVATE
            ${SOURCE_SDK_TIER1_DIR}/processor_detect_linux.cpp
            ${SOURCE_SDK_TIER1_DIR}/qsort_s.cpp
            ${SOURCE_SDK_TIER1_DIR}/pathmatch.cpp
    )
    # interface.cpp loads modules with dlopen.
    target_link_libraries(sdk_tier1 PUBLIC ${CMAKE_DL_LIBS})
endif ()

set(SOURCE_SDK_MATHLIB_DIR ${SOURCE_SDK_SOURCE_DIR}/mathlib)

add_library(sdk_mathlib STATIC
        ${SOURCE_SDK_MATHLIB_DIR}/color_conversion.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/halton.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/lightdesc.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/mathlib_base.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/powsse.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/sparse_convolution_noise.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/sseconst.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/sse.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/ssenoise.cpp
        # Compiles to nothing on 64-bit Windows and on Linux, but is listed to match mathlib.vpc.
        ${SOURCE_SDK_MATHLIB_DIR}/3dnow.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/anorms.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/bumpvects.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/IceKey.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/imagequant.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/polyhedron.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/quantize.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/randsse.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/spherical.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/simdvectormatrix.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/vector.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/vmatrix.cpp
        ${SOURCE_SDK_MATHLIB_DIR}/almostequal.cpp
)

flask_configure_source_sdk_library(sdk_mathlib mathlib)
target_compile_definitions(sdk_mathlib PRIVATE MATHLIB_LIB)
target_include_directories(sdk_mathlib PRIVATE ${SOURCE_SDK_SOURCE_DIR}/public/mathlib)
