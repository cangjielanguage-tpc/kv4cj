#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/run-all.sh — 编排：三步串联，快速失败
#
# 用法: bash scripts/run-all.sh [--no-build] [--c-lib] [--clean]
#   --no-build  跳过 build 步（使用现有产物），直接 deploy + analyze
#   --c-lib     透传给 build：C 库重建模式（改了 cpp 时用）
#   --clean     透传给 build：清理后全量构建
#
# 流程:
#   build  →  失败则停（编译错误，见 logs/build/）
#   deploy →  crash 则停（见 logs/deploy/crash_report.md）
#   analyze →  退出码透传（0=全过 / 1=有FAIL）
#
# 退出码: 0 全过 / 1 有测试 FAIL / 2 检测到 crash / 3 构建或部署失败
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
source "$LIB_DIR/env.sh"
source "$LIB_DIR/log.sh"

NO_BUILD="false"
BUILD_FLAGS=()
HAS_CLIB="false"
DEPLOY_FLAGS=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-build) NO_BUILD="true"; shift ;;
        --c-lib) BUILD_FLAGS+=("$1"); HAS_CLIB="true"; shift ;;
        --clean|--no-deps) BUILD_FLAGS+=("$1"); shift ;;
        --test) DEPLOY_FLAGS+=("--test" "$2"); shift 2 ;;
        --test=*) DEPLOY_FLAGS+=("$1"); shift ;;
        --help|-h)
            echo "用法: bash scripts/run-all.sh [--no-build] [--c-lib] [--clean] [--test ts]"
            echo "  --no-build  跳过构建，直接部署+分析"
            echo "  --c-lib     透传给 build：C 库重建（改了 cpp 时用）"
            echo "  --clean     透传给 build：清理后全量构建"
            echo "  --test ts   透传给 deploy：uitest 点按钮跳转 ArkTS 测试页并自动开跑"
            echo "              （cj/both 已随 Cangjie 套件移除，传 cj/both 等价于 ts）"
            exit 0
            ;;
        *) echo "未知参数: $1" >&2; exit 3 ;;
    esac
done

# run-all 语义=全流程，构建完必 deploy，故 --c-lib 须带 --hap 才出 HAP
# （build.sh 约定：只给 --c-lib 无 --hap 则只重建 HAR 不动 HAP）
if [ "$HAS_CLIB" == "true" ]; then
    has_hap="false"
    for f in "${BUILD_FLAGS[@]:-}"; do [ "$f" == "--hap" ] && has_hap="true"; done
    [ "$has_hap" != "true" ] && BUILD_FLAGS+=("--hap")
fi

init_log_dirs
echo ""
echo "═══════════════════════════════════════════════════════════════════"
echo "  kv4cj 全流程: build → deploy → analyze"
echo "  时间: $(now)"
echo "═══════════════════════════════════════════════════════════════════"
echo ""

# ── 步骤1: build ──
if [ "$NO_BUILD" == "true" ]; then
    echo "[$(now)] 步骤1/3: 跳过构建 (--no-build)"
else
    echo "[$(now)] 步骤1/3: 构建..."
    if ! bash "$SCRIPT_DIR/build.sh" ${BUILD_FLAGS[@]:+"${BUILD_FLAGS[@]}"}; then
        echo ""
        echo "✗ 构建失败，停止（见 logs/build/build_errors.txt）"
        exit 3
    fi
    echo "[$(now)] ✓ 构建成功"
fi
echo ""

# ── 步骤2: deploy ──
echo "[$(now)] 步骤2/3: 部署运行..."
if [ ${#DEPLOY_FLAGS[@]} -gt 0 ]; then
    bash "$SCRIPT_DIR/deploy.sh" "${DEPLOY_FLAGS[@]}"
else
    bash "$SCRIPT_DIR/deploy.sh"
fi
DR=$?
echo "[$(now)] deploy 退出码: $DR"
if [ $DR -eq 2 ]; then
    echo ""
    echo "✗ 检测到 crash，停止（见 logs/deploy/crash_report.md）"
    exit 2
elif [ $DR -eq 4 ]; then
    echo ""
    echo "✗ 超时或持续挂起（未驱动出测试结果），停止"
    exit 4
elif [ $DR -ne 0 ]; then
    echo ""
    echo "✗ 部署失败 (exit: $DR)，停止"
    exit $DR
fi
echo ""

# ── 步骤3: analyze ──
echo "[$(now)] 步骤3/3: 测试分析..."
bash "$SCRIPT_DIR/analyze.sh"
AR=$?
echo ""
echo "═══════════════════════════════════════════════════════════════════"
if [ $AR -eq 0 ]; then
    echo "  全流程完成: 全部测试通过"
else
    echo "  全流程完成: 有测试失败（见 logs/analyze/summary.md）"
fi
echo "  构建日志:   ${BUILD_LOG}"
echo "  部署日志:   ${DEPLOY_LOG}"
echo "  测试报告:   ${SUMMARY_MD}"
echo "  完成时间:   $(now)"
echo "═══════════════════════════════════════════════════════════════════"
exit $AR
