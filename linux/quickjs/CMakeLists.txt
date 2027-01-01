cmake_minimum_required(VERSION 3.15...3.25)
project(quickjs_c_bridge LANGUAGES C CXX)

include("${CMAKE_CURRENT_LIST_DIR}/../../quickjs/prepare.cmake")

add_library(quickjs_c_bridge_plugin SHARED
  "${CMAKE_CURRENT_BINARY_DIR}/bridge.cpp"
  "${engine_dir}/cutils.c"
  "${engine_dir}/libregexp.c"
  "${engine_dir}/libunicode.c"
  "${CMAKE_CURRENT_BINARY_DIR}/quickjs.c"
)
target_include_directories(quickjs_c_bridge_plugin PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/../../quickjs" "${bridge_dir}" "${engine_dir}")
target_compile_definitions(quickjs_c_bridge_plugin PRIVATE CONFIG_VERSION="${quickjs_version}")
target_compile_features(quickjs_c_bridge_plugin PRIVATE cxx_std_17)
set_target_properties(quickjs_c_bridge_plugin PROPERTIES CXX_VISIBILITY_PRESET hidden)

# Hosts may already have loaded MuJS, which exports the same allocator names
# with a different engine context. Bind calls inside this bridge to QuickJS
# while keeping the functions available to Dart FFI.
target_link_options(quickjs_c_bridge_plugin PRIVATE "LINKER:-Bsymbolic-functions")
