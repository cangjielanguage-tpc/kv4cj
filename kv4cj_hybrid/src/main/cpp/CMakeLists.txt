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
# Rewritten for kv4cj by Piao GuanYu, 2026-07-04:
#   - Simplified to OpenHarmony (OHOS) platform only
#   - Added libmmkv_core.so C API target with visibility control
#   - Removed all non-OHOS platform branches
#

cmake_minimum_required(VERSION 3.10.0)
project(kv4cj)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

if(DEFINED PACKAGE_FIND_FILE)
    include(${PACKAGE_FIND_FILE})
endif()

# ── MMKV Core static library (all symbols hidden) ──────────────────

add_subdirectory(Core core)

# Suppress Core's internal C++ visibility so nothing leaks
target_compile_definitions(core PRIVATE MMKV_EXPORT=)
set_target_properties(core PROPERTIES
    C_VISIBILITY_PRESET hidden
    CXX_VISIBILITY_PRESET hidden
)

# ── MMKV C API shared library ──────────────────────────────────────

add_library(mmkv_core SHARED
    mmkv_c.h
    mmkv_c.cpp
)

set_target_properties(mmkv_core PROPERTIES
    CXX_STANDARD 20
    CXX_EXTENSIONS OFF
    POSITION_INDEPENDENT_CODE ON
    C_VISIBILITY_PRESET default
)

# 强制 -O2 覆盖 OHOS 工具链 debug 注入的 -O0（与 Core/CMakeLists.txt 同理）。
target_compile_options(mmkv_core PRIVATE -O2)

target_include_directories(mmkv_core PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}              # mmkv_c.h
    ${CMAKE_CURRENT_SOURCE_DIR}/Core/include # <MMKV/*.h>
)

target_link_libraries(mmkv_core PRIVATE
    core
    libhilog_ndk.z.so   # OHOS HiLog (required by MMKV logging)
)
