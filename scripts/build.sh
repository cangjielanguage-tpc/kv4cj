#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/build.sh — 步骤1：编译构建 + 编译错误诊断
#
# 用法:
#   bash scripts/build.sh              # 默认：HAR(一次 assembleHar) + HAP（适合没改 cpp）
#   bash scripts/build.sh --c-lib       # C 库重建：assembleHar#1 → 复制 .so → assembleHar#2
#   bash scripts/build.sh --har         # 仅 HAR：一次 assembleHar（不编 entry）
#   bash scripts/build.sh --hap         # 仅 HAP：assembleHap（需 HAR 已存在）
#   bash scripts/build.sh --c-lib --hap # 改了 cpp 的完整流程：C 库重建 + HAP
#   bash scripts/build.sh --clean       # 清理两模块 build 产物后全量构建
#   bash scripts/build.sh --no-deps     # 跳过 ohpm install（已有 oh_modules 时加速）
#
# --c-lib 与 --har 互斥（--c-lib 已含两次 assembleHar）；--hap 可与二者组合
#
# 产物:
#   kv4cj_hybrid/build/default/outputs/default/kv4cj_hybrid.har
#   kv4cj_hybrid/libs/{abi}/libmmkv_core.so（C 库复制到此，供 cjpm ffi 链接）
#   entry/build/default/outputs/default/entry-default-unsigned.hap
# 日志: logs/build/build_log.txt, logs/build/build_errors.txt（仅失败时）
# 退出码: 0 成功 / 非0 构建失败（含编译错误报告）
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
source "$LIB_DIR/env.sh"
source "$LIB_DIR/log.sh"
source "$LIB_DIR/build_diag.sh"

# ── 参数解析 ──────────────────────────────────────────────────────
DO_CLIB="false"
DO_HAR="false"
DO_HAP="false"
CLEAN="false"
NO_DEPS="false"
# 默认无 flag 时：走 har + hap（假设 cpp 未改）
DEFAULT_MODE="true"

for arg in "$@"; do
    case "$arg" in
        --c-lib)  DO_CLIB="true"; DEFAULT_MODE="false" ;;
        --har)    DO_HAR="true"; DEFAULT_MODE="false" ;;
        --hap)    DO_HAP="true"; DEFAULT_MODE="false" ;;
        --clean)  CLEAN="true" ;;
        --no-deps) NO_DEPS="true" ;;
        --help|-h)
            echo "用法: bash scripts/build.sh [--c-lib] [--har] [--hap] [--clean] [--no-deps]"
            echo "  --c-lib    C 库重建（改了 cpp 时用）：assembleHar#1 → 复制 .so → assembleHar#2"
            echo "  --har      仅构建 HAR（一次 assembleHar，不编 entry）"
            echo "  --hap      仅构建 HAP（assembleHap，需 HAR 已存在）"
            echo "  --clean    清理 build 产物后全量构建"
            echo "  --no-deps  跳过 ohpm install"
            echo "  无参       默认：HAR + HAP（假设 cpp 未改）"
            exit 0
            ;;
        *) echo "未知参数: $arg (使用 --help 查看帮助)" >&2; exit 3 ;;
    esac
done

# --c-lib 与 --har 互斥
if [ "$DO_CLIB" == "true" ] && [ "$DO_HAR" == "true" ]; then
    echo "错误: --c-lib 与 --har 互斥（--c-lib 已含两次 assembleHar）" >&2
    exit 3
fi

# 默认模式：har + hap
if [ "$DEFAULT_MODE" == "true" ]; then
    DO_HAR="true"
    DO_HAP="true"
fi
# --c-lib 模式下，默认也构建 HAP（除非只给 --c-lib 单独）
# 约定：若用户显式只给 --c-lib（无 --hap），则只做 C 库重建，不动 HAP
# 若用户给 --c-lib --hap，则 C 库重建 + HAP

init_log_dirs
CURRENT_LOG="$BUILD_LOG"

echo "═══════════════════════════════════════════" | tee "$BUILD_LOG"
echo "  kv4cj 构建日志" | tee -a "$BUILD_LOG"
echo "  时间: $(now)" | tee -a "$BUILD_LOG"
echo "  项目: ${PROJECT_ROOT}" | tee -a "$BUILD_LOG"
echo "  模式: c-lib=${DO_CLIB} har=${DO_HAR} hap=${DO_HAP} clean=${CLEAN} no-deps=${NO_DEPS}" | tee -a "$BUILD_LOG"
echo "═══════════════════════════════════════════" | tee -a "$BUILD_LOG"
echo "" | tee -a "$BUILD_LOG"

# ── Preflight ─────────────────────────────────────────────────────
echo "环境变量:" | tee -a "$BUILD_LOG"
echo "  JAVA_HOME = ${JAVA_HOME}" | tee -a "$BUILD_LOG"
echo "  DEVECO_SDK_HOME = ${DEVECO_SDK_HOME}" | tee -a "$BUILD_LOG"
echo "  DEVECO_OH_NATIVE_HOME = ${DEVECO_OH_NATIVE_HOME}" | tee -a "$BUILD_LOG"
echo "  DEVECO_CANGJIE_HOME = ${DEVECO_CANGJIE_HOME}" | tee -a "$BUILD_LOG"
echo "  NODE_EXE = ${NODE_EXE}" | tee -a "$BUILD_LOG"
echo "  HVIGOR_JS = ${HVIGOR_JS}" | tee -a "$BUILD_LOG"
echo "" | tee -a "$BUILD_LOG"

for f in "$NODE_EXE" "$HVIGOR_JS" "$OHPM_BAT"; do
    if [ ! -f "$f" ]; then
        echo "错误: 工具不存在: $f" | tee -a "$BUILD_LOG"
        exit 3
    fi
done

if [ "$NO_DEPS" == "false" ]; then
    ensure_local_properties | tee -a "$BUILD_LOG"
else
    echo "  跳过 ohpm install (--no-deps)" | tee -a "$BUILD_LOG"
fi

cd "$PROJECT_ROOT"

# 停止已有 daemon（避免缓存旧的环境配置）
"$NODE_EXE" "$HVIGOR_JS" --stop-daemon 2>/dev/null || true

# ── Clean ─────────────────────────────────────────────────────────
if [ "$CLEAN" == "true" ]; then
    echo "" | tee -a "$BUILD_LOG"
    echo "[$(now)] 清理 build 产物..." | tee -a "$BUILD_LOG"
    rm -rf "${HYBRID_DIR}/build" "${ENTRY_DIR}/build"
    echo "  已清理" | tee -a "$BUILD_LOG"
fi

# ═══════════════════════════════════════════════════════════════════
# 构建辅助：跑一次 assembleHar
# 参数: $1 = 阶段标签（如 "C 库重建 #1"）
# 返回: hvigor 退出码（0 成功）
# ═══════════════════════════════════════════════════════════════════
run_assemble_har() {
    local label="$1"
    echo "" | tee -a "$BUILD_LOG"
    echo "[$(now)] ${label}: 构建 kv4cj_hybrid HAR (assembleHar)..." | tee -a "$BUILD_LOG"
    set +e
    "$NODE_EXE" "$HVIGOR_JS" \
        --mode module \
        -p module=kv4cj_hybrid@default \
        -p product=default \
        assembleHar \
        "${HVIGOR_OPTS[@]}" \
        2>&1 | tee -a "$BUILD_LOG"
    local rc=${PIPESTATUS[0]}
    set -e
    return $rc
}

# ═══════════════════════════════════════════════════════════════════
# Phase A: HAR 构建（--c-lib 或 --har）
# ═══════════════════════════════════════════════════════════════════
BUILD_HAR="false"
[ "$DO_CLIB" == "true" ] && BUILD_HAR="true"
[ "$DO_HAR" == "true" ] && BUILD_HAR="true"

if [ "$BUILD_HAR" == "true" ]; then
    if [ "$DO_CLIB" == "true" ]; then
        # ── C 库重建模式：两次 assembleHar + 中间复制 ──
        echo "" | tee -a "$BUILD_LOG"
        echo "[$(now)] Phase A1: C 库重建 — assembleHar #1（让 CMake 编出新 .so）..." | tee -a "$BUILD_LOG"
        run_assemble_har "C 库重建 #1" || {
            rc=$?
            echo "[$(now)] assembleHar #1 失败 (exit: $rc)" | tee -a "$BUILD_LOG"
            collect_compile_errors "$BUILD_LOG"
            generate_build_errors_report
            exit $rc
        }

        # 复制 intermediates → libs（刷新 cjpm ffi 链接输入）
        echo "" | tee -a "$BUILD_LOG"
        echo "[$(now)] Phase A2: 复制 C 库 .so 到 libs（供 cjpm ffi 链接）..." | tee -a "$BUILD_LOG"
        if ! copy_native_libs; then
            echo "[$(now)] ⚠ 无 C 库 .so 可复制，检查 CMake 是否产出" | tee -a "$BUILD_LOG"
        fi

        # 第二次 assembleHar：cjpm 链接新 .so，重出 HAR
        echo "" | tee -a "$BUILD_LOG"
        echo "[$(now)] Phase A3: C 库重建 — assembleHar #2（cjpm 链接新 .so 重出 HAR）..." | tee -a "$BUILD_LOG"
        run_assemble_har "C 库重建 #2" || {
            rc=$?
            echo "[$(now)] assembleHar #2 失败 (exit: $rc)" | tee -a "$BUILD_LOG"
            collect_compile_errors "$BUILD_LOG"
            generate_build_errors_report
            exit $rc
        }
    else
        # ── --har 模式：一次 assembleHar ──
        run_assemble_har "HAR 构建" || {
            rc=$?
            echo "[$(now)] HAR 构建失败 (exit: $rc)" | tee -a "$BUILD_LOG"
            collect_compile_errors "$BUILD_LOG"
            generate_build_errors_report
            exit $rc
        }
    fi

    if [ ! -f "$HAR_PATH" ]; then
        echo "[$(now)] 错误: HAR 产物不存在: $HAR_PATH" | tee -a "$BUILD_LOG"
        exit 3
    fi
    echo "[$(now)] HAR 构建成功: $HAR_PATH ($(wc -c < "$HAR_PATH") bytes)" | tee -a "$BUILD_LOG"
fi

# 若只做 HAR（--har 或 单独 --c-lib 无 --hap），到此结束
if [ "$DO_HAP" == "false" ]; then
    echo "" | tee -a "$BUILD_LOG"
    echo "═══════════════════════════════════════════" | tee -a "$BUILD_LOG"
    echo "  构建成功! (HAR only)" | tee -a "$BUILD_LOG"
    echo "  完成时间: $(now)" | tee -a "$BUILD_LOG"
    echo "  HAR: ${HAR_PATH}" | tee -a "$BUILD_LOG"
    echo "═══════════════════════════════════════════" | tee -a "$BUILD_LOG"
    exit 0
fi

# ═══════════════════════════════════════════════════════════════════
# Phase B: 安装 kv4cj_hybrid 为 entry 依赖
# ═══════════════════════════════════════════════════════════════════
echo "" | tee -a "$BUILD_LOG"
echo "[$(now)] Phase B: 安装 kv4cj_hybrid 为 entry 依赖..." | tee -a "$BUILD_LOG"
if [ "$NO_DEPS" == "true" ]; then
    echo "  跳过 ohpm install (--no-deps)" | tee -a "$BUILD_LOG"
else
    ensure_har_dependency | tee -a "$BUILD_LOG"
fi

# ═══════════════════════════════════════════════════════════════════
# Phase C: 构建 entry HAP
# ═══════════════════════════════════════════════════════════════════
echo "" | tee -a "$BUILD_LOG"
echo "[$(now)] Phase C: 构建 entry HAP (assembleHap)..." | tee -a "$BUILD_LOG"

set +e
"$NODE_EXE" "$HVIGOR_JS" \
    --mode module \
    -p module=entry@default \
    -p product=default \
    -p requiredDeviceType=phone \
    assembleHap \
    "${HVIGOR_OPTS[@]}" \
    2>&1 | tee -a "$BUILD_LOG"
HAP_EXIT=${PIPESTATUS[0]}
set -e

if [ $HAP_EXIT -ne 0 ]; then
    echo "[$(now)] entry 构建失败 (exit: $HAP_EXIT)" | tee -a "$BUILD_LOG"
    collect_compile_errors "$BUILD_LOG"
    generate_build_errors_report
    exit $HAP_EXIT
fi

# 定位 HAP（HAP_PATH 可能未生成，从 outputs 查找）
if [ ! -f "$HAP_PATH" ]; then
    FOUND_HAP=$(find "${ENTRY_DIR}/build/default/outputs" -name "*-signed.hap" 2>/dev/null | head -1 || true)
    [ -z "$FOUND_HAP" ] && FOUND_HAP=$(find "${ENTRY_DIR}/build/default/outputs" -name "*.hap" 2>/dev/null | head -1 || true)
    if [ -n "$FOUND_HAP" ]; then
        HAP_PATH="$FOUND_HAP"
    else
        echo "[$(now)] 错误: 未找到 HAP 产物" | tee -a "$BUILD_LOG"
        exit 3
    fi
fi
echo "[$(now)] entry 构建成功: $HAP_PATH ($(wc -c < "$HAP_PATH") bytes)" | tee -a "$BUILD_LOG"

# ═══════════════════════════════════════════════════════════════════
# 完成
# ═══════════════════════════════════════════════════════════════════
echo "" | tee -a "$BUILD_LOG"
echo "═══════════════════════════════════════════" | tee -a "$BUILD_LOG"
echo "  构建成功!" | tee -a "$BUILD_LOG"
echo "  完成时间: $(now)" | tee -a "$BUILD_LOG"
echo "  HAR: ${HAR_PATH}" | tee -a "$BUILD_LOG"
echo "  HAP: ${HAP_PATH}" | tee -a "$BUILD_LOG"
echo "═══════════════════════════════════════════" | tee -a "$BUILD_LOG"

exit 0
