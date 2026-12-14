cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: libmaxminddb (MaxMind's C reader for MaxMind DB files), vendored.
#
#  - third_party/libmaxminddb holds the release sources (include/, src/, LICENSE, NOTICE) of libmaxminddb 1.14.1,
#    https://github.com/maxmind/libmaxminddb (Apache 2.0). To update: copy include/ and src/*.c|*.h of a new release
#    over it and change LIBMAXMINDDB_VERSION below.
#  - Built as an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): the shared library on
#    desktop / Android and the static library in the iOS xcframework. (A separate static library would be left out of
#    the iOS .a: static libraries do not absorb the static libraries they link, and games would fail to link MMDB_*.)
#  - No runtime library to ship next to ours.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

set(LIBMAXMINDDB_VERSION "1.14.1")
set(MMDB_ROOT "${CMAKE_CURRENT_LIST_DIR}/libmaxminddb")

if(NOT EXISTS "${MMDB_ROOT}/include/maxminddb.h" OR NOT EXISTS "${MMDB_ROOT}/src/maxminddb.c")
  message(FATAL_ERROR "[third_party] libmaxminddb sources not found. Searched: ${MMDB_ROOT}/include/maxminddb.h, "
                      "${MMDB_ROOT}/src/maxminddb.c")
endif()

# maxminddb_config.h: how 128-bit values are stored (same checks as libmaxminddb's own CMakeLists)
include(CheckTypeSize)
check_type_size("unsigned __int128" MMDB_HAVE_UINT128 LANGUAGE C)
check_type_size("unsigned int __attribute__((mode(TI)))" MMDB_HAVE_UINT128_USING_MODE LANGUAGE C)
if(HAVE_MMDB_HAVE_UINT128)
  set(MMDB_UINT128_USING_MODE 0)
  set(MMDB_UINT128_IS_BYTE_ARRAY 0)
elseif(HAVE_MMDB_HAVE_UINT128_USING_MODE)
  set(MMDB_UINT128_USING_MODE 1)
  set(MMDB_UINT128_IS_BYTE_ARRAY 0)
else()
  set(MMDB_UINT128_USING_MODE 0)
  set(MMDB_UINT128_IS_BYTE_ARRAY 1)
endif()
set(_MMDB_GEN "${CMAKE_CURRENT_BINARY_DIR}/mmdb_generated")
configure_file("${MMDB_ROOT}/include/maxminddb_config.h.cmake.in" "${_MMDB_GEN}/maxminddb_config.h")

add_library(tp_maxminddb OBJECT "${MMDB_ROOT}/src/maxminddb.c" "${MMDB_ROOT}/src/data-pool.c")
set_target_properties(tp_maxminddb PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden)
target_include_directories(tp_maxminddb PUBLIC "${MMDB_ROOT}/include" "${_MMDB_GEN}")
target_compile_definitions(tp_maxminddb PRIVATE PACKAGE_VERSION="${LIBMAXMINDDB_VERSION}")

include(TestBigEndian)
test_big_endian(_MMDB_BIG_ENDIAN)
if(NOT _MMDB_BIG_ENDIAN)
  target_compile_definitions(tp_maxminddb PRIVATE MMDB_LITTLE_ENDIAN=1)
endif()

if(MSVC)
  target_compile_definitions(tp_maxminddb PRIVATE _CRT_SECURE_NO_WARNINGS _CRT_NONSTDC_NO_DEPRECATE)
  # third-party code: keep its warnings out of our /W4 build
  target_compile_options(tp_maxminddb PRIVATE /W1)
else()
  target_compile_options(tp_maxminddb PRIVATE -w)
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_maxminddb>)
target_include_directories(ext_third_party INTERFACE "${MMDB_ROOT}/include" "${_MMDB_GEN}")
if(WIN32)
  target_link_libraries(ext_third_party INTERFACE ws2_32)
elseif(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m)
endif()
