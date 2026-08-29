#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/analyze.sh — 步骤3：测试用例分析（四项，不碰 crash）
#
# 用法: bash scripts/analyze.sh [--hilog PATH] [--archive]
#   --hilog PATH   指定 hilog 文件（默认 logs/deploy/hilog.txt）
#   --archive      把本次分析结果归档到 logs/analyze/archive/YYYYMMDD_HHMMSS/
#
# 四项能力:
#   1. PASS/FAIL 分类统计（仓颉/ArkTS/总计）
#   2. 失败用例明细清单
#   3. 按 section 统计通过率
#   4. 回归对比（对比上次基线，标新增失败/恢复通过）
#
# 日志: logs/analyze/{analyze_log,summary.md,summary.json,baseline.json}
# 退出码: 0 全过 / 1 有 FAIL（crash 不归这步管）
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
source "$LIB_DIR/env.sh"
source "$LIB_DIR/log.sh"
source "$LIB_DIR/test_analyze.sh"

HILOG_SOURCE=""
ARCHIVE="false"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --hilog) HILOG_SOURCE="$2"; shift 2 ;;
        --hilog=*) HILOG_SOURCE="${1#--hilog=}"; shift ;;
        --archive) ARCHIVE="true"; shift ;;
        --help|-h)
            echo "用法: bash scripts/analyze.sh [--hilog PATH] [--archive]"
            exit 0
            ;;
        *) echo "未知参数: $1" >&2; exit 3 ;;
    esac
done

init_log_dirs
CURRENT_LOG="$ANALYZE_LOG"

# 默认读 deploy 步产出的 hilog
if [ -z "$HILOG_SOURCE" ]; then
    HILOG_SOURCE="$HILOG_FILE"
fi
if [ ! -f "$HILOG_SOURCE" ]; then
    die "hilog 文件不存在: $HILOG_SOURCE（请先运行 deploy.sh）"
fi

# 导出供 generate_summary 引用
export HILOG_SOURCE

echo "═══════════════════════════════════════════" > "$ANALYZE_LOG"
echo "  analyze 测试分析日志" >> "$ANALYZE_LOG"
echo "  时间: $(now)" >> "$ANALYZE_LOG"
echo "  Hilog: ${HILOG_SOURCE}" >> "$ANALYZE_LOG"
echo "═══════════════════════════════════════════" >> "$ANALYZE_LOG"

log "开始测试用例分析（四项）..."
log "  Hilog 来源: ${HILOG_SOURCE}"

# ── 能力1: 分类统计 ──
count_results "$HILOG_SOURCE"
log "  总计  PASS: ${PASS_COUNT}  FAIL: ${FAIL_COUNT}"
log "  ArkTS PASS: ${TS_PASS}  FAIL: ${TS_FAIL}"

# ── 能力2: 失败用例明细 ──
collect_failed_cases "$HILOG_SOURCE"
if [ -n "$FAILED_CASES" ]; then
    fail_n=$(echo "$FAILED_CASE_NAMES" | grep -c . 2>/dev/null || echo 0)
    log "  失败用例数: ${fail_n}"
fi

# ── 能力3: section 通过率 ──
collect_section_stats "$HILOG_SOURCE"
local_section_count=$(echo "$SECTION_STATS" | grep -c . 2>/dev/null || echo 0)
log "  section 数: ${local_section_count}"

# ── 能力4: 回归对比 ──
regression_compare
log "  回归对比: ${REGRESSION}"

# ── 写新基线 + 生成报告 ──
save_baseline
generate_summary

# ── 可选归档 ──
if [ "$ARCHIVE" == "true" ]; then
    ARCHIVE_DIR="${LOGS_ANALYZE_DIR}/archive/$(date '+%Y%m%d_%H%M%S')"
    mkdir -p "$ARCHIVE_DIR"
    cp "$SUMMARY_MD" "$SUMMARY_JSON" "$BASELINE_JSON" "$ARCHIVE_DIR" 2>/dev/null || true
    cp "$HILOG_SOURCE" "$ARCHIVE_DIR/hilog.txt" 2>/dev/null || true
    log "  已归档到: ${ARCHIVE_DIR}"
fi

# ── 退出码 ──
log ""
log "═══════════════════════════════════════════"
log "  分析完成"
log "  总计  PASS: ${PASS_COUNT}  FAIL: ${FAIL_COUNT}"
log "  ArkTS PASS: ${TS_PASS}  FAIL: ${TS_FAIL}"
log "  报告: ${SUMMARY_MD}"
log "═══════════════════════════════════════════"

echo ""
echo "═══════════════════════════════════════════"
echo "  总计  PASS: ${PASS_COUNT}  FAIL: ${FAIL_COUNT}"
echo "  ArkTS PASS: ${TS_PASS}  FAIL: ${TS_FAIL}"
echo "  报告: ${SUMMARY_MD}"
echo "═══════════════════════════════════════════"

# 退出码: 有 FAIL 则 1，否则 0
if [ "$FAIL_COUNT" -gt 0 ] 2>/dev/null; then exit 1; fi
exit 0
