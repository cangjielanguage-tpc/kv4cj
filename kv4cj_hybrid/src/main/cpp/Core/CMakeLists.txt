#
# Tencent is pleased to support the open source community by making
# MMKV available.
#
# Copyright (C) 2019 THL A29 Limited, a Tencent company.
# All rights reserved.
#
# Licensed under the BSD 3-Clause License (the "License"); you may not use
# this file except in compliance with the License. You may obtain a copy of
# the License at
#
#       https://opensource.org/licenses/BSD-3-Clause
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

cmake_minimum_required(VERSION 3.10.0)
project(core)

# ARMv8 AES hardware acceleration (OHOS arm64-v8a)
enable_language(ASM)
IF("${OHOS_ARCH}" STREQUAL "arm64-v8a")
    SET(ASM_OPTIONS "-x assembler-with-cpp")
    SET(CMAKE_ASM_FLAGS "${CFLAGS} ${ASM_OPTIONS} -march=armv8+crypto -D__MUSL__")
ENDIF()

add_library(core
        STATIC

        MMKV.h
        MMKV.cpp
        MMKV_Android.cpp
        MMKV_IO.h
        MMKV_IO.cpp
        MMKVLog.h
        MMKVLog.cpp
        MMKVLog_Android.cpp
        CodedInputData.h
        CodedInputData.cpp
        CodedInputDataCrypt.h
        CodedInputDataCrypt.cpp
        CodedOutputData.h
        CodedOutputData.cpp
        KeyValueHolder.h
        KeyValueHolder.cpp
        PBUtility.h
        PBUtility.cpp
        MiniPBCoder.h
        MiniPBCoder.cpp
        MMBuffer.h
        MMBuffer.cpp
        InterProcessLock.h
        InterProcessLock.cpp
        InterProcessLock_Android.cpp
        MemoryFile.h
        MemoryFile.cpp
        MemoryFile_Android.cpp
        ThreadLock.h
        ThreadLock.cpp
        MMKVMetaInfo.hpp
        aes/AESCrypt.h
        aes/AESCrypt.cpp
        aes/openssl/openssl_aes.h
        aes/openssl/openssl_aes_core.cpp
        aes/openssl/openssl_aes_locl.h
        aes/openssl/openssl_cfb128.cpp
        aes/openssl/openssl_opensslconf.h
        aes/openssl/openssl_md5_dgst.cpp
        aes/openssl/openssl_md5_locl.h
        aes/openssl/openssl_md5_one.cpp
        aes/openssl/openssl_md5.h
        aes/openssl/openssl_md32_common.h
        aes/openssl/openssl_arm_arch.h
        crc32/Checksum.h
        crc32/crc32_armv8.cpp
        crc32/zlib/zconf.h
        crc32/zlib/zutil.h
        crc32/zlib/crc32.h
        crc32/zlib/crc32.cpp
        MMKVPredef.h
        )

# ARMv8 AES assembly (arm64-v8a only)
IF("${OHOS_ARCH}" STREQUAL "arm64-v8a")
    target_sources(core PRIVATE
        aes/openssl/openssl_aesv8-armx.S)
ENDIF()

target_include_directories(core PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

set_target_properties(core PROPERTIES
        CXX_STANDARD 20
        CXX_EXTENSIONS OFF
        POSITION_INDEPENDENT_CODE ON
        )

# 强制 -O2 覆盖 OHOS 工具链 debug 注入的 -O0（ohos.toolchain.cmake:195）。
# CMake flag 顺序：CMAKE_CXX_FLAGS < CMAKE_CXX_FLAGS_<CONFIG> < target_compile_options，
# 故 -O2 在 -O0 之后，后者生效。对齐上游 Tencent/MMKV 官方 -O2 构建。
target_compile_options(core PRIVATE -O2)

# OHOS uses embedded zlib (no system zlib)
target_compile_definitions(core PUBLIC MMKV_EMBED_ZLIB=1)

# Export public headers to include/MMKV/ for <MMKV/Header.h> style includes
file(MAKE_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/include/MMKV)
file(COPY
        MMKV.h
        MMKVPredef.h
        MMBuffer.h
        MiniPBCoder.h
        MMKVHandler.h
        MemoryFile.h
        MMKVLog.h
        DESTINATION ${CMAKE_CURRENT_SOURCE_DIR}/include/MMKV)

target_include_directories(core INTERFACE ${CMAKE_CURRENT_SOURCE_DIR}/include)
