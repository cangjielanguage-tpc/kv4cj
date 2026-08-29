#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/deploy.sh — 步骤2：部署运行 + crash 当场诊断
#
# 用法: bash scripts/deploy.sh [--hap PATH] [--wait SECONDS] [--no-uninstall] [--test cj|ts]
#   --hap PATH       指定 HAP 路径（默认从 entry/build 查找）
#   --wait SECONDS   测试最大等待秒数（默认 60）
#   --no-uninstall   跳过卸载旧版（调试用；默认每次卸载重装）
#   --test cj|ts     指定测试目标：脚本侧 uitest 点按钮跳转测试页并自动开跑
#                    （代码侧 aboutToAppear 全空，不预埋参数路由）
#
# 流程:
#   检查设备 → 清沙箱 → 部署 HAP → faultlog 快照 → 清空 hilog
#   → 启动应用 → (可选) uitest 点按钮触发测试 → 监控完成标记/crash 签名/faultlog 新增
#   → crash: 当场诊断出 crash_report.md，退出码 2
#   → 正常: 抓取 hilog 到 logs/deploy/hilog.txt，退出码 0
#
# 日志: logs/deploy/{deploy_log,hilog,hilog_full,pid,faultlog_snapshot,faultlog,crash_report}.{txt,md}
# 退出码: 0 正常完成 / 2 检测到 crash / 3 部署失败 / 4 超时或持续挂起
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
source "$LIB_DIR/env.sh"
source "$LIB_DIR/log.sh"
source "$LIB_DIR/device.sh"
source "$LIB_DIR/hilog.sh"
source "$LIB_DIR/faultlog.sh"
source "$LIB_DIR/crash.sh"
source "$LIB_DIR/uitest.sh"

CURRENT_HAP=""
WAIT_SECONDS=60
SKIP_UNINSTALL=""
TEST_TARGET=""
MAX_RETRY=2

while [[ $# -gt 0 ]]; do
    case "$1" in
        --hap)
            [[ $# -ge 2 ]] || { echo "错误: --hap 需要一个路径参数" >&2; exit 3; }
            CURRENT_HAP="$2"; shift 2 ;;
        --hap=*) CURRENT_HAP="${1#--hap=}"; shift ;;
        --wait)
            [[ $# -ge 2 ]] || { echo "错误: --wait 需要一个秒数参数" >&2; exit 3; }
            WAIT_SECONDS="$2"; shift 2 ;;
        --wait=*) WAIT_SECONDS="${1#--wait=}"; shift ;;
        --no-uninstall) SKIP_UNINSTALL="no-uninstall"; shift ;;
        --test)
            [[ $# -ge 2 ]] || { echo "错误: --test 需要一个参数 (ts)" >&2; exit 3; }
            TEST_TARGET="$2"; shift 2 ;;
        --test=*) TEST_TARGET="${1#--test=}"; shift ;;
        --help|-h)
            echo "用法: bash scripts/deploy.sh [--hap PATH] [--wait SECONDS] [--no-uninstall] [--test ts]"
            exit 0
            ;;
        *) echo "未知参数: $1" >&2; exit 3 ;;
    esac
done

# TEST_TARGET 合法值校验（重构后仅 ArkTS 套件；cj/both 已废弃，透传为 ts）
if [ -n "$TEST_TARGET" ] && [ "$TEST_TARGET" != "ts" ] \
   && [ "$TEST_TARGET" != "cj" ] && [ "$TEST_TARGET" != "both" ]; then
    echo "错误: --test 仅支持 ts（cj/both 已随 Cangjie 套件移除，等价于 ts）" >&2
    exit 3
fi
# cj/both 归一为 ts
[ "$TEST_TARGET" == "cj" ] || [ "$TEST_TARGET" == "both" ] && TEST_TARGET="ts"

init_log_dirs
CURRENT_LOG="$DEPLOY_LOG"

echo "═══════════════════════════════════════════" > "$DEPLOY_LOG"
echo "  deploy 运行日志" >> "$DEPLOY_LOG"
echo "  时间: $(now)" >> "$DEPLOY_LOG"
echo "  项目: ${PROJECT_ROOT}" >> "$DEPLOY_LOG"
echo "═══════════════════════════════════════════" >> "$DEPLOY_LOG"

# ════ Phase 1: 检查设备 + 定位 HAP ════
log "Phase 1/3: 检查设备..."
local_device=$(check_device)
log "  已连接: ${local_device}"

if [ -z "$CURRENT_HAP" ]; then
    CURRENT_HAP="$HAP_PATH"
fi
if [ ! -f "$CURRENT_HAP" ]; then
    CURRENT_HAP=$(find "${ENTRY_DIR}/build/default/outputs" -name "*-signed.hap" 2>/dev/null | head -1 || true)
    [ -z "$CURRENT_HAP" ] && CURRENT_HAP=$(find "${ENTRY_DIR}/build/default/outputs" -name "*.hap" 2>/dev/null | head -1 || true)
fi
if [ -z "$CURRENT_HAP" ] || [ ! -f "$CURRENT_HAP" ]; then
    die "HAP 文件不存在，请先运行 build.sh"
fi
log "  HAP: ${CURRENT_HAP}"

# 卸载前先清沙箱测试残留
if [ -z "$SKIP_UNINSTALL" ]; then
    clean_sandbox
fi

# ════ Phase 2: 部署 + 启动准备 ════
log "Phase 2/3: 部署..."
deploy_hap "$CURRENT_HAP" "$SKIP_UNINSTALL"

# faultlog 快照基线（供 crash 诊断对比 + analyze 跨脚本读取）
save_faultlog_snapshot

# 清空 hilog + 启动应用
clear_hilog
APP_PID=$(start_app)

# 如果指定了测试目标，脚本侧用 uitest 点按钮驱动测试自动启动
# （代码侧 aboutToAppear 全空，不预埋参数；改由 UI 模拟触发）
#   ts（或归一后的 cj/both）：单目标，drive 后进入挂起重试监控循环
# 重构后仅 ArkTS 单套件，不再有 both 两阶段同进程复现路径。
if [ -n "$TEST_TARGET" ]; then
    log "  UI 驱动测试目标: ${TEST_TARGET}"
    if ! uitest_drive_test "$TEST_TARGET"; then
        log "  ⚠ UI 驱动失败，转交 wait_completion 兜底监控"
    fi

    # ════ Phase 3: 监控 + crash 当场诊断（挂起重试循环）════
    log "Phase 3/3: 监控测试执行..."
    log "  监控中（完成标记 + crash 签名 + faultlog 新增 + 心跳，最多${WAIT_SECONDS}s）..."
    log "  测试目标: ${TEST_TARGET}"
    log "  心跳超时阈值: ${HEARTBEAT_TIMEOUT}s，挂起重试上限: ${MAX_RETRY}"

    WAIT_RC=-1
    attempt=0
    while [ $attempt -le $MAX_RETRY ]; do
        if [ $attempt -gt 0 ]; then
            log "  ↻ 挂起重试 #${attempt}/${MAX_RETRY}：force-stop 后重启应用..."
            stop_app
            sleep 2
            clear_hilog
            APP_PID=$(start_app)
            if ! uitest_drive_test "$TEST_TARGET"; then
                log "  ⚠ 重试时 UI 驱动失败，转交 wait_completion 兜底监控"
            fi
            log "  重试中（最多${WAIT_SECONDS}s）..."
        fi

        # wait_completion 返回: 0=正常完成, 1=crash, 2=超时, 3=心跳停滞(挂起)
        # 用 set +e 包裹：函数 return 在 set -e 下会提前退出，无法被 WAIT_RC 捕获
        set +e
        wait_completion "$WAIT_SECONDS" 2 "$TEST_TARGET"
        WAIT_RC=$?
        set -e

        # 仅挂起(3)才重试；0/1/2 直接跳出
        if [ $WAIT_RC -ne 3 ]; then
            break
        fi
        if [ $attempt -eq $MAX_RETRY ]; then
            log "  ⚠ 已达重试上限 ${MAX_RETRY}，仍挂起，按超时处理"
            WAIT_RC=2
            break
        fi
        attempt=$((attempt + 1))
    done
else
    # 无 --test：老式纯监控（无 UI 驱动，等应用自行产出完成标记）
    log "Phase 3/3: 监控测试执行..."
    log "  监控中（完成标记 + crash 签名 + faultlog 新增 + 心跳，最多${WAIT_SECONDS}s）..."
    log "  心跳超时阈值: ${HEARTBEAT_TIMEOUT}s，挂起重试上限: ${MAX_RETRY}"
    WAIT_RC=-1
    attempt=0
    while [ $attempt -le $MAX_RETRY ]; do
        if [ $attempt -gt 0 ]; then
            log "  ↻ 挂起重试 #${attempt}/${MAX_RETRY}：force-stop 后重启应用..."
            stop_app
            sleep 2
            clear_hilog
            APP_PID=$(start_app)
            log "  重试中（最多${WAIT_SECONDS}s）..."
        fi
        set +e
        wait_completion "$WAIT_SECONDS" 2 ""
        WAIT_RC=$?
        set -e
        if [ $WAIT_RC -ne 3 ]; then
            break
        fi
        if [ $attempt -eq $MAX_RETRY ]; then
            log "  ⚠ 已达重试上限 ${MAX_RETRY}，仍挂起，按超时处理"
            WAIT_RC=2
            break
        fi
        attempt=$((attempt + 1))
    done
fi

# 抓取 hilog（无论成功失败都抓，供 analyze 或 crash 诊断用）
log "抓取 hilog (tag=${TAG_FILTER})..."
capture_hilog_tag "$HILOG_FILE"
log "  Hilog 已保存: ${HILOG_FILE} ($(wc -c < "$HILOG_FILE" 2>/dev/null || echo 0) bytes)"

case $WAIT_RC in
    0)
        # 正常完成
        log ""
        log "═══════════════════════════════════════════"
        log "  部署运行正常完成"
        log "  PID: ${APP_PID:-未检测到}"
        log "  ArkTS: $([ "$ARTS_DONE" == "true" ] && echo '✓' || echo '✗')"
        log "  重试次数: ${attempt}"
        log "  Hilog: ${HILOG_FILE}"
        log "═══════════════════════════════════════════"
        echo ""
        echo "═══════════════════════════════════════════"
        echo "  部署运行正常完成 (PID: ${APP_PID:-无})"
        echo "  ArkTS: $([ "$ARTS_DONE" == "true" ] && echo '✓' || echo '✗')  重试: ${attempt}"
        echo "  重试: ${attempt}  Hilog: ${HILOG_FILE}"
        echo "═══════════════════════════════════════════"
        exit 0
        ;;
    1)
        # 检测到 crash —— 当场诊断（走 faultlog 库抓取真机日志）
        run_crash_diagnosis "$HILOG_FILE"
        exit 2
        ;;
    2)
        # 超时（非崩溃，但可能测试未跑完 / 持续挂起）
        log "  ⚠ 超时或持续挂起，hilog 已保存供人工排查"
        # 仍检查是否有崩溃迹象（detect_crash_signature 看 hilog 签名；new_faultlog_exists 走 faultlog 库对比基线）
        if detect_crash_signature "$HILOG_FILE" || new_faultlog_exists; then
            run_crash_diagnosis "$HILOG_FILE"
            exit 2
        fi
        echo ""
        echo "═══════════════════════════════════════════"
        echo "  ⚠ 超时（${WAIT_SECONDS}s，重试 ${attempt} 次）"
        echo "  Hilog: ${HILOG_FILE}"
        echo "═══════════════════════════════════════════"
        exit 4  # 超时/挂起：非 0 非 2，run-all 据此停止而非误判绿
        ;;
esac
