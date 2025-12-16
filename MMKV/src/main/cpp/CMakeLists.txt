# the minimum version of CMake.
cmake_minimum_required(VERSION 3.4.1)
project(mmkv4cj)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

add_subdirectory(../../../../third_party/MMKV-1.3.6/Core Core)

if(DEFINED PACKAGE_FIND_FILE)
    include(${PACKAGE_FIND_FILE})
endif()

include_directories(${NATIVERENDER_ROOT_PATH}
                    ${NATIVERENDER_ROOT_PATH}/include)

add_library(mmkv4cj SHARED native-mmkv.cpp)

set_target_properties(mmkv4cj PROPERTIES
        CXX_STANDARD 20
        CXX_EXTENSIONS OFF
        POSITION_INDEPENDENT_CODE ON
        )

#add_compile_definitions(_WIN32)

target_link_libraries(mmkv4cj PUBLIC
    libhilog_ndk.z.so
    core)