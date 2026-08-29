#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/env.sh — 环境变量 + 路径定义（hybrid: C + Cangjie + ArkTS 工程）
# 被 build/deploy/analyze/run-all/verify 通过 source 引用
#
# 本工程与纯 Cangjie 参考工程的差异：
#   - kv4cj_hybrid 通过 CMake 编译 C 库 libmmkv_core.so，产物落在
#     build/default/intermediates/libs/default/{abi}/，需复制到
#     kv4cj_hybrid/libs/{abi}/ 才能供 cjpm ffi 链接（见 copy_native_libs）
#   - 测试用例位于 entry 自身（不在 HAR），改测试只需重建 HAP
#   - 日志标记与参考工程一致（[CJ]/[TS]、MMKV_TEST、完成标记）
# ───────────────────────────────────────────────────────────────────

# ── DevEco 路径（Windows 风格，用于调用原生 Windows 程序）────────────
DEVECO_HOME_WIN="D:\\programming\\devecostudio\\ide\\DevEco Studio"
DEVECO_SDK_HOME="${DEVECO_HOME_WIN}\\sdk"
DEVECO_OH_NATIVE_HOME="${DEVECO_HOME_WIN}\\sdk\\default\\openharmony\\native"
DEVECO_CANGJIE_HOME="${DEVECO_HOME_WIN}\\plugins\\cangjie\\sdk\\cangjie"
NODE_EXE="${DEVECO_HOME_WIN}\\tools\\node\\node.exe"
NODE_HOME="${DEVECO_HOME_WIN}\\tools\\node"
HVIGOR_JS="${DEVECO_HOME_WIN}\\tools\\hvigor\\bin\\hvigorw.js"
HDC_EXE="${DEVECO_HOME_WIN}\\sdk\\default\\openharmony\\toolchains\\hdc.exe"
OHPM_BAT="${DEVECO_HOME_WIN}\\tools\\ohpm\\bin\\ohpm.bat"
JAVA_HOME="${DEVECO_HOME_WIN}\\jbr"
CANGJIE_BIN="${DEVECO_CANGJIE_HOME}\\compiler\\bin"
CANGJIE_TOOLS_BIN="${DEVECO_CANGJIE_HOME}\\compiler\\tools\\bin"
CANGJIE_TOOLS_LIB="${DEVECO_CANGJIE_HOME}\\compiler\\tools\\lib"
CANGJIE_RUNTIME_LIB="${DEVECO_CANGJIE_HOME}\\compiler\\runtime\\lib\\windows_x86_64_llvm"
CANGJIE_LLVM_BIN="${DEVECO_CANGJIE_HOME}\\compiler\\third_party\\llvm\\bin"

# ── 项目路径 ──────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ENTRY_DIR="${PROJECT_ROOT}/entry"
HYBRID_DIR="${PROJECT_ROOT}/kv4cj_hybrid"
LOGS_DIR="${PROJECT_ROOT}/logs"

# ── 日志子目录（按职责分目录）──────────────────────────────────────
LOGS_BUILD_DIR="${LOGS_DIR}/build"
LOGS_DEPLOY_DIR="${LOGS_DIR}/deploy"
LOGS_ANALYZE_DIR="${LOGS_DIR}/analyze"

# ── 输出文件 ──────────────────────────────────────────────────────
BUILD_LOG="${LOGS_BUILD_DIR}/build_log.txt"
BUILD_ERRORS="${LOGS_BUILD_DIR}/build_errors.txt"
DEPLOY_LOG="${LOGS_DEPLOY_DIR}/deploy_log.txt"
HILOG_FILE="${LOGS_DEPLOY_DIR}/hilog.txt"
HILOG_FULL_FILE="${LOGS_DEPLOY_DIR}/hilog_full.txt"
PID_FILE="${LOGS_DEPLOY_DIR}/pid.txt"
FAULTLOG_SNAPSHOT_FILE="${LOGS_DEPLOY_DIR}/faultlog_snapshot.txt"
FAULTLOG_FILE="${LOGS_DEPLOY_DIR}/faultlog.txt"
CRASH_REPORT="${LOGS_DEPLOY_DIR}/crash_report.md"
ANALYZE_LOG="${LOGS_ANALYZE_DIR}/analyze_log.txt"
SUMMARY_MD="${LOGS_ANALYZE_DIR}/summary.md"
SUMMARY_JSON="${LOGS_ANALYZE_DIR}/summary.json"
BASELINE_JSON="${LOGS_ANALYZE_DIR}/baseline.json"

# ── 构建产物 ──────────────────────────────────────────────────────
# C 库 .so 由 CMake 在 assembleHar 时产出，落在此处（intermediates）：
HYBRID_INTERMEDIATES_LIBS="${HYBRID_DIR}/build/default/intermediates/libs/default"
# C 库 .so 需复制到此处的 {abi}/ 子目录，供 cjpm ffi 链接 + 打进 HAR：
HYBRID_LIBS_DIR="${HYBRID_DIR}/libs"
# HAR/HAP 产物：
HAR_PATH="${HYBRID_DIR}/build/default/outputs/default/kv4cj_hybrid.har"
# HAP 产物：真机安装需要签名版（entry-default-signed.hap）；
# 模拟器放行未签名 HAP，故 unsigned.hap 兜底（无签名配置时只有它产出）。
HAP_SIGNED="${ENTRY_DIR}/build/default/outputs/default/entry-default-signed.hap"
HAP_UNSIGNED="${ENTRY_DIR}/build/default/outputs/default/entry-default-unsigned.hap"
HAP_PATH="$HAP_SIGNED"
# C 库 .so 文件名：
NATIVE_LIB_NAME="libmmkv_core.so"

# ── 应用常量 ──────────────────────────────────────────────────────
BUNDLE_NAME="com.example.kv4cj"
ABILITY_NAME="EntryAbility"
TAG_FILTER="MMKV_TEST,KV4CJ"
COMPLETION_MARKER="ArkTS测试套件执行完毕"
# CJ_* 已废弃：Cangjie 测试套件随重构移除，对外仅剩 ArkTS 套件。
# 变量保留为空，避免 hilog.sh/test_analyze.sh 引用未定义变量。
CJ_MARKER=""
ARTS_MARKER="ArkTS测试套件执行完毕"
CRASH_SIG='Signal:11|SIGSEGV|Signal:6|SIGABRT'
FAULTLOG_REMOTE="/data/log/faultlog/faultlogger"
# 心跳标记（测试侧 section() 每个分区开头打一条，稀疏判活）
CJ_HEARTBEAT=''
TS_HEARTBEAT='[TS][HEARTBEAT]'
HEARTBEAT_SIG="${TS_HEARTBEAT}"
# 心跳超时阈值（秒）：距上次心跳超过此值且未完成 → 判定挂起，触发 force-stop+重试
HEARTBEAT_TIMEOUT=20
# 应用沙箱内测试数据目录（逻辑路径，clean_sandbox 会探测物理路径）：
SANDBOX_TEST_DIRS="/data/storage/el2/base/files/mmkv_test /data/storage/el2/base/files/mmkv_test_backup /data/storage/el2/base/files/mmkv_ns"

# ── 支持的 ABI（与 build-profile.json5 的 abiFilters 一致）────────
ABIS=(arm64-v8a x86_64)

# ── 环境变量（仅本次进程，不修改任何文件）──────────────────────────
export JAVA_HOME="${JAVA_HOME}"
export DEVECO_SDK_HOME="${DEVECO_SDK_HOME}"
export DEVECO_OH_NATIVE_HOME="${DEVECO_OH_NATIVE_HOME}"
export DEVECO_CANGJIE_HOME="${DEVECO_CANGJIE_HOME}"
export NODE_HOME="${NODE_HOME}"
export PATH="${CANGJIE_TOOLS_BIN};${CANGJIE_BIN};${CANGJIE_RUNTIME_LIB};${CANGJIE_TOOLS_LIB};${CANGJIE_LLVM_BIN};${JAVA_HOME}\\bin;${NODE_HOME};${DEVECO_HOME_WIN}\\tools\\ohpm\\bin;${PATH}"

# ── 共用 hvigor 选项 ───────────────────────────────────────────────
HVIGOR_OPTS=(--analyze=normal --parallel --incremental --no-daemon)

# ── 初始化日志子目录 ──────────────────────────────────────────────
init_log_dirs() {
    mkdir -p "$LOGS_BUILD_DIR" "$LOGS_DEPLOY_DIR" "$LOGS_ANALYZE_DIR"
}

# ── 确保 local.properties ────────────────────────────────────────
ensure_local_properties() {
    local lp="$PROJECT_ROOT/local.properties"
    if [ -f "$lp" ] && grep -q "sdk.dir" "$lp" 2>/dev/null; then
        echo "  local.properties 已配置"
        return 0
    fi
    echo "  写入 local.properties (sdk.dir + nodejs.dir) ..."
    cat > "$lp" << EOF
# auto-generated by scripts/lib/env.sh
sdk.dir=${DEVECO_SDK_HOME}
nodejs.dir=${NODE_HOME}
EOF
}

# ── 确保 entry 依赖 kv4cj_hybrid ─────────────────────────────────
# entry/oh-package.json5 用 file: 指向 ../kv4cj_hybrid/build/.../kv4cj_hybrid.har
# 此函数确保 HAR 已产出 + oh_modules 已安装
ensure_har_dependency() {
    if grep -q "kv4cj_hybrid" "${ENTRY_DIR}/oh-package.json5" 2>/dev/null; then
        echo "  entry/oh-package.json5 已包含 kv4cj_hybrid 依赖"
    else
        echo "  ✗ entry/oh-package.json5 缺少 kv4cj_hybrid 依赖，需先人工声明"
        return 1
    fi
    echo "  同步模块依赖 (ohpm install --all) ..."
    (cd "$PROJECT_ROOT" && "$OHPM_BAT" install --all 2>&1) || return 1
}

# ── 复制 C 库 .so：intermediates → libs ──────────────────────────
# 作用：assembleHar#1 产出 intermediates/.so 后调用，刷新 libs/ 以供
#       assembleHar#2 让 cjpm ffi 链接到最新 C 库
# 全局依赖: HYBRID_INTERMEDIATES_LIBS / HYBRID_LIBS_DIR / ABIS / NATIVE_LIB_NAME
# 返回: 0=至少复制一个 abi; 1=无任何 .so 可复制
copy_native_libs() {
    local abi src dst copied=0
    for abi in "${ABIS[@]}"; do
        src="${HYBRID_INTERMEDIATES_LIBS}/${abi}/${NATIVE_LIB_NAME}"
        dst="${HYBRID_LIBS_DIR}/${abi}/${NATIVE_LIB_NAME}"
        if [ -f "$src" ]; then
            mkdir -p "$(dirname "$dst")"
            cp -f "$src" "$dst"
            copied=$((copied + 1))
            log "  ${abi}: ${NATIVE_LIB_NAME} 已复制到 libs ($(wc -c < "$dst") bytes)"
        else
            log "  ⚠ ${abi}: intermediates 缺少 ${NATIVE_LIB_NAME} (${src})"
        fi
    done
    if [ $copied -gt 0 ]; then return 0; else return 1; fi
}
