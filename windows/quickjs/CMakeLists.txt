cmake_minimum_required(VERSION 3.15...3.25)
project(quickjs_c_bridge LANGUAGES C CXX)

# Flutter runners can set Profile flags before enabling C.
if(NOT CMAKE_C_FLAGS_PROFILE)
  set(CMAKE_C_FLAGS_PROFILE "${CMAKE_C_FLAGS_RELEASE}")
endif()

include("${CMAKE_CURRENT_LIST_DIR}/../../quickjs/prepare.cmake")

# The Dart bridge and the exported QuickJS controls must use the same engine.
add_library(quickjs_c_bridge SHARED
  bridge.def
  "${CMAKE_CURRENT_BINARY_DIR}/bridge.cpp"
  "${engine_dir}/cutils.c"
  "${engine_dir}/libregexp.c"
  "${engine_dir}/libunicode.c"
  "${CMAKE_CURRENT_BINARY_DIR}/quickjs.c"
)
set_target_properties(quickjs_c_bridge PROPERTIES PREFIX "")
target_include_directories(quickjs_c_bridge PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/../../quickjs" "${bridge_dir}" "${engine_dir}")
target_compile_definitions(quickjs_c_bridge PRIVATE CONFIG_VERSION="${quickjs_version}")
target_compile_features(quickjs_c_bridge PRIVATE cxx_std_17)
if(MSVC)
  target_compile_options(quickjs_c_bridge PRIVATE /utf-8)
elseif(MINGW)
  target_link_options(quickjs_c_bridge PRIVATE -static)
endif()
