#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/repro_ubsan.sh — 复现 B 表现：纯 ArkTS 两轮连跑 UBSan abort
#
# 触发条件: 第一轮 218 用例累积堆达 GC 阈值 → Cangjie GC 损坏导出表
#           → 第二轮 test_synchronized 的 throw new Error 构造异常栈
#           → ArkJS ParseFunctionName 读损坏元数据 → UBSan abort (SIGABRT)
#
# deploy.sh 只驱动单轮；本脚本驱动两轮连跑（第一轮完成→回主页→第二轮）。
#
# 用法:
#   bash scripts/repro_ubsan.sh              # 默认两轮，抓崩溃证据
#   bash scripts/repro_ubsan.sh --rounds 3  # 跑三轮（通常第二轮崩）
#
# 产物: logs/deploy/repro_ubsan/
#   hilog_raw_full.txt  全量 hilog（含 native 栈 + GC 日志）
#   round1.txt / round2.txt  每轮 tag 过滤 hilog
#   repro_summary.md    复现摘要
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
source "$LIB_DIR/env.sh"
source "$LIB_DIR/log.sh"
source "$LIB_DIR/device.sh"
source "$LIB_DIR/hilog.sh"
source "$LIB_DIR/uitest.sh"

ROUNDS=2
WAIT_SECONDS="${WAIT_SECONDS:-90}"   # 每轮最长监控秒数
OUT_DIR="${LOGS_DEPLOY_DIR}/repro_ubsan"
mkdir -p "$OUT_DIR"
CURRENT_LOG="${OUT_DIR}/run.log"     # log() 依赖此变量写文件
: > "$CURRENT_LOG"                    # 清空旧日志

while [[ $# -gt 0 ]]; do
    case "$1" in
        --rounds) ROUNDS="$2"; shift 2 ;;
        *) echo "未知参数: $1" >&2; exit 1 ;;
    esac
done

log "═══════════════════════════════════════════"
log "  UBSan abort 复现 (两轮连跑, ${ROUNDS} 轮)"
log "  产物目录: ${OUT_DIR}"
log "═══════════════════════════════════════════"

# 0. 设备检查
local_device=$(check_device) || { log "✗ 无设备连接"; exit 3; }
log "  设备: ${local_device}"

# 1. 部署 signed HAP（真机需要签名版）
HAP="${HAP_FILE:-$HAP_SIGNED}"
[ -f "$HAP" ] || HAP="$(ls entry/build/default/outputs/default/entry-default-signed.hap 2>/dev/null || true)"
[ -f "$HAP" ] || { log "✗ 找不到 signed HAP，先跑 bash scripts/build.sh --hap"; exit 3; }
log "  HAP: ${HAP}"

log "Phase 1: 部署 HAP..."
hdc_cmd shell bm uninstall -n "$BUNDLE_NAME" 2>/dev/null || true
sleep 1
hdc_cmd install "$HAP" 2>&1 | tail -3 || true

# 2. 清沙箱
log "Phase 2: 清沙箱..."
clean_sandbox >/dev/null 2>&1 || true

CRASHED=false
CRASH_ROUND=0

for round in $(seq 1 "$ROUNDS"); do
    log ""
    log "═══ Round ${round}/${ROUNDS} ═══"

    if [ "$round" -eq 1 ]; then
        clear_hilog
        log "  启动应用 (冷启动)..."
        APP_PID=$(start_app)
        log "  PID: ${APP_PID:-未检测到}"
    else
        # 后续轮：回到主页再点（不重启进程，保持同进程累积状态）
        log "  回主页 (不重启进程，保留累积状态)..."
        uitest_back_to_index 30 || true
        clear_hilog
    fi

    log "  UI 驱动: 点'开始测试'..."
    if ! uitest_drive_test "ts"; then
        log "  ⚠ Round ${round} UI 驱动失败"
    fi

    # 监控本轮（完成 or 崩溃）
    log "  监控 Round ${round}..."
    set +e
    wait_completion "$WAIT_SECONDS" 2 "ts"
    WC_RC=$?
    set -e

    # 抓本轮 tag hilog
    capture_hilog_tag "${OUT_DIR}/round${round}.txt" 2>/dev/null || true

    case "$WC_RC" in
        0)
            pass_count=$(grep -cE '\[TS\]\[PASS\]' "${OUT_DIR}/round${round}.txt" 2>/dev/null || echo 0)
            log "  ✓ Round ${round} 正常完成 (PASS=${pass_count})"
            ;;
        1)
            log "  ✗ Round ${round} 检测到崩溃签名 — UBSan abort 复现成功"
            CRASHED=true
            CRASH_ROUND=$round
            break
            ;;
        2|3)
            log "  ⚠ Round ${round} 超时/挂起 (rc=${WC_RC})"
            ;;
    esac
done

# 3. 抓全量 hilog（含 native 栈 + GC 日志，不限 tag）
log ""
log "Phase 3: 抓取全量 hilog 证据..."
capture_hilog_raw "${OUT_DIR}/hilog_raw_full.txt" 2>/dev/null || true
log "  全量 hilog: ${OUT_DIR}/hilog_raw_full.txt ($(wc -c < "${OUT_DIR}/hilog_raw_full.txt" 2>/dev/null || echo 0) bytes)"

# 4. 故障日志（真机非 root 可能空，但试）
log "  尝试 faultlog..."
hdc_cmd shell "ls -t /data/log/faultlog/faultlogger/ 2>/dev/null | head -5" 2>/dev/null > "${OUT_DIR}/faultlog_list.txt" || true
hdc_cmd shell "hidumper -s 1201 -a '-p Faultlogger' 2>/dev/null" 2>/dev/null > "${OUT_DIR}/hidumper_faultlog.txt" || true

# 5. 生成摘要
{
    echo "# UBSan abort 复现摘要"
    echo ""
    echo "- 时间: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "- 设备: ${local_device}"
    echo "- Bundle: ${BUNDLE_NAME}"
    echo "- 轮数: ${ROUNDS}"
    echo "- 是否崩溃: ${CRASHED}"
    if [ "$CRASHED" = "true" ]; then
        echo "- 崩溃轮次: Round ${CRASH_ROUND}"
    fi
    echo ""
    echo "## 关键证据提取"
    echo ""
    echo "### UBSan 栈 (hilog_raw_full.txt)"
    echo '```'
    grep -E "ubsan|ParseFunctionName|ErrorConstructor|BuildJsStackTrace|SIGABRT|signal 6|abort" \
        "${OUT_DIR}/hilog_raw_full.txt" 2>/dev/null | head -20 || echo "(未找到)"
    echo '```'
    echo ""
    echo "### Cangjie GC 日志"
    echo '```'
    grep -E "CANGJIE-RUNTIME.*GC|Begin GC|GCReason|allocated|threshold" \
        "${OUT_DIR}/hilog_raw_full.txt" 2>/dev/null | head -10 || echo "(未找到)"
    echo '```'
    echo ""
    echo "### 崩溃轮 stats"
    if [ -f "${OUT_DIR}/round${CRASH_ROUND}.txt" ]; then
        grep -E "stats=|套件完成|开始执行" "${OUT_DIR}/round${CRASH_ROUND}.txt" 2>/dev/null | head -5 || echo "(未找到)"
    fi
    echo ""
    echo "## 产物文件"
    echo "- 全量 hilog: hilog_raw_full.txt"
    echo "- 各轮 tag hilog: round1.txt, round2.txt, ..."
    echo "- faultlog 列表: faultlog_list.txt"
    echo "- hidumper faultlog: hidumper_faultlog.txt"
} > "${OUT_DIR}/repro_summary.md"

log ""
log "═══════════════════════════════════════════"
if [ "$CRASHED" = "true" ]; then
    log "  ✅ UBSan abort 复现成功 (Round ${CRASH_ROUND})"
    log "  摘要: ${OUT_DIR}/repro_summary.md"
    log "  全量 hilog: ${OUT_DIR}/hilog_raw_full.txt"
else
    log "  ⚠ 未崩溃（可能需多跑几轮，或本轮 GC 未达阈值）"
    log "  仍已保存 hilog 供分析: ${OUT_DIR}/hilog_raw_full.txt"
fi
log "═══════════════════════════════════════════"

[ "$CRASHED" = "true" ] && exit 2 || exit 0
