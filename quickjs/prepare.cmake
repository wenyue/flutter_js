# Prepare the same pinned bridge and engine for both desktop build targets.
include(FetchContent)
FetchContent_Declare(quickjs_bridge
  URL https://codeload.github.com/abner/quickjs-c-bridge/tar.gz/7204d9bf1afbe0550d51d7decdcce398b2c22e1a
  URL_HASH SHA256=42ac9ba20a994e5778443af6bb9216e648ee3fdd1d67860ca06570205e58ed38
)
FetchContent_MakeAvailable(quickjs_bridge)
set(bridge_dir "${quickjs_bridge_SOURCE_DIR}/cxx")
set(engine_dir "${bridge_dir}/quickjs")
file(STRINGS "${engine_dir}/VERSION" quickjs_version)

# Patch only build copies. Fail at configure time if the upstream source
# changes so an ABI fix cannot silently disappear.
function(replace_required source before after)
  string(FIND "${${source}}" "${before}" position)
  if(position EQUAL -1)
    message(FATAL_ERROR "Unexpected QuickJS ${source} source. Missing '${before}'")
  endif()
  string(REPLACE "${before}" "${after}" result "${${source}}")
  set(${source} "${result}" PARENT_SCOPE)
endfunction()

file(READ "${bridge_dir}/libfastdev_quickjs_runtime.cpp" bridge)
if(WIN32)
  replace_required(bridge "#ifdef _MSC_VER" "#ifdef _WIN32")
endif()
# Match ffi.dart. This bridge accepts the timeout argument but leaves
# interruption policy to callers of JS_SetInterruptHandler.
replace_required(bridge "jsNewRuntime(JSChannel channel)"
  "jsNewRuntime(JSChannel channel, int64_t)")
replace_required(bridge "JSClassID QJSClassId = 0;\n        JS_NewClassID(&QJSClassId);"
  "JSClassID QJSClassId = AllocateClassId(name);")
file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/bridge.cpp"
  CONTENT "#include \"class_id.h\"\n${bridge}")

# Use integer values for stack addresses and the invalid class ID.
file(READ "${engine_dir}/quickjs.c" engine)
replace_required(engine "return _AddressOfReturnAddress();"
  "return (uintptr_t)_AddressOfReturnAddress();")
replace_required(engine "return __builtin_frame_address(0);"
  "return (uintptr_t)__builtin_frame_address(0);")
replace_required(engine "return NULL;\n    p = JS_VALUE_GET_OBJ(obj);\n    return p->class_id;"
  "return 0;\n    p = JS_VALUE_GET_OBJ(obj);\n    return p->class_id;")
file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/quickjs.c" CONTENT "${engine}")
