#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/test_analyze.sh — 测试用例分析（归 analyze 步，四项能力）
# 与 build_diag.sh / crash.sh 对称的三个领域诊断库之一
#
# 重构后对外仅剩 ArkTS 测试套件（Cangjie 套件已随 ArkTS-only 重构移除），
# 故统计/分段只认 [TS]。
#
# 四项能力：
#   1. PASS/FAIL 分类统计（ArkTS/总计）
#   2. 失败用例明细清单（含纯用例名集合，供回归对比）
#   3. 按 section 统计通过率
#   4. 回归对比（按失败用例集合精确对比，标新增失败/恢复通过）
# ───────────────────────────────────────────────────────────────────

# 计数辅助（grep -c 无匹配时退出码 1，用 || true 避免 set -e 中断）
count_match() { grep -c "$1" "$2" 2>/dev/null || true; }

# ── 能力1: PASS/FAIL 分类统计 ──
# 参数: $1 = hilog 文件路径
# 全局输出: PASS_COUNT / FAIL_COUNT / TS_PASS / TS_FAIL (均数字)
count_results() {
    local f="$1"
    PASS_COUNT=$(count_match '\[PASS\]' "$f"); PASS_COUNT=${PASS_COUNT:-0}
    FAIL_COUNT=$(count_match '\[FAIL\]' "$f"); FAIL_COUNT=${FAIL_COUNT:-0}
    TS_PASS=$(count_match '\[TS\]\[PASS\]' "$f"); TS_PASS=${TS_PASS:-0}
    TS_FAIL=$(count_match '\[TS\]\[FAIL\]' "$f"); TS_FAIL=${TS_FAIL:-0}
}

# ── 能力2: 失败用例明细清单 ──
# 参数: $1 = hilog 文件路径
# 全局输出: FAILED_CASES（原始 [FAIL] 行）/ FAILED_CASE_NAMES（纯用例名，去重排序）
collect_failed_cases() {
    local f="$1"
    FAILED_CASES=$(grep '\[FAIL\]' "$f" 2>/dev/null || true)
    # 提取纯用例名：去掉 [CJ]/[TS] 前缀和 ": 原因" 后缀
    FAILED_CASE_NAMES=$(echo "$FAILED_CASES" \
        | sed 's/.*\[FAIL\] *//; s/:.*//' \
        | sort -u)
}

# ── 能力3: 按 section 统计通过率 ──
# hilog 中 ========== 标题 ========== 划分 section
# 重构后仅 ArkTS 单套件，无同名 section 冲突，不再按 [CJ]/[TS] 分段。
# suite 列恒为 TS，保留列结构以兼容既有表格格式。
# 输出全局: SECTION_STATS（每行 "套件|标题|PASS|FAIL"）
collect_section_stats() {
    local f="$1"
    SECTION_STATS=$(awk '
        /========== .* ==========/ {
            if (title != "") print suite "|" title "|" pass "|" fail
            n = split($0, a, /========*/)
            gsub(/^ +| +$/, "", a[2])
            title = a[2]; pass = 0; fail = 0; suite = "TS"
        }
        /\[TS\]\[/ {
            if (/\[PASS\]/) pass++
            else if (/\[FAIL\]/) fail++
        }
        END {
            if (title != "") print suite "|" title "|" pass "|" fail
        }
    ' "$f")
}

# ── 能力4: 回归对比（按失败用例集合精确对比）──
# 读 baseline.json（上次运行写入），与本次对比
# 不只比总数：标出"新增失败"和"恢复通过"，避免总数不变掩盖回归
# 输出全局: REGRESSION / NEW_FAILURES / RECOVERED
regression_compare() {
    local baseline="$BASELINE_JSON"
    REGRESSION=""; NEW_FAILURES=""; RECOVERED=""
    if [ ! -f "$baseline" ]; then
        REGRESSION="无历史基线（本次将作为首次基线）"
        return 0
    fi
    # 禁用 errexit：comm/python 在无差异或输入为空时可能返回非零
    set +e
    local prev_pass
    prev_pass=$(grep -o '"total_pass":[0-9]*' "$baseline" | cut -d: -f2)
    prev_pass=${prev_pass:-0}
    # 从 baseline.json 提取上次失败用例名集合
    local prev_failed=""
    if command -v python >/dev/null 2>&1; then
        prev_failed=$(python -c "import json
try:
    d=json.load(open(r'''$baseline'''))
    print('\n'.join(d.get('failed_cases',[])))
except Exception:
    pass" 2>/dev/null | sort -u)
    fi
    [ -z "$prev_failed" ] && prev_failed=$(grep -o '"failed_cases":\[[^]]*\]' "$baseline" \
        | sed 's/"failed_cases":\[//; s/\]//; s/","/\n/g; s/"//g' | sort -u)
    local cur_sorted prev_sorted
    cur_sorted=$(echo "$FAILED_CASE_NAMES" | sort -u)
    prev_sorted=$(echo "$prev_failed" | sort -u)
    # 新增失败 = 本次 - 上次；恢复通过 = 上次 - 本次
    NEW_FAILURES=$(comm -23 <(echo "$cur_sorted") <(echo "$prev_sorted"))
    RECOVERED=$(comm -13 <(echo "$cur_sorted") <(echo "$prev_sorted"))
    set -e
    REGRESSION="上次 PASS=${prev_pass} → 本次 PASS=${PASS_COUNT}"
    if [ -n "$prev_pass" ] && [ "$prev_pass" -gt "$PASS_COUNT" ] 2>/dev/null; then
        REGRESSION="${REGRESSION}  ⚠ 总通过数下降 $((prev_pass - PASS_COUNT))"
    fi
    if [ -n "$NEW_FAILURES" ]; then
        REGRESSION="${REGRESSION}

⚠ 新增失败用例:
${NEW_FAILURES}"
    fi
    if [ -n "$RECOVERED" ]; then
        REGRESSION="${REGRESSION}

✓ 恢复通过用例:
${RECOVERED}"
    fi
    # 若两边都无失败用例，明确说明无回归
    if [ -z "$NEW_FAILURES" ] && [ -z "$RECOVERED" ]; then
        REGRESSION="${REGRESSION}（无回归，用例集合未变化）"
    fi
}

# 写本次结果为新基线（含 failed_cases 列表，供下次精确回归对比）
save_baseline() {
    local fc_json="[]"
    if command -v python >/dev/null 2>&1; then
        fc_json=$(echo "$FAILED_CASE_NAMES" | python -c "import sys,json
ls=[l for l in sys.stdin if l.strip()]
print(json.dumps(ls))" 2>/dev/null || echo "[]")
    fi
    cat > "$BASELINE_JSON" << EOF
{"total_pass":${PASS_COUNT},"ts_pass":${TS_PASS},
 "total_fail":${FAIL_COUNT},"ts_fail":${TS_FAIL},
 "failed_cases":${fc_json}}
EOF
}

# ── 汇总生成 summary.md + summary.json ──
generate_summary() {
    # 构建 section 统计表格行
    local section_rows="" suite title p f
    while IFS='|' read -r suite title p f; do
        [ -z "$suite" ] && continue
        section_rows="${section_rows}| ${suite} | ${title} | ${p} | ${f} |
"
    done <<< "$SECTION_STATS"

    # 失败用例明细
    local failed_block="${FAILED_CASES:-（无失败用例）}"

    cat > "$SUMMARY_MD" << EOF
# 测试分析报告（analyze 步生成）
- 时间: $(now)
- Bundle: ${BUNDLE_NAME}
- Hilog 来源: ${HILOG_SOURCE:-（deploy 步产出）}

## 1. 分类统计
| 套件 | PASS | FAIL |
|------|------|------|
| ArkTS (TS) | ${TS_PASS} | ${TS_FAIL} |
| **总计** | **${PASS_COUNT}** | **${FAIL_COUNT}** |

## 2. 失败用例明细
\`\`\`
${failed_block}
\`\`\`

## 3. 按 section 通过率
| 套件 | section | PASS | FAIL |
|------|---------|------|------|
${section_rows:-| - | - | - | - |}

## 4. 回归对比（对比上次基线）
${REGRESSION}

## 基线
本次结果已写入 ${BASELINE_JSON}（含 failed_cases，供下次精确对比）
EOF

    cat > "$SUMMARY_JSON" << EOF
{
  "timestamp": "$(now)",
  "total_pass": ${PASS_COUNT},
  "total_fail": ${FAIL_COUNT},
  "ts_pass": ${TS_PASS},
  "ts_fail": ${TS_FAIL},
  "regression": "${REGRESSION}"
}
EOF
    log "  测试报告: ${SUMMARY_MD}"
    log "  机器可读: ${SUMMARY_JSON}"
}
